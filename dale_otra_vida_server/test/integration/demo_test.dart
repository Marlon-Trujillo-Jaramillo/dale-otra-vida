import 'dart:math' as math;
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'package:dale_otra_vida_server/src/demo/demo_endpoint.dart';
import 'package:dale_otra_vida_server/src/generated/protocol.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  // The tests do not run server.dart, so set up the token manager it would.
  AuthServices.set(
    tokenManagerBuilders: [
      JwtConfig(
        algorithm: JwtAlgorithm.hmacSha512(SecretKey('demo-test-signing-key')),
        refreshTokenHashPepper: 'demo-test-pepper',
      ),
    ],
  );

  withServerpod('Given the read-only demo account', (
    sessionBuilder,
    endpoints,
  ) {
    late TestSessionBuilder demo;
    late MemberProfile demoProfile;
    late TestSessionBuilder ana;
    late MemberProfile anaProfile;

    String uuid() {
      final random = math.Random.secure();
      final bytes = List<int>.generate(16, (_) => random.nextInt(256));
      bytes[6] = (bytes[6] & 0x0F) | 0x40;
      bytes[8] = (bytes[8] & 0x3F) | 0x80;
      final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
          '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
          '${hex.substring(20, 32)}';
    }

    TestSessionBuilder asUser(UuidValue authUserId) => sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        authUserId.uuid,
        {},
      ),
    );

    Future<ListingView> anasListing() async {
      final path = 'listings/${anaProfile.id}/${uuid()}.jpg';
      await ana.build().storage.storeFile(
        storageId: 'public',
        path: path,
        byteData: ByteData(8),
      );
      return endpoints.listing.create(
        ana,
        Listing(
          ownerId: 0,
          title: 'Silla de escritorio',
          description: 'Descripción de prueba suficientemente larga.',
          type: ListingType.donate,
          category: Category.furniture,
          condition: ItemCondition.good,
          photoUrls: [path],
          neighborhood: 'Robledo',
          latitude: 6.25,
          longitude: -75.56,
        ),
      );
    }

    Future<List<ListingView>> demoFeed() =>
        endpoints.listing.feed(demo, limit: 50, offset: 0);

    setUp(() async {
      resetDemoSignInLimit();
      final auth = await endpoints.demo.signIn(sessionBuilder);
      demo = asUser(auth.authUserId);
      demoProfile = (await endpoints.profile.me(demo))!;

      final authUser = await AuthUser.db.insertRow(
        sessionBuilder.build(),
        AuthUser(scopeNames: {}),
      );
      ana = asUser(authUser.id!);
      anaProfile = await endpoints.profile.saveMe(
        ana,
        displayName: 'Ana',
        latitude: 6.25,
        longitude: -75.56,
      );
    });

    test('read marks from the demo are dropped silently', () async {
      final unread = await AppNotification.db.insertRow(
        sessionBuilder.build(),
        AppNotification(
          userId: demoProfile.id!,
          kind: NotificationKind.newMessage,
          title: 'Hola',
          body: 'Mensaje de prueba',
        ),
      );

      await endpoints.notification.markAllRead(demo);
      await endpoints.notification.markRead(demo, unread.id!);

      final after = await AppNotification.db.findById(
        sessionBuilder.build(),
        unread.id!,
      );
      expect(after!.readAt, isNull);
    });

    group('demo.signIn', () {
      test('issues a session for the demo member', () async {
        final auth = await endpoints.demo.signIn(sessionBuilder);
        expect(auth.authUserId, demoProfile.authUserId);
        expect(auth.token, isNotEmpty);
        expect(auth.refreshToken, isNotEmpty);
        expect(demoProfile.isDemo, isTrue);
        expect(demoProfile.displayName, isNotEmpty);
      });

      test('caps demo sign-ins per minute for everyone together', () async {
        resetDemoSignInLimit();
        for (var i = 0; i < demoSignInsPerMinute; i++) {
          await endpoints.demo.signIn(sessionBuilder);
        }
        await expectLater(
          endpoints.demo.signIn(sessionBuilder),
          throwsA(isA<NotAllowedException>()),
        );
        resetDemoSignInLimit();
      });

      test('is idempotent', () async {
        await endpoints.demo.signIn(sessionBuilder);
        await endpoints.demo.signIn(sessionBuilder);
        final session = sessionBuilder.build();
        final demoMembers = await MemberProfile.db.find(
          session,
          where: (t) => t.isDemo.equals(true),
        );
        expect(
          demoMembers.where((m) => m.displayName == 'Vecina Demo'),
          hasLength(1),
        );
        expect(demoMembers, hasLength(3));
        final listings = await Listing.db.find(
          session,
          where: (t) => t.isDemo.equals(true),
        );
        expect(listings.length, inInclusiveRange(6, 8));
      });

      test('has no email or Google account to sign in with', () async {
        final session = sessionBuilder.build();
        expect(
          await EmailAccount.db.count(
            session,
            where: (t) => t.authUserId.equals(demoProfile.authUserId),
          ),
          0,
        );
        expect(
          await GoogleAccount.db.count(
            session,
            where: (t) => t.authUserId.equals(demoProfile.authUserId),
          ),
          0,
        );
      });

      test('shows invented listings in Medellín across categories', () async {
        final views = await demoFeed();
        expect(views.length, greaterThanOrEqualTo(5));
        expect(
          views.map((v) => v.listing.category).toSet().length,
          greaterThan(3),
        );
        for (final v in views) {
          expect(v.listing.isDemo, isTrue);
          expect(v.listing.latitude, inInclusiveRange(6.1, 6.4));
          expect(v.listing.longitude, inInclusiveRange(-75.7, -75.5));
        }
        final neighbors = views.map((v) => v.listing.ownerId).toSet();
        expect(neighbors.length, greaterThan(1));
      });

      test('every demo listing has its illustration in storage', () async {
        final session = sessionBuilder.build();
        final listings = await Listing.db.find(
          session,
          where: (t) => t.isDemo.equals(true),
        );
        for (final l in listings) {
          expect(l.photoUrls, hasLength(1), reason: l.title);
          expect(
            await session.storage.fileExists(
              storageId: 'public',
              path: l.photoUrls.single,
            ),
            isTrue,
            reason: l.photoUrls.single,
          );
        }
      });

      test(
        'renames listings seeded with old titles and gives them a photo',
        () async {
          final session = sessionBuilder.build();
          final old = await Listing.db.findFirstRow(
            session,
            where: (t) =>
                t.isDemo.equals(true) &
                t.title.equals('Licuadora de vaso grande'),
          );
          await Listing.db.updateRow(
            session,
            old!.copyWith(title: 'Licuadora Oster', photoUrls: []),
          );

          await endpoints.demo.signIn(sessionBuilder);

          final fixed = await Listing.db.findById(session, old.id!);
          expect(fixed!.title, 'Licuadora de vaso grande');
          expect(fixed.photoUrls, ['demo/v3/licuadora.jpg']);
        },
      );

      test('the demo can read its profile, map and stats', () async {
        final area = await endpoints.listing.inArea(
          demo,
          south: 6.1,
          west: -75.7,
          north: 6.4,
          east: -75.5,
        );
        expect(area, isNotEmpty);
        final mine = await endpoints.listing.mine(demo);
        expect(mine, isNotEmpty);
        final stats = await endpoints.stats.community(demo);
        expect(stats.memberCount, 3);
      });
    });

    group('writes are blocked for the demo', () {
      final blocked = throwsA(
        isA<DemoModeException>().having(
          (e) => e.message,
          'message',
          'Estás en la demo: crea tu cuenta para hacer esto',
        ),
      );

      late ListingView someListing;
      setUp(() async {
        someListing = (await demoFeed()).first;
      });

      test('listings', () async {
        await expectLater(
          endpoints.listing.photoUploadDescription(demo, 'jpg'),
          blocked,
        );
        await expectLater(
          endpoints.listing.create(demo, someListing.listing),
          blocked,
        );
        final mine = (await endpoints.listing.mine(demo)).first;
        await expectLater(
          endpoints.listing.update(demo, mine.listing.id!, mine.listing),
          blocked,
        );
        await expectLater(
          endpoints.listing.updateStatus(
            demo,
            mine.listing.id!,
            ListingStatus.withdrawn,
          ),
          blocked,
        );
        await expectLater(
          endpoints.listing.closeLoan(
            demo,
            mine.listing.id!,
            LoanOutcome.returned,
          ),
          blocked,
        );
      });

      test('requests', () async {
        final id = someListing.listing.id!;
        await expectLater(endpoints.request.create(demo, id), blocked);
        await expectLater(endpoints.request.accept(demo, 1), blocked);
        await expectLater(endpoints.request.reject(demo, 1), blocked);
        await expectLater(endpoints.request.cancel(demo, 1), blocked);
      });

      test('chat', () async {
        await expectLater(endpoints.chat.send(demo, 1, 'Hola'), blocked);
      });

      test('reports, blocks and reviews', () async {
        await expectLater(
          endpoints.report.create(
            demo,
            ReportReason.scam,
            listingId: someListing.listing.id,
          ),
          blocked,
        );
        await expectLater(
          endpoints.block.block(demo, someListing.listing.ownerId),
          blocked,
        );
        await expectLater(
          endpoints.block.unblock(demo, someListing.listing.ownerId),
          blocked,
        );
        await expectLater(
          endpoints.review.create(demo, someListing.listing.id!, 5),
          blocked,
        );
      });

      test('profile', () async {
        await expectLater(
          endpoints.profile.saveMe(demo, displayName: 'Otro nombre'),
          blocked,
        );
        await expectLater(
          endpoints.profile.updateMe(demo, displayName: 'Otro nombre'),
          blocked,
        );
        await expectLater(endpoints.profile.acceptPrivacy(demo, 1), blocked);
        await expectLater(
          endpoints.profile.avatarUploadDescription(demo, 'jpg'),
          blocked,
        );
        await expectLater(endpoints.profile.setAvatar(demo, null), blocked);
        final after = await endpoints.profile.me(demo);
        expect(after!.displayName, demoProfile.displayName);
      });

      test('push, identity and feedback', () async {
        await expectLater(
          endpoints.push.register(demo, 'token-123', 'android'),
          blocked,
        );
        await expectLater(
          endpoints.push.unregister(demo, 'token-123'),
          blocked,
        );
        await expectLater(
          endpoints.identity.uploadDescription(demo, 'front'),
          blocked,
        );
        await expectLater(
          endpoints.identity.submit(
            demo,
            documentNumber: '123456',
            frontPath: 'a',
            selfiePath: 'b',
            consent: true,
          ),
          blocked,
        );
        await expectLater(
          endpoints.identity.review(demo, 1, approve: true),
          blocked,
        );
        await expectLater(endpoints.feedback.send(demo, 'Hola'), blocked);
      });
    });

    group('the demo and real members do not see each other', () {
      test('real feed, map and detail hide demo listings', () async {
        final demoListing = (await demoFeed()).first;
        await anasListing();

        final feed = await endpoints.listing.feed(ana, limit: 50, offset: 0);
        expect(feed, isNotEmpty);
        expect(feed.every((v) => !v.listing.isDemo), isTrue);

        final area = await endpoints.listing.inArea(
          ana,
          south: 6.1,
          west: -75.7,
          north: 6.4,
          east: -75.5,
        );
        expect(area.every((v) => !v.listing.isDemo), isTrue);

        expect(
          await endpoints.listing.byId(ana, demoListing.listing.id!),
          isNull,
        );
        expect(
          await endpoints.profile.byId(ana, demoListing.listing.ownerId),
          isNull,
        );
        await expectLater(
          endpoints.profile.publicProfile(ana, demoProfile.id!),
          throwsA(isA<NotAllowedException>()),
        );
        await expectLater(
          endpoints.request.create(ana, demoListing.listing.id!),
          throwsA(isA<ArgumentError>()),
        );
        await expectLater(
          endpoints.report.create(
            ana,
            ReportReason.scam,
            listingId: demoListing.listing.id,
          ),
          throwsA(isA<NotAllowedException>()),
        );
      });

      test('demo feed, map and detail hide real listings', () async {
        final real = await anasListing();

        final feed = await demoFeed();
        expect(feed.map((v) => v.listing.id), isNot(contains(real.listing.id)));
        final area = await endpoints.listing.inArea(
          demo,
          south: 6.1,
          west: -75.7,
          north: 6.4,
          east: -75.5,
        );
        expect(area.map((v) => v.listing.id), isNot(contains(real.listing.id)));
        expect(await endpoints.listing.byId(demo, real.listing.id!), isNull);
        expect(await endpoints.profile.byId(demo, anaProfile.id!), isNull);
        await expectLater(
          endpoints.profile.publicProfile(demo, anaProfile.id!),
          throwsA(isA<NotAllowedException>()),
        );
      });

      test('stats count each world on its own', () async {
        final real = await endpoints.stats.community(ana);
        final inDemo = await endpoints.stats.community(demo);
        expect(real.memberCount, 1);
        expect(inDemo.memberCount, 3);
      });
    });

    group('a normal member is not affected', () {
      test('can publish, edit and use their profile', () async {
        final view = await anasListing();
        expect(view.listing.isDemo, isFalse);
        final updated = await endpoints.listing.updateStatus(
          ana,
          view.listing.id!,
          ListingStatus.withdrawn,
        );
        expect(updated.listing.status, ListingStatus.withdrawn);
        final saved = await endpoints.profile.updateMe(
          ana,
          displayName: 'Ana María',
        );
        expect(saved.displayName, 'Ana María');
        expect(saved.isDemo, isFalse);
        await endpoints.feedback.send(ana, 'Todo bien');
      });

      test('sees their own listing in the feed', () async {
        final view = await anasListing();
        final feed = await endpoints.listing.feed(ana, limit: 50, offset: 0);
        expect(feed.map((v) => v.listing.id), contains(view.listing.id));
      });
    });
  });
}
