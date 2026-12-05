import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

final _nilId = UuidValue.fromString('00000000-0000-0000-0000-000000000000');

extension PublicProfile on MemberProfile {
  /// What other members may see of this profile: no home location, no
  /// internal auth id and no record of the data-policy acceptance. Use it for
  /// every profile that is not the caller's own.
  MemberProfile get publicView => copyWith(
    latitude: null,
    longitude: null,
    authUserId: _nilId,
    privacyAcceptedVersion: null,
    privacyAcceptedAt: null,
  );
}
