import 'dart:io';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import '../profile/profile_endpoint.dart' show currentPrivacyVersion;

/// Arbitrary key of the advisory lock that serializes the first seeding.
const _seedLockKey = 7283001;

/// Display name of the demo member.
const demoDisplayName = 'Vecina Demo';

/// Creates the demo world once: the demo member and two neighbors, each with
/// an internal auth user (no email or Google account, so no way to sign in
/// with them besides `demo.signIn`), and invented listings in Medellín. Safe to call on every sign-in and from
/// concurrent requests. Returns the demo member.
Future<MemberProfile> ensureDemoWorld(Session session) async {
  final existing = await _findDemo(session);
  if (existing == null) {
    await session.db.transaction((transaction) async {
      await session.db.unsafeExecute(
        'SELECT pg_advisory_xact_lock($_seedLockKey)',
        transaction: transaction,
      );
      if (await _findDemo(session, transaction: transaction) != null) return;
      await _seed(session, transaction);
    });
  }
  await _refreshFood(session);
  await _ensurePhotos(session);
  return _acceptCurrentPolicy(session, (await _findDemo(session))!);
}

Future<MemberProfile?> _findDemo(
  Session session, {
  Transaction? transaction,
}) => MemberProfile.db.findFirstRow(
  session,
  where: (t) => t.isDemo.equals(true) & t.displayName.equals(demoDisplayName),
  transaction: transaction,
);

Future<void> _seed(Session session, Transaction transaction) async {
  // Internal auth users: no email or Google account is linked to them.
  Future<UuidValue> internalUser() async => (await AuthUser.db.insertRow(
    session,
    AuthUser(scopeNames: {}),
    transaction: transaction,
  )).id!;

  final me = await MemberProfile.db.insertRow(
    session,
    MemberProfile(
      authUserId: await internalUser(),
      displayName: demoDisplayName,
      neighborhood: 'Belén',
      latitude: 6.2300,
      longitude: -75.6050,
      isDemo: true,
      privacyAcceptedVersion: currentPrivacyVersion,
      privacyAcceptedAt: DateTime.now().toUtc(),
    ),
    transaction: transaction,
  );
  final camila = await MemberProfile.db.insertRow(
    session,
    MemberProfile(
      authUserId: await internalUser(),
      displayName: 'Camila R.',
      neighborhood: 'Laureles',
      latitude: 6.2450,
      longitude: -75.5900,
      isDemo: true,
      isVerified: true,
      ratingAvg: 4.8,
      reviewCount: 5,
      deliveryCount: 7,
    ),
    transaction: transaction,
  );
  final andres = await MemberProfile.db.insertRow(
    session,
    MemberProfile(
      authUserId: await internalUser(),
      displayName: 'Andrés M.',
      neighborhood: 'El Poblado',
      latitude: 6.2090,
      longitude: -75.5700,
      isDemo: true,
      ratingAvg: 4.5,
      reviewCount: 2,
      deliveryCount: 3,
    ),
    transaction: transaction,
  );

  final now = DateTime.now().toUtc();
  Listing listing(
    MemberProfile owner, {
    required String title,
    required String description,
    required ListingType type,
    required Category category,
    required ItemCondition condition,
    required double latitude,
    required double longitude,
    String? neighborhood,
    int? price,
    String? wantedInExchange,
    DateTime? expiresAt,
    ListingStatus status = ListingStatus.available,
    String? safeMeetingPoint,
  }) => Listing(
    ownerId: owner.id!,
    title: title,
    description: description,
    type: type,
    category: category,
    condition: condition,
    status: status,
    isDemo: true,
    photoUrls: [],
    price: price,
    wantedInExchange: wantedInExchange,
    expiresAt: expiresAt,
    neighborhood: neighborhood ?? owner.neighborhood!,
    latitude: latitude,
    longitude: longitude,
    safeMeetingPoint: safeMeetingPoint,
  );

  final listings = [
    listing(
      camila,
      title: 'Arepas y pan del día',
      description:
          'Sobraron de la panadería de mi mamá: arepas de queso y pan '
          'aliñado. Mejor si se recogen hoy.',
      type: ListingType.donate,
      category: Category.food,
      condition: ItemCondition.asNew,
      latitude: 6.2450,
      longitude: -75.5900,
      expiresAt: now.add(const Duration(days: 2)),
      safeMeetingPoint: 'Parque de Laureles, frente a la iglesia',
    ),
    listing(
      camila,
      title: 'Abrigos de niña talla 6',
      description: 'Tres abrigos en buen estado, ya no le quedan.',
      type: ListingType.donate,
      category: Category.clothes,
      condition: ItemCondition.good,
      latitude: 6.2460,
      longitude: -75.5880,
    ),
    listing(
      camila,
      title: 'Novelas colombianas',
      description: 'Cambio cinco novelas por libros infantiles o de cocina.',
      type: ListingType.exchange,
      category: Category.books,
      condition: ItemCondition.used,
      latitude: 6.2440,
      longitude: -75.5920,
      wantedInExchange: 'Libros infantiles o de cocina',
    ),
    listing(
      andres,
      title: 'Bicicleta de ruta rin 28',
      description: 'Funciona bien, le cambié las llantas hace poco.',
      type: ListingType.sell,
      category: Category.tools,
      condition: ItemCondition.used,
      latitude: 6.2090,
      longitude: -75.5700,
      price: 350000,
    ),
    listing(
      andres,
      title: 'Mesa de comedor de madera',
      description: 'Mesa para cuatro personas, con un rayón en una esquina.',
      type: ListingType.donate,
      category: Category.furniture,
      condition: ItemCondition.good,
      latitude: 6.2100,
      longitude: -75.5720,
    ),
    listing(
      andres,
      title: 'Juguetes de madera para armar',
      description: 'Los entregué a una vecina el mes pasado.',
      type: ListingType.donate,
      category: Category.toys,
      condition: ItemCondition.good,
      latitude: 6.2080,
      longitude: -75.5690,
      status: ListingStatus.delivered,
    ),
    listing(
      me,
      title: 'Verduras de mi huerta',
      description:
          'Cilantro, cebolla larga y tomates. Tengo más de lo que consumo.',
      type: ListingType.donate,
      category: Category.food,
      condition: ItemCondition.asNew,
      latitude: 6.2300,
      longitude: -75.6050,
      expiresAt: now.add(const Duration(days: 2)),
    ),
    listing(
      me,
      title: 'Licuadora Oster',
      description: 'Ya no la uso y funciona perfecto.',
      type: ListingType.donate,
      category: Category.home,
      condition: ItemCondition.good,
      latitude: 6.2310,
      longitude: -75.6040,
    ),
  ];
  for (final row in listings) {
    await Listing.db.insertRow(session, row, transaction: transaction);
  }
}

