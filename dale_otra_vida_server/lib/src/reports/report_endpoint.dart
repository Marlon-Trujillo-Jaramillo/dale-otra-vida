import 'package:serverpod/serverpod.dart';

import '../common/current_profile.dart';
import '../demo/demo_guard.dart';
import '../generated/protocol.dart';

/// Reports from different members that hide a listing until review.
const hideThreshold = 3;

/// Reports of members or listings for moderation.
class ReportEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Reports a member, a listing or both. Reporting the same thing again
  /// returns the existing report and counts once. With [hideThreshold]
  /// reports from different members the listing is hidden until review.
  Future<Report> create(
    Session session,
    ReportReason reason, {
    int? reportedUserId,
    int? listingId,
    String? details,
  }) async {
    await requireNotDemo(session);
    final profile = await currentProfile(session);

    if (reportedUserId == null && listingId == null) {
      throw NotAllowedException(message: 'Indica qué quieres reportar.');
    }
    if (reportedUserId == profile.id) {
      throw NotAllowedException(message: 'No puedes reportarte a ti mismo.');
    }
    var text = details?.trim();
    if (text != null && text.isEmpty) text = null;
    if (text != null && text.length > 500) {
      throw NotAllowedException(
        message: 'Los detalles no pueden superar los 500 caracteres.',
      );
    }

    return session.db.transaction((transaction) async {
      if (listingId != null) {
        // Always lock the listing row first.
        final listing = await Listing.db.findById(
          session,
          listingId,
          transaction: transaction,
          lockMode: LockMode.forUpdate,
        );
        if (listing == null || listing.isDemo != profile.isDemo) {
          throw NotAllowedException(message: 'Publicación no encontrada.');
        }
        if (listing.ownerId == profile.id) {
          throw NotAllowedException(
            message: 'No puedes reportar tu propia publicación.',
          );
        }
        if (reportedUserId != null && reportedUserId != listing.ownerId) {
          throw NotAllowedException(
            message: 'La publicación no pertenece a ese usuario.',
          );
        }
      }
      if (reportedUserId != null &&
          await MemberProfile.db.findById(
                session,
                reportedUserId,
                transaction: transaction,
              ) ==
              null) {
        throw NotAllowedException(message: 'Usuario no encontrado.');
      }

      final existing = await Report.db.findFirstRow(
        session,
        where: (t) =>
            t.reporterId.equals(profile.id!) &
            t.reportedUserId.equals(reportedUserId) &
            t.listingId.equals(listingId),
        transaction: transaction,
      );
      if (existing != null) return existing;

      final report = await Report.db.insertRow(
        session,
        Report(
          reporterId: profile.id!,
          reportedUserId: reportedUserId,
          listingId: listingId,
          reason: reason,
          details: text,
        ),
        transaction: transaction,
      );

      if (listingId != null) {
        final reports = await Report.db.find(
          session,
          where: (t) => t.listingId.equals(listingId),
          transaction: transaction,
        );
        final reporters = {for (final r in reports) r.reporterId};
        if (reporters.length >= hideThreshold) {
          await Listing.db.updateWhere(
            session,
            columnValues: (t) => [t.hidden(true)],
            where: (t) => t.id.equals(listingId),
            transaction: transaction,
          );
        }
      }
      return report;
    });
  }
}
