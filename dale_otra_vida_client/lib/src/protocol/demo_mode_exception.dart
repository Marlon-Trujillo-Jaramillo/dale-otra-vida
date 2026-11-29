/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Thrown when the read-only demo account tries to write.
abstract class DemoModeException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  DemoModeException._({required this.message});

  factory DemoModeException({required String message}) = _DemoModeExceptionImpl;

  factory DemoModeException.fromJson(Map<String, dynamic> jsonSerialization) {
    return DemoModeException(message: jsonSerialization['message'] as String);
  }

  String message;

  /// Returns a shallow copy of this [DemoModeException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DemoModeException copyWith({String? message});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DemoModeException',
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DemoModeException',
      'message': message,
    };
  }

  @override
  String toString() {
    return 'DemoModeException(message: $message)';
  }
}

class _DemoModeExceptionImpl extends DemoModeException {
  _DemoModeExceptionImpl({required String message}) : super._(message: message);

  /// Returns a shallow copy of this [DemoModeException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DemoModeException copyWith({String? message}) {
    return DemoModeException(message: message ?? this.message);
  }
}
