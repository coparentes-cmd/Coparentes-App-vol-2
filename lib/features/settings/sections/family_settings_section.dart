import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_strings.dart';
import '../../../models/models.dart';
import '../../../providers/app_provider.dart';
import '../../../theme/brand_tokens.dart';
import '../widgets/action_tile.dart';
import 'settings_focus.dart';
import '../widgets/children_settings_section.dart';
import '../widgets/info_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/settings_divider.dart';
import 'settings_handlers.dart';
import 'settings_section_scaffold.dart';

class FamilySettingsSection extends StatefulWidget {
  final SettingsFocus? focus;

  const FamilySettingsSection({super.key, this.focus});

  @override
  State<FamilySettingsSection> createState() => _FamilySettingsSectionState();
}

class _FamilySettingsSectionState extends State<FamilySettingsSection> {
  final _parentInviteKey = GlobalKey();
  final _addChildKey = GlobalKey();
  final _scrollController = ScrollController();
  bool _didApplyFocus = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _applyFocusIfNeeded() {
    if (_didApplyFocus || widget.focus == null) return;
    _didApplyFocus = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final key = widget.focus == SettingsFocus.parentInvite
          ? _parentInviteKey
          : _addChildKey;
      final ctx = key.currentContext;
      if (ctx != null) {
        await Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 350),
          alignment: 0.15,
        );
      }
      if (!mounted) return;
      if (widget.focus == SettingsFocus.parentInvite) {
        final ap = context.read<AppProvider>();
        final code = ap.currentWorkspace?.inviteCode;
        if (code != null && code.isNotEmpty) {
          await showParentInviteActions(context, inviteCode: code);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _applyFocusIfNeeded();
    final ap = context.watch<AppProvider>();
    final user = ap.currentUser;
    final workspace = ap.currentWorkspace;
    final canShowInviteCode = workspace?.inviteCode != null &&
        workspace!.inviteCode!.isNotEmpty &&
        (user?.role == UserRole.parentA || user?.role == UserRole.parentB);

    final parents = (workspace?.members ?? const <AppUser>[])
        .where((m) =>
            m.role == UserRole.parentA || m.role == UserRole.parentB)
        .toList();
    final otherParents =
        parents.where((m) => m.id != user?.id).toList();
    final hasOtherParent = otherParents.isNotEmpty;

    return SettingsSectionScaffold(
      groupName: context.tr('Rodzina'),
      body: ListView(
        controller: _scrollController,
        children: [
          SectionHeader(title: context.tr('RODZICE')),
          InfoTile(
            icon: Icons.person_outline,
            label: context.tr('Ty'),
            value:
                '${user?.name ?? '—'} · ${capitalizeRoleLabel(ap.parentFamilyRoleLabel(user))}',
            isDark: false,
          ),
          if (hasOtherParent) ...[
            const SettingsDivider(),
            for (final other in otherParents) ...[
              InfoTile(
                icon: Icons.person_outline,
                label: other.name,
                value:
                    '${capitalizeRoleLabel(ap.parentFamilyRoleLabel(other))} · ${context.tr('Dołączył')} ${formatJoinedDate(other.createdAt)}',
                isDark: false,
              ),
              if (other != otherParents.last) const SettingsDivider(),
            ],
          ] else if (canShowInviteCode) ...[
            const SettingsDivider(),
            KeyedSubtree(
              key: _parentInviteKey,
              child: ActionTile(
                icon: Icons.family_restroom_outlined,
                label: context.tr('Kod zaproszenia dla drugiego rodzica'),
                subtitle: workspace.inviteCodeExpiresAt != null
                    ? '${workspace.inviteCode!}\n${context.tr('Ważny do')} ${formatInviteExpiry(workspace.inviteCodeExpiresAt!)}'
                    : (workspace.inviteCode ?? '—'),
                color: BrandTokens.action,
                isDark: false,
                onTap: () => showParentInviteActions(
                  context,
                  inviteCode: workspace.inviteCode!,
                ),
              ),
            ),
          ],
          SectionHeader(title: context.tr('DZIECI')),
          ChildrenSettingsSection(
            children: workspace?.children ?? const [],
            userRole: user?.role,
            roleColor: BrandTokens.action,
            isDark: false,
            initiallyExpanded: widget.focus == SettingsFocus.addChild,
            addChildKey: _addChildKey,
            onAddChild: user?.role == UserRole.parentA
                ? () => openAddChild(context)
                : null,
            onCopyInvite: (child) {
              final code = child.inviteCode;
              if (code == null || code.isEmpty) return;
              copyInviteCode(context, code);
            },
            onEdit: (child) => showEditChild(context, child),
            onDelete: (child) => confirmDeleteChild(context, child),
            onResetPassword: (child) {
              final linkedId = child.linkedAccountId;
              if (linkedId == null) return;
              resetChildLoginPassword(context, childUserId: linkedId);
            },
          ),
          SectionHeader(title: context.tr('PRZESTRZEŃ')),
          ActionTile(
            icon: Icons.edit_outlined,
            label: context.tr('Nazwa przestrzeni'),
            subtitle: workspace?.name ?? '—',
            color: BrandTokens.action,
            isDark: false,
            onTap: () => showRenameWorkspace(context),
          ),
          const SizedBox(height: BrandTokens.space32),
        ],
      ),
    );
  }
}
