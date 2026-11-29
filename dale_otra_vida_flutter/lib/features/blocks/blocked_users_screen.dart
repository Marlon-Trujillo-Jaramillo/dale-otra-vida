import 'package:dale_otra_vida_client/dale_otra_vida_client.dart';
import 'package:flutter/material.dart';

import '../../client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/widgets.dart';

Future<List<MemberProfile>> _loadFromServer() => client.block.mine();

Future<void> _unblockOnServer(int userId) => client.block.unblock(userId);

/// Members the user blocked, each with an "Desbloquear" button.
class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({
    super.key,
    this.load = _loadFromServer,
    this.unblock = _unblockOnServer,
  });

  final Future<List<MemberProfile>> Function() load;
  final Future<void> Function(int userId) unblock;

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  List<MemberProfile>? _members;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final members = await widget.load();
      if (mounted) setState(() => _members = members);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _unblock(MemberProfile member) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.unblock(member.id!);
      if (!mounted) return;
      setState(
        () => _members = _members!.where((m) => m.id != member.id).toList(),
      );
      messenger.showSnackBar(
        SnackBar(content: Text('Desbloqueaste a ${member.displayName}.')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('No pudimos desbloquear. Inténtalo de nuevo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final members = _members;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text('Usuarios bloqueados'),
      ),
      body: members == null
          ? (_failed
                ? EmptyState(
                    icon: Icons.wifi_off_rounded,
                    title: 'No pudimos cargar la lista',
                    message: 'Revisa tu conexión e inténtalo de nuevo.',
                    actionLabel: 'Reintentar',
                    onAction: _load,
                  )
                : const Center(child: CircularProgressIndicator()))
          : members.isEmpty
          ? const EmptyState(
              icon: Icons.block,
              title: 'No has bloqueado a nadie',
              message: 'Si bloqueas a alguien, aparecerá aquí.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.l),
              itemCount: members.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
              itemBuilder: (context, index) {
                final member = members[index];
                return Row(
                  children: [
                    memberAvatar(member.displayName, member.avatarUrl),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: Text(
                        member.displayName,
                        style: AppTypography.bodyStrong,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _unblock(member),
                      child: const Text('Desbloquear'),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