/// Demo food would expire after a few days and drop out of the feed: keep it
/// fresh.
Future<void> _refreshFood(Session session) async {
  final now = DateTime.now().toUtc();
  final stale = await Listing.db.find(
    session,
    where: (t) =>
        t.isDemo.equals(true) &
        t.category.equals(Category.food) &
        (t.expiresAt < now.add(const Duration(days: 1))),
  );
  for (final row in stale) {
    await Listing.db.updateRow(
      session,
      row.copyWith(expiresAt: now.add(const Duration(days: 2))),
      columns: (t) => [t.expiresAt],
    );
  }
}

/// The demo member cannot accept a new data policy (it is read-only), so it
/// always carries the current version and the app never asks it to.
Future<MemberProfile> _acceptCurrentPolicy(
  Session session,
  MemberProfile demo,
) async {
  if (demo.privacyAcceptedVersion == currentPrivacyVersion) return demo;
  return MemberProfile.db.updateRow(
    session,
    demo.copyWith(
      privacyAcceptedVersion: currentPrivacyVersion,
      privacyAcceptedAt: DateTime.now().toUtc(),
    ),
    columns: (t) => [t.privacyAcceptedVersion, t.privacyAcceptedAt],
  );
}

/// Illustration for each demo listing, by title (sources in assets/demo/).
const demoPhotoByTitle = {
  'Arepas y pan del día': 'arepas-pan.jpg',
  'Abrigos de niña talla 6': 'abrigos-nina.jpg',
  'Novelas colombianas': 'novelas.jpg',
  'Bicicleta de ruta rin 28': 'bicicleta.jpg',
  'Mesa de comedor de madera': 'mesa-comedor.jpg',
  'Juguetes de madera para armar': 'juguetes-madera.jpg',
  'Verduras de mi huerta': 'verduras.jpg',
  'Licuadora Oster': 'licuadora.jpg',
};

/// Gives every demo listing without photos its illustration: uploads the file
/// to public storage once (`demo/<file>`) and stores the path. Also fixes demo
/// worlds seeded before the illustrations existed. A missing asset is skipped
/// so sign-in never fails because of a photo.
Future<void> _ensurePhotos(Session session) async {
  final listings = await Listing.db.find(
    session,
    where: (t) => t.isDemo.equals(true),
  );
  for (final listing in listings) {
    final file = demoPhotoByTitle[listing.title];
    if (file == null || listing.photoUrls.isNotEmpty) continue;
    final path = 'demo/$file';
    try {
      final exists = await session.storage.fileExists(
        storageId: 'public',
        path: path,
      );
      if (!exists) {
        final asset = File('assets/demo/$file');
        if (!asset.existsSync()) continue;
        final bytes = await asset.readAsBytes();
        await session.storage.storeFile(
          storageId: 'public',
          path: path,
          byteData: ByteData.sublistView(Uint8List.fromList(bytes)),
        );
      }
      await Listing.db.updateRow(session, listing.copyWith(photoUrls: [path]));
    } on Exception catch (e) {
      session.log('Demo photo $path skipped: $e', level: LogLevel.warning);
    }
  }
}
