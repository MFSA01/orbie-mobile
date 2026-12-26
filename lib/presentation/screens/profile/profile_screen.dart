import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_gradients.dart';
import '../../../core/theme/orbie_theme.dart';
import '../../../domain/entities/account.dart';
import '../../../domain/entities/saved_design.dart';
import '../../illustration/orbie_icons.dart';
import '../../state/saved_designs_state.dart';
import '../../state/server_guard.dart';
import '../../state/session_state.dart';
import '../../state/settings_state.dart';
import '../../state/toast_state.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/brand_links.dart';
import '../../widgets/choices.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gradient_text.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/orbie_card.dart';
import '../../widgets/orbie_header.dart';
import '../../widgets/orbie_sheet.dart';
import '../../widgets/page_frame.dart';
import '../../widgets/shaped_card.dart';
import '../../widgets/tappable.dart';
import 'edit_profile_form.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider);
    final account = session.value;
    return PageFrame(
      header: const OrbieHeader(),
      body: PageBody(
        children: [
          GradientText(l10n.navProfile, style: orbiePageTitle),
          const SizedBox(height: 16),
          if (!session.isLoading) ...[
            _Pass(account: account),
            if (account != null)
              _Group(
                title: l10n.account,
                rows: [
                  _row(
                    context,
                    OrbieIcons.person,
                    l10n.editProfile,
                    0,
                    () => _edit(context, ref, account),
                  ),
                  _row(
                    context,
                    OrbieIcons.folder,
                    l10n.myCollection,
                    1,
                    () => context.go('/koleksi'),
                  ),
                ],
              ),
          ],
          _Group(
            title: l10n.display,
            rows: const [_LanguageRow(), _MotionRow()],
          ),
          _Group(
            rows: [
              _row(
                context,
                OrbieIcons.help,
                l10n.help,
                0,
                () => _help(context),
              ),
              if (account != null) ...[
                _row(
                  context,
                  OrbieIcons.logOut,
                  l10n.logOut,
                  1,
                  () => _logOut(context, ref),
                ),
                _row(
                  context,
                  OrbieIcons.delete,
                  l10n.deleteAccount,
                  2,
                  () => _deleteAccount(context, ref),
                  color: OrbieColors.errorText,
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          QuestionTile(question: l10n.aboutTitle, answer: l10n.aboutBody),
          const SizedBox(height: 16),
          const BrandLinks(),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    OrbieIcons icon,
    String label,
    int tile,
    VoidCallback onTap, {
    Color color = OrbieColors.ink,
  }) => MenuRow(
    icon: icon,
    label: label,
    onTap: onTap,
    color: color,
    tile: OrbieColors.menuTiles[tile],
    minHeight: 56,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    trailing: OrbieIcon(
      OrbieIcons.forward,
      size: 18,
      color: color.withValues(alpha: 0.6),
    ),
  );

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    Account account,
  ) async {
    final saved = await showOrbieSheet<bool>(
      context,
      title: context.l10n.editProfile,
      builder: (_) => EditProfileForm(account: account),
    );
    if (saved == true && context.mounted) {
      ref.read(toastProvider.notifier).show(ToastData((l) => l.profileSaved));
    }
  }

  void _help(BuildContext context) {
    final l10n = context.l10n;
    showOrbieSheet<void>(
      context,
      title: l10n.help,
      builder: (_) => Column(
        children: [
          for (final (q, a) in [
            (l10n.help1Q, l10n.help1A),
            (l10n.help2Q, l10n.help2A),
            (l10n.help3Q, l10n.help3A),
            (l10n.help4Q, l10n.help4A),
          ])
            QuestionTile(question: q, answer: a, framed: false),
        ],
      ),
    );
  }

  Future<void> _logOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showChoiceSheet<bool>(
      context,
      title: l10n.logOutTitle,
      body: l10n.logOutBody,
      choices: [
        (label: l10n.logOut, style: OrbieButtonStyle.pink, value: true),
        (label: l10n.cancel, style: OrbieButtonStyle.outline, value: null),
      ],
    );
    if (confirmed != true || !context.mounted) return;
    await _run(
      ref,
      ref.read(sessionProvider.notifier).logOut,
      (l) => l.loggedOut,
    );
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showChoiceSheet<bool>(
      context,
      title: l10n.deleteAccountTitle,
      body: l10n.deleteAccountBody,
      choices: [
        (
          label: l10n.deleteAccount,
          style: OrbieButtonStyle.danger,
          value: true,
        ),
        (label: l10n.cancel, style: OrbieButtonStyle.outline, value: null),
      ],
    );
    if (confirmed != true || !context.mounted) return;
    await _run(
      ref,
      ref.read(sessionProvider.notifier).deleteAccount,
      (l) => l.accountDeleted,
    );
  }

  Future<void> _run(
    WidgetRef ref,
    Future<void> Function() action,
    LocalizedMessage done,
  ) async {
    final toast = ref.read(toastProvider.notifier);
    try {
      await action();
      toast.show(ToastData(done));
    } on ServerUnavailableException {
      toast.error((l) => l.serverUnavailableMessage);
    } on Object {
      toast.error((l) => l.changeFailed);
    }
  }
}

/// Kartu malam "ORBIÉ PASS": identitas akun, atau ajakan untuk tamu.
class _Pass extends ConsumerWidget {
  const _Pass({required this.account});

  final Account? account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = this.account;
    return NightPanel(
      child: Padding(
        padding: // Isi 18/14/20 ditambah bingkai 1.
        EdgeInsets.fromLTRB(
          19,
          15,
          19,
          account == null ? 15 : 21,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Text(
                context.l10n.passLabel,
                style: orbiePassLabel.copyWith(color: OrbieColors.cyan),
              ),
            ),
            const SizedBox(height: 12),
            if (account != null)
              _identity(context, ref, account)
            else
              ..._guest(context),
          ],
        ),
      ),
    );
  }

  Widget _identity(BuildContext context, WidgetRef ref, Account account) {
    final count = ref.watch(savedDesignsProvider).value?.length ?? 0;
    return Row(
      children: [
        ProfileAvatar(productId: account.avatarProductId),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                account.name,
                style: orbieSheetTitle.copyWith(color: OrbieColors.paper),
              ),
              Text(
                account.email,
                style: context.text.bodyMedium!.copyWith(
                  color: OrbieColors.nightText,
                ),
              ),
              Text(
                context.l10n.profileCount(count, SavedSlotRecord.slotCount),
                style: context.text.labelMedium!.copyWith(
                  height: 21 / 14,
                  color: OrbieColors.cyan,
                  fontFeatures: tabularFigures,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _guest(BuildContext context) {
    final l10n = context.l10n;
    return [
      Semantics(
        header: true,
        child: Text(
          l10n.guestTitle,
          style: orbieCardTitle.copyWith(color: OrbieColors.paper),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        l10n.guestBody,
        style: context.text.bodyLarge!.copyWith(color: OrbieColors.nightText),
      ),
      const SizedBox(height: 16),
      OrbieButton(
        label: l10n.signUp,
        style: OrbieButtonStyle.outline,
        onPressed: () => context.push('/daftar?dari=profil'),
      ),
      const SizedBox(height: 4),
      OrbieButton(
        label: l10n.logIn,
        style: OrbieButtonStyle.text,
        color: OrbieColors.cyan,
        onPressed: () => context.push('/masuk?dari=profil'),
      ),
    ];
  }
}

class _Group extends StatelessWidget {
  const _Group({this.title, required this.rows});

  final String? title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Semantics(
            header: true,
            child: Text(
              title!,
              style: context.text.labelMedium!.copyWith(
                color: OrbieColors.inkMuted,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        ShapedCard(
          clip: true,
          child: Column(
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0)
                  const ColoredBox(
                    color: OrbieColors.cardLine,
                    child: SizedBox(height: 1, width: double.infinity),
                  ),
                row,
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _LanguageRow extends ConsumerWidget {
  const _LanguageRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: Row(
      children: [
        IconTile(icon: OrbieIcons.globe, color: OrbieColors.menuTiles[0]),
        const SizedBox(width: 12),
        Expanded(
          child: Text(context.l10n.language, style: context.text.labelLarge),
        ),
        OrbieTabs(
          values: const ['id', 'en'],
          selected: ref.watch(settingsProvider).locale.languageCode,
          labelOf: (code) => code.toUpperCase(),
          semanticLabelOf: (code) =>
              code == 'id' ? 'Bahasa Indonesia' : 'English',
          expand: false,
          onChanged: ref.read(settingsProvider.notifier).setLanguage,
        ),
      ],
    ),
  );
}

class _MotionRow extends ConsumerWidget {
  const _MotionRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(settingsProvider).reduceMotion;
    return TappableRow(
      onTap: ref.read(settingsProvider.notifier).toggleReduceMotion,
      toggled: on,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        IconTile(icon: OrbieIcons.motion, color: OrbieColors.menuTiles[1]),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.reduceMotion, style: context.text.labelLarge),
              Text(
                context.l10n.reduceMotionBody,
                style: context.text.bodySmall!.copyWith(
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        AnimatedContainer(
          duration: OrbieMotion.of(context, OrbieMotion.press),
          width: 52,
          height: 32,
          padding: const EdgeInsets.all(4),
          alignment: on ? Alignment.centerRight : Alignment.centerLeft,
          decoration: ShapeDecoration(
            gradient: on ? OrbieGradients.switchOn : OrbieGradients.switchOff,
            shape: const StadiumBorder(),
          ),
          child: const DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: OrbieColors.paper,
            ),
            child: SizedBox.square(dimension: 24),
          ),
        ),
      ],
    );
  }
}
