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
import 'package:dale_otra_vida_server/src/generated/account_type.dart'
    as _izng2pbk;
import 'package:dale_otra_vida_server/src/generated/category.dart' as _ibils2fp;
import 'package:dale_otra_vida_server/src/generated/listing.dart' as _ikgalg9n;
import 'package:dale_otra_vida_server/src/generated/listing_status.dart'
    as _icdnh3n6;
import 'package:dale_otra_vida_server/src/generated/listing_type.dart'
    as _ihn74j41;
import 'package:dale_otra_vida_server/src/generated/loan_outcome.dart'
    as _iklnyynf;
import 'package:dale_otra_vida_server/src/generated/message_kind.dart'
    as _in7kqln3;
import 'package:dale_otra_vida_server/src/generated/report_reason.dart'
    as _ib8wmkpc;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/google_idp_endpoint.dart' as _i71axiz0;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../blocks/block_endpoint.dart' as _icjtblqz;
import '../chat/chat_endpoint.dart' as _i3w57des;
import '../demo/demo_endpoint.dart' as _i46mxkwc;
import '../feedback/feedback_endpoint.dart' as _i3n4p88h;
import '../identity/identity_endpoint.dart' as _iyf8mysx;
import '../listings/listing_endpoint.dart' as _i9qx1xff;
import '../notifications/notification_endpoint.dart' as _ibyw8x7k;
import '../profile/profile_endpoint.dart' as _i6ky944g;
import '../push/push_endpoint.dart' as _ii21ahkp;
import '../reports/report_endpoint.dart' as _iqte9uvc;
import '../requests/request_endpoint.dart' as _ibwuu02n;
import '../reviews/review_endpoint.dart' as _i1vkl601;
import '../stats/stats_endpoint.dart' as _ibh8msu8;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'googleIdp': _i71axiz0.GoogleIdpEndpoint()
        ..initialize(
          server,
          'googleIdp',
          null,
        ),
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'block': _icjtblqz.BlockEndpoint()
        ..initialize(
          server,
          'block',
          null,
        ),
      'chat': _i3w57des.ChatEndpoint()
        ..initialize(
          server,
          'chat',
          null,
        ),
      'demo': _i46mxkwc.DemoEndpoint()
        ..initialize(
          server,
          'demo',
          null,
        ),
      'feedback': _i3n4p88h.FeedbackEndpoint()
        ..initialize(
          server,
          'feedback',
          null,
        ),
      'identity': _iyf8mysx.IdentityEndpoint()
        ..initialize(
          server,
          'identity',
          null,
        ),
      'listing': _i9qx1xff.ListingEndpoint()
        ..initialize(
          server,
          'listing',
          null,
        ),
      'notification': _ibyw8x7k.NotificationEndpoint()
        ..initialize(
          server,
          'notification',
          null,
        ),
      'profile': _i6ky944g.ProfileEndpoint()
        ..initialize(
          server,
          'profile',
          null,
        ),
      'push': _ii21ahkp.PushEndpoint()
        ..initialize(
          server,
          'push',
          null,
        ),
      'report': _iqte9uvc.ReportEndpoint()
        ..initialize(
          server,
          'report',
          null,
        ),
      'request': _ibwuu02n.RequestEndpoint()
        ..initialize(
          server,
          'request',
          null,
        ),
      'review': _i1vkl601.ReviewEndpoint()
        ..initialize(
          server,
          'review',
          null,
        ),
      'stats': _ibh8msu8.StatsEndpoint()
        ..initialize(
          server,
          'stats',
          null,
        ),
    };
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(
              name: 'newPassword',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['googleIdp'] = _is.EndpointConnector(
      name: 'googleIdp',
      endpoint: endpoints['googleIdp']!,
      methodConnectors: {
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'idToken': _is.ParameterDescription(
              name: 'idToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'accessToken': _is.ParameterDescription(
              name: 'accessToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['googleIdp'] as _i71axiz0.GoogleIdpEndpoint).login(
                    session,
                    idToken: params['idToken'],
                    accessToken: params['accessToken'],
                  ),
        ),
        'loginWithCode': _is.MethodConnector(
          name: 'loginWithCode',
          params: {
            'code': _is.ParameterDescription(
              name: 'code',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'codeVerifier': _is.ParameterDescription(
              name: 'codeVerifier',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'redirectUri': _is.ParameterDescription(
              name: 'redirectUri',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['googleIdp'] as _i71axiz0.GoogleIdpEndpoint)
                  .loginWithCode(
                    session,
                    code: params['code'],
                    codeVerifier: params['codeVerifier'],
                    redirectUri: params['redirectUri'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['googleIdp'] as _i71axiz0.GoogleIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['block'] = _is.EndpointConnector(
      name: 'block',
      endpoint: endpoints['block']!,
      methodConnectors: {
        'block': _is.MethodConnector(
          name: 'block',
          params: {
            'userId': _is.ParameterDescription(
              name: 'userId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['block'] as _icjtblqz.BlockEndpoint).block(
                session,
                params['userId'],
              ),
        ),
        'unblock': _is.MethodConnector(
          name: 'unblock',
          params: {
            'userId': _is.ParameterDescription(
              name: 'userId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['block'] as _icjtblqz.BlockEndpoint).unblock(
                    session,
                    params['userId'],
                  ),
        ),
        'mine': _is.MethodConnector(
          name: 'mine',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['block'] as _icjtblqz.BlockEndpoint).mine(session),
        ),
      },
    );
    connectors['chat'] = _is.EndpointConnector(
      name: 'chat',
      endpoint: endpoints['chat']!,
      methodConnectors: {
        'conversations': _is.MethodConnector(
          name: 'conversations',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _i3w57des.ChatEndpoint)
                  .conversations(session),
        ),
        'conversation': _is.MethodConnector(
          name: 'conversation',
          params: {
            'conversationId': _is.ParameterDescription(
              name: 'conversationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['chat'] as _i3w57des.ChatEndpoint).conversation(
                    session,
                    params['conversationId'],
                  ),
        ),
        'messages': _is.MethodConnector(
          name: 'messages',
          params: {
            'conversationId': _is.ParameterDescription(
              name: 'conversationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'beforeId': _is.ParameterDescription(
              name: 'beforeId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _i3w57des.ChatEndpoint).messages(
                session,
                params['conversationId'],
                beforeId: params['beforeId'],
                limit: params['limit'],
              ),
        ),
        'send': _is.MethodConnector(
          name: 'send',
          params: {
            'conversationId': _is.ParameterDescription(
              name: 'conversationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'text': _is.ParameterDescription(
              name: 'text',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'kind': _is.ParameterDescription(
              name: 'kind',
              type: _is.getType<_in7kqln3.MessageKind?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _i3w57des.ChatEndpoint).send(
                session,
                params['conversationId'],
                params['text'],
                kind: params['kind'],
              ),
        ),
        'markRead': _is.MethodConnector(
          name: 'markRead',
          params: {
            'conversationId': _is.ParameterDescription(
              name: 'conversationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _i3w57des.ChatEndpoint).markRead(
                session,
                params['conversationId'],
              ),
        ),
        'unreadTotal': _is.MethodConnector(
          name: 'unreadTotal',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _i3w57des.ChatEndpoint)
                  .unreadTotal(session),
        ),
        'typing': _is.MethodConnector(
          name: 'typing',
          params: {
            'conversationId': _is.ParameterDescription(
              name: 'conversationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['chat'] as _i3w57des.ChatEndpoint).typing(
                session,
                params['conversationId'],
              ),
        ),
        'subscribe': _is.MethodStreamConnector(
          name: 'subscribe',
          params: {
            'conversationId': _is.ParameterDescription(
              name: 'conversationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['chat'] as _i3w57des.ChatEndpoint).subscribe(
                session,
                params['conversationId'],
              ),
        ),
        'typingEvents': _is.MethodStreamConnector(
          name: 'typingEvents',
          params: {
            'conversationId': _is.ParameterDescription(
              name: 'conversationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['chat'] as _i3w57des.ChatEndpoint).typingEvents(
                session,
                params['conversationId'],
              ),
        ),
        'inbox': _is.MethodStreamConnector(
          name: 'inbox',
          params: {},
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['chat'] as _i3w57des.ChatEndpoint).inbox(session),
        ),
      },
    );
    connectors['demo'] = _is.EndpointConnector(
      name: 'demo',
      endpoint: endpoints['demo']!,
      methodConnectors: {
        'signIn': _is.MethodConnector(
          name: 'signIn',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['demo'] as _i46mxkwc.DemoEndpoint).signIn(session),
        ),
      },
    );
    connectors['feedback'] = _is.EndpointConnector(
      name: 'feedback',
      endpoint: endpoints['feedback']!,
      methodConnectors: {
        'send': _is.MethodConnector(
          name: 'send',
          params: {
            'message': _is.ParameterDescription(
              name: 'message',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'rating': _is.ParameterDescription(
              name: 'rating',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'screen': _is.ParameterDescription(
              name: 'screen',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'platform': _is.ParameterDescription(
              name: 'platform',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['feedback'] as _i3n4p88h.FeedbackEndpoint).send(
                    session,
                    params['message'],
                    rating: params['rating'],
                    screen: params['screen'],
                    platform: params['platform'],
                  ),
        ),
      },
    );
    connectors['identity'] = _is.EndpointConnector(
      name: 'identity',
      endpoint: endpoints['identity']!,
      methodConnectors: {
        'mine': _is.MethodConnector(
          name: 'mine',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['identity'] as _iyf8mysx.IdentityEndpoint)
                  .mine(session),
        ),
        'uploadDescription': _is.MethodConnector(
          name: 'uploadDescription',
          params: {
            'kind': _is.ParameterDescription(
              name: 'kind',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['identity'] as _iyf8mysx.IdentityEndpoint)
                  .uploadDescription(
                    session,
                    params['kind'],
                  ),
        ),
        'submit': _is.MethodConnector(
          name: 'submit',
          params: {
            'documentNumber': _is.ParameterDescription(
              name: 'documentNumber',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'frontPath': _is.ParameterDescription(
              name: 'frontPath',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'selfiePath': _is.ParameterDescription(
              name: 'selfiePath',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'consent': _is.ParameterDescription(
              name: 'consent',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['identity'] as _iyf8mysx.IdentityEndpoint).submit(
                    session,
                    documentNumber: params['documentNumber'],
                    frontPath: params['frontPath'],
                    selfiePath: params['selfiePath'],
                    consent: params['consent'],
                  ),
        ),
        'isAdmin': _is.MethodConnector(
          name: 'isAdmin',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['identity'] as _iyf8mysx.IdentityEndpoint)
                  .isAdmin(session),
        ),
        'pending': _is.MethodConnector(
          name: 'pending',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['identity'] as _iyf8mysx.IdentityEndpoint)
                  .pending(session),
        ),
        'photo': _is.MethodConnector(
          name: 'photo',
          params: {
            'verificationId': _is.ParameterDescription(
              name: 'verificationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'kind': _is.ParameterDescription(
              name: 'kind',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['identity'] as _iyf8mysx.IdentityEndpoint).photo(
                    session,
                    params['verificationId'],
                    params['kind'],
                  ),
        ),
        'review': _is.MethodConnector(
          name: 'review',
          params: {
            'verificationId': _is.ParameterDescription(
              name: 'verificationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'approve': _is.ParameterDescription(
              name: 'approve',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['identity'] as _iyf8mysx.IdentityEndpoint).review(
                    session,
                    params['verificationId'],
                    approve: params['approve'],
                    reason: params['reason'],
                  ),
        ),
      },
    );
    connectors['listing'] = _is.EndpointConnector(
      name: 'listing',
      endpoint: endpoints['listing']!,
      methodConnectors: {
        'photoUploadDescription': _is.MethodConnector(
          name: 'photoUploadDescription',
          params: {
            'fileExtension': _is.ParameterDescription(
              name: 'fileExtension',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['listing'] as _i9qx1xff.ListingEndpoint)
                  .photoUploadDescription(
                    session,
                    params['fileExtension'],
                  ),
        ),
        'verifyPhotoUpload': _is.MethodConnector(
          name: 'verifyPhotoUpload',
          params: {
            'path': _is.ParameterDescription(
              name: 'path',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['listing'] as _i9qx1xff.ListingEndpoint)
                  .verifyPhotoUpload(
                    session,
                    params['path'],
                  ),
        ),
        'create': _is.MethodConnector(
          name: 'create',
          params: {
            'listing': _is.ParameterDescription(
              name: 'listing',
              type: _is.getType<_ikgalg9n.Listing>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['listing'] as _i9qx1xff.ListingEndpoint).create(
                    session,
                    params['listing'],
                  ),
        ),
        'update': _is.MethodConnector(
          name: 'update',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'changes': _is.ParameterDescription(
              name: 'changes',
              type: _is.getType<_ikgalg9n.Listing>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['listing'] as _i9qx1xff.ListingEndpoint).update(
                    session,
                    params['id'],
                    params['changes'],
                  ),
        ),
        'feed': _is.MethodConnector(
          name: 'feed',
          params: {
            'type': _is.ParameterDescription(
              name: 'type',
              type: _is.getType<_ihn74j41.ListingType?>(),
              nullable: true,
            ),
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<_ibils2fp.Category?>(),
              nullable: true,
            ),
            'query': _is.ParameterDescription(
              name: 'query',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'latitude': _is.ParameterDescription(
              name: 'latitude',
              type: _is.getType<double?>(),
              nullable: true,
            ),
            'longitude': _is.ParameterDescription(
              name: 'longitude',
              type: _is.getType<double?>(),
              nullable: true,
            ),
            'nearest': _is.ParameterDescription(
              name: 'nearest',
              type: _is.getType<bool?>(),
              nullable: true,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'offset': _is.ParameterDescription(
              name: 'offset',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['listing'] as _i9qx1xff.ListingEndpoint).feed(
                    session,
                    type: params['type'],
                    category: params['category'],
                    query: params['query'],
                    latitude: params['latitude'],
                    longitude: params['longitude'],
                    nearest: params['nearest'],
                    limit: params['limit'],
                    offset: params['offset'],
                  ),
        ),
        'inArea': _is.MethodConnector(
          name: 'inArea',
          params: {
            'south': _is.ParameterDescription(
              name: 'south',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'west': _is.ParameterDescription(
              name: 'west',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'north': _is.ParameterDescription(
              name: 'north',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'east': _is.ParameterDescription(
              name: 'east',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'type': _is.ParameterDescription(
              name: 'type',
              type: _is.getType<_ihn74j41.ListingType?>(),
              nullable: true,
            ),
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<_ibils2fp.Category?>(),
              nullable: true,
            ),
            'latitude': _is.ParameterDescription(
              name: 'latitude',
              type: _is.getType<double?>(),
              nullable: true,
            ),
            'longitude': _is.ParameterDescription(
              name: 'longitude',
              type: _is.getType<double?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['listing'] as _i9qx1xff.ListingEndpoint).inArea(
                    session,
                    south: params['south'],
                    west: params['west'],
                    north: params['north'],
                    east: params['east'],
                    type: params['type'],
                    category: params['category'],
                    latitude: params['latitude'],
                    longitude: params['longitude'],
                  ),
        ),
        'byId': _is.MethodConnector(
          name: 'byId',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'latitude': _is.ParameterDescription(
              name: 'latitude',
              type: _is.getType<double?>(),
              nullable: true,
            ),
            'longitude': _is.ParameterDescription(
              name: 'longitude',
              type: _is.getType<double?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['listing'] as _i9qx1xff.ListingEndpoint).byId(
                    session,
                    params['id'],
                    latitude: params['latitude'],
                    longitude: params['longitude'],
                  ),
        ),
        'mine': _is.MethodConnector(
          name: 'mine',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['listing'] as _i9qx1xff.ListingEndpoint)
                  .mine(session),
        ),
        'closeLoan': _is.MethodConnector(
          name: 'closeLoan',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'outcome': _is.ParameterDescription(
              name: 'outcome',
              type: _is.getType<_iklnyynf.LoanOutcome>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['listing'] as _i9qx1xff.ListingEndpoint).closeLoan(
                    session,
                    params['id'],
                    params['outcome'],
                  ),
        ),
        'updateStatus': _is.MethodConnector(
          name: 'updateStatus',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'status': _is.ParameterDescription(
              name: 'status',
              type: _is.getType<_icdnh3n6.ListingStatus>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['listing'] as _i9qx1xff.ListingEndpoint)
                  .updateStatus(
                    session,
                    params['id'],
                    params['status'],
                  ),
        ),
      },
    );
    connectors['notification'] = _is.EndpointConnector(
      name: 'notification',
      endpoint: endpoints['notification']!,
      methodConnectors: {
        'list': _is.MethodConnector(
          name: 'list',
          params: {
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'offset': _is.ParameterDescription(
              name: 'offset',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notification'] as _ibyw8x7k.NotificationEndpoint)
                      .list(
                        session,
                        limit: params['limit'],
                        offset: params['offset'],
                      ),
        ),
        'unreadCount': _is.MethodConnector(
          name: 'unreadCount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notification'] as _ibyw8x7k.NotificationEndpoint)
                      .unreadCount(session),
        ),
        'markRead': _is.MethodConnector(
          name: 'markRead',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notification'] as _ibyw8x7k.NotificationEndpoint)
                      .markRead(
                        session,
                        params['id'],
                      ),
        ),
        'markAllRead': _is.MethodConnector(
          name: 'markAllRead',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notification'] as _ibyw8x7k.NotificationEndpoint)
                      .markAllRead(session),
        ),
      },
    );
    connectors['profile'] = _is.EndpointConnector(
      name: 'profile',
      endpoint: endpoints['profile']!,
      methodConnectors: {
        'me': _is.MethodConnector(
          name: 'me',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i6ky944g.ProfileEndpoint).me(
                session,
              ),
        ),
        'saveMe': _is.MethodConnector(
          name: 'saveMe',
          params: {
            'displayName': _is.ParameterDescription(
              name: 'displayName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'neighborhood': _is.ParameterDescription(
              name: 'neighborhood',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'latitude': _is.ParameterDescription(
              name: 'latitude',
              type: _is.getType<double?>(),
              nullable: true,
            ),
            'longitude': _is.ParameterDescription(
              name: 'longitude',
              type: _is.getType<double?>(),
              nullable: true,
            ),
            'accountType': _is.ParameterDescription(
              name: 'accountType',
              type: _is.getType<_izng2pbk.AccountType?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['profile'] as _i6ky944g.ProfileEndpoint).saveMe(
                    session,
                    displayName: params['displayName'],
                    neighborhood: params['neighborhood'],
                    latitude: params['latitude'],
                    longitude: params['longitude'],
                    accountType: params['accountType'],
                  ),
        ),
        'acceptPrivacy': _is.MethodConnector(
          name: 'acceptPrivacy',
          params: {
            'version': _is.ParameterDescription(
              name: 'version',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i6ky944g.ProfileEndpoint)
                  .acceptPrivacy(
                    session,
                    params['version'],
                  ),
        ),
        'updateMe': _is.MethodConnector(
          name: 'updateMe',
          params: {
            'displayName': _is.ParameterDescription(
              name: 'displayName',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'neighborhood': _is.ParameterDescription(
              name: 'neighborhood',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'accountType': _is.ParameterDescription(
              name: 'accountType',
              type: _is.getType<_izng2pbk.AccountType?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['profile'] as _i6ky944g.ProfileEndpoint).updateMe(
                    session,
                    displayName: params['displayName'],
                    neighborhood: params['neighborhood'],
                    accountType: params['accountType'],
                  ),
        ),
        'avatarUploadDescription': _is.MethodConnector(
          name: 'avatarUploadDescription',
          params: {
            'fileExtension': _is.ParameterDescription(
              name: 'fileExtension',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i6ky944g.ProfileEndpoint)
                  .avatarUploadDescription(
                    session,
                    params['fileExtension'],
                  ),
        ),
        'setAvatar': _is.MethodConnector(
          name: 'setAvatar',
          params: {
            'path': _is.ParameterDescription(
              name: 'path',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['profile'] as _i6ky944g.ProfileEndpoint).setAvatar(
                    session,
                    params['path'],
                  ),
        ),
        'byId': _is.MethodConnector(
          name: 'byId',
          params: {
            'profileId': _is.ParameterDescription(
              name: 'profileId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['profile'] as _i6ky944g.ProfileEndpoint).byId(
                    session,
                    params['profileId'],
                  ),
        ),
        'publicProfile': _is.MethodConnector(
          name: 'publicProfile',
          params: {
            'profileId': _is.ParameterDescription(
              name: 'profileId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['profile'] as _i6ky944g.ProfileEndpoint)
                  .publicProfile(
                    session,
                    params['profileId'],
                  ),
        ),
      },
    );
    connectors['push'] = _is.EndpointConnector(
      name: 'push',
      endpoint: endpoints['push']!,
      methodConnectors: {
        'enabled': _is.MethodConnector(
          name: 'enabled',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['push'] as _ii21ahkp.PushEndpoint).enabled(
                session,
              ),
        ),
        'register': _is.MethodConnector(
          name: 'register',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'platform': _is.ParameterDescription(
              name: 'platform',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['push'] as _ii21ahkp.PushEndpoint).register(
                session,
                params['token'],
                params['platform'],
              ),
        ),
        'unregister': _is.MethodConnector(
          name: 'unregister',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['push'] as _ii21ahkp.PushEndpoint).unregister(
                    session,
                    params['token'],
                  ),
        ),
      },
    );
    connectors['report'] = _is.EndpointConnector(
      name: 'report',
      endpoint: endpoints['report']!,
      methodConnectors: {
        'create': _is.MethodConnector(
          name: 'create',
          params: {
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<_ib8wmkpc.ReportReason>(),
              nullable: false,
            ),
            'reportedUserId': _is.ParameterDescription(
              name: 'reportedUserId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'listingId': _is.ParameterDescription(
              name: 'listingId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'details': _is.ParameterDescription(
              name: 'details',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['report'] as _iqte9uvc.ReportEndpoint).create(
                    session,
                    params['reason'],
                    reportedUserId: params['reportedUserId'],
                    listingId: params['listingId'],
                    details: params['details'],
                  ),
        ),
      },
    );
    connectors['request'] = _is.EndpointConnector(
      name: 'request',
      endpoint: endpoints['request']!,
      methodConnectors: {
        'create': _is.MethodConnector(
          name: 'create',
          params: {
            'listingId': _is.ParameterDescription(
              name: 'listingId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'message': _is.ParameterDescription(
              name: 'message',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'acceptTerms': _is.ParameterDescription(
              name: 'acceptTerms',
              type: _is.getType<bool?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['request'] as _ibwuu02n.RequestEndpoint).create(
                    session,
                    params['listingId'],
                    message: params['message'],
                    acceptTerms: params['acceptTerms'],
                  ),
        ),
        'forListing': _is.MethodConnector(
          name: 'forListing',
          params: {
            'listingId': _is.ParameterDescription(
              name: 'listingId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['request'] as _ibwuu02n.RequestEndpoint)
                  .forListing(
                    session,
                    params['listingId'],
                  ),
        ),
        'mine': _is.MethodConnector(
          name: 'mine',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['request'] as _ibwuu02n.RequestEndpoint)
                  .mine(session),
        ),
        'accept': _is.MethodConnector(
          name: 'accept',
          params: {
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['request'] as _ibwuu02n.RequestEndpoint).accept(
                    session,
                    params['requestId'],
                  ),
        ),
        'reject': _is.MethodConnector(
          name: 'reject',
          params: {
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['request'] as _ibwuu02n.RequestEndpoint).reject(
                    session,
                    params['requestId'],
                  ),
        ),
        'cancel': _is.MethodConnector(
          name: 'cancel',
          params: {
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['request'] as _ibwuu02n.RequestEndpoint).cancel(
                    session,
                    params['requestId'],
                  ),
        ),
      },
    );
    connectors['review'] = _is.EndpointConnector(
      name: 'review',
      endpoint: endpoints['review']!,
      methodConnectors: {
        'create': _is.MethodConnector(
          name: 'create',
          params: {
            'listingId': _is.ParameterDescription(
              name: 'listingId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'rating': _is.ParameterDescription(
              name: 'rating',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'comment': _is.ParameterDescription(
              name: 'comment',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['review'] as _i1vkl601.ReviewEndpoint).create(
                    session,
                    params['listingId'],
                    params['rating'],
                    comment: params['comment'],
                  ),
        ),
        'pending': _is.MethodConnector(
          name: 'pending',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['review'] as _i1vkl601.ReviewEndpoint)
                  .pending(session),
        ),
        'forMember': _is.MethodConnector(
          name: 'forMember',
          params: {
            'profileId': _is.ParameterDescription(
              name: 'profileId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'offset': _is.ParameterDescription(
              name: 'offset',
              type: _is.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['review'] as _i1vkl601.ReviewEndpoint).forMember(
                    session,
                    params['profileId'],
                    limit: params['limit'],
                    offset: params['offset'],
                  ),
        ),
      },
    );
    connectors['stats'] = _is.EndpointConnector(
      name: 'stats',
      endpoint: endpoints['stats']!,
      methodConnectors: {
        'community': _is.MethodConnector(
          name: 'community',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['stats'] as _ibh8msu8.StatsEndpoint)
                  .community(session),
        ),
      },
    );
  }
}
