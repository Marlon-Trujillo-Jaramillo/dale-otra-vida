import 'package:dale_otra_vida_client/dale_otra_vida_client.dart';
import 'package:flutter/material.dart';

import '../../client.dart';
import '../../core/theme/app_colors.dart';

/// Blocks a member on the server. Tests replace it.
typedef BlockSender = Future<void> Function(int userId);

Future<void> _blockOnServer(int userId) => client.block.block(userId);

/// Asks for confirmation and blocks [userId]. Returns true when the member
/// was blocked.
Future<bool> confirmAndBlock(
  BuildContext context, {
  required int userId,
  required String displayName,
  BlockSender block = _blockOnServer,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('¿Bloquear a $displayName?'),
      content: const Text(
        'No podrán escribirse ni ver las publicaciones del otro. '
        'Puedes desbloquear desde tu perfil.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text(
            'Bloquear',
            style: TextStyle(color: AppColors.danger),
          ),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  try {
    await block(userId);
  } on DemoModeException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
    return false;
  } on NotAllowedException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
    return false;
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('No pudimos bloquear. Inténtalo de nuevo.')),
    );
    return false;
  }
  messenger.showSnackBar(SnackBar(content: Text('Bloqueaste a $displayName.')));
  return true;
}
