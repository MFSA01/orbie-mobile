import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/orbie_colors.dart';
import '../../../core/theme/orbie_theme.dart';
import '../../../domain/entities/account.dart';
import '../../../domain/entities/composition.dart';
import '../../illustration/composition_art.dart';
import '../../illustration/orbie_icons.dart';
import '../../illustration/orbie_star.dart';
import '../../state/catalog_state.dart';
import '../../state/composer_state.dart';
import '../../state/server_guard.dart';
import '../../state/session_state.dart';
import '../../state/toast_state.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/choices.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gradient_text.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/orbie_header.dart';
import '../../widgets/orbie_text_field.dart';
import '../../widgets/page_frame.dart';
import '../../widgets/tappable.dart';

enum AuthMode {
  logIn('/masuk'),
  signUp('/daftar');

  const AuthMode(this.path);

  final String path;
}

/// Layar yang membuka form ini, untuk label kembali dan gambar panel.
enum AuthOrigin {
  home,
  composer,
  collection,
  profile;

  static AuthOrigin parse(String? value) => switch (value) {
    'racik' => composer,
    'koleksi' => collection,
    'profil' => profile,
    _ => home,
  };

  String labelIn(AppLocalizations l10n) => switch (this) {
    home => l10n.navHome,
    composer => l10n.navComposer,
    collection => l10n.navCollection,
    profile => l10n.navProfile,
  };
}

/// Akun simulasi. Kata sandi hanya diperiksa panjangnya, lalu dibuang.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({
    super.key,
    required this.initialMode,
    this.origin = AuthOrigin.home,
  });

  final AuthMode initialMode;
  final AuthOrigin origin;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static const _minPassword = 8;

  late AuthMode _mode = widget.initialMode;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _consent = false;
  bool _visible = false;
  bool _submitted = false;
  bool _busy = false;
  AccountFailure? _failure;
  bool _failed = false;

  bool get _isSignUp => _mode == AuthMode.signUp;

  @override
  void dispose() {
    for (final c in [_name, _email, _password]) {
      c.dispose();
    }
    for (final f in [_nameFocus, _emailFocus, _passwordFocus]) {
      f.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() {
    _failure = null;
    _failed = false;
  });

  String? _nameError(AppLocalizations l10n) {
    final name = _name.text.trim();
    if (!_isSignUp) return null;
    if (name.isEmpty) return l10n.errName;
    return name.length > Account.maxNameLength ? l10n.errNameLong : null;
  }

  String? _emailError(AppLocalizations l10n) {
    if (!_emailPattern.hasMatch(_email.text.trim())) return l10n.errEmail;
    return switch (_failure) {
      AccountFailure.emailTaken => l10n.errEmailTaken,
      AccountFailure.emailUnknown => l10n.errEmailUnknown,
      null => null,
    };
  }

  String? _passwordError(AppLocalizations l10n) =>
      _password.text.length < _minPassword ? l10n.errPassword : null;

  Future<void> _submit() async {
    final l10n = context.l10n;
    setState(() {
      _submitted = true;
      _failed = false;
    });
    for (final (error, focus) in [
      (_nameError(l10n), _nameFocus),
      (_emailError(l10n), _emailFocus),
      (_passwordError(l10n), _passwordFocus),
    ]) {
      if (error != null) return focus.requestFocus();
    }
    if (_isSignUp && !_consent) return;
    setState(() => _busy = true);
    final session = ref.read(sessionProvider.notifier);
    final email = _email.text.trim().toLowerCase();
    try {
      if (_isSignUp) {
        await session.signUp(
          name: _name.text.trim(),
          email: email,
          password: _password.text,
        );
      } else {
        await session.logIn(email: email, password: _password.text);
      }
      if (!mounted) return;
      context.canPop() ? context.pop(true) : context.go('/profil');
    } on ServerUnavailableException {
      if (!mounted) return;
      setState(() => _busy = false);
      ref.read(toastProvider.notifier).error((l) => l.serverUnavailableMessage);
    } on AccountException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failure = e.failure;
      });
      _emailFocus.requestFocus();
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  void _leave() => context.canPop() ? context.pop(false) : context.go('/');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Saat baru berhasil masuk, layar ini sedang ditutup.
    final account = _busy ? null : ref.watch(sessionProvider).value;
    return Scaffold(
      body: PageFrame(
        header: OrbieHeader(
          backLabel: widget.origin.labelIn(l10n),
          onBack: _leave,
        ),
        body: PageBody(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: account != null
              ? [
                  _Panel(
                    title: l10n.alreadyIn,
                    body: l10n.alreadyInBody(account.name),
                    tall: true,
                    art: _art(),
                  ),
                  const SizedBox(height: 16),
                  OrbieButton(
                    label: l10n.openProfile,
                    onPressed: () => context.go('/profil'),
                  ),
                ]
              : _form(l10n),
        ),
      ),
    );
  }

  Composition? _art() {
    if (widget.origin == AuthOrigin.composer) {
      return ref.watch(composerProvider).composition;
    }
    return ref
        .watch(catalogContextProvider)
        .showcases
        .elementAtOrNull(_isSignUp ? 1 : 0);
  }

  List<Widget> _form(AppLocalizations l10n) {
    final longEnough = _password.text.length >= _minPassword;
    final helperColor = longEnough
        ? OrbieColors.successText
        : OrbieColors.inkMuted;
    String title(AuthMode m) => m == AuthMode.signUp ? l10n.signUp : l10n.logIn;
    return [
      _Panel(
        title: title(_mode),
        body: _isSignUp ? l10n.signUpBody : l10n.loginBody,
        tall: !_isSignUp,
        art: _art(),
      ),
      const SizedBox(height: 16),
      OrbieTabs(
        values: AuthMode.values,
        selected: _mode,
        labelOf: title,
        onChanged: (m) => setState(() {
          _mode = m;
          _submitted = false;
          _failure = null;
          _failed = false;
        }),
      ),
      const SizedBox(height: 18),
      AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            if (_isSignUp)
              OrbieTextField(
                label: l10n.name,
                controller: _name,
                focusNode: _nameFocus,
                hint: l10n.nameHint,
                error: _submitted ? _nameError(l10n) : null,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                onChanged: (_) => _changed(),
              ),
            OrbieTextField(
              label: l10n.email,
              controller: _email,
              focusNode: _emailFocus,
              hint: l10n.emailHint,
              error: _submitted ? _emailError(l10n) : null,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              onChanged: (_) => _changed(),
            ),
            // Tanpa autofill sandi: akun ini demo, jangan menawarkan sandi asli.
            OrbieTextField(
              label: l10n.password,
              controller: _password,
              focusNode: _passwordFocus,
              obscure: !_visible,
              error: _submitted ? _passwordError(l10n) : null,
              onChanged: (_) => _changed(),
              onSubmitted: _busy ? null : _submit,
              suffix: OrbieIconButton(
                icon: _visible ? OrbieIcons.eyeOff : OrbieIcons.eye,
                label: _visible ? l10n.hidePassword : l10n.showPassword,
                onPressed: () => setState(() => _visible = !_visible),
              ),
              helper: _isSignUp
                  ? Row(
                      spacing: 6,
                      children: [
                        OrbieIcon(
                          longEnough ? OrbieIcons.check : OrbieIcons.circle,
                          size: 18,
                          color: helperColor,
                        ),
                        Expanded(
                          child: Text(
                            l10n.passwordRule,
                            style: context.text.bodyMedium!.copyWith(
                              color: helperColor,
                            ),
                          ),
                        ),
                      ],
                    )
                  : null,
            ),
            if (_isSignUp)
              _Consent(
                value: _consent,
                error: _submitted && !_consent ? l10n.errConsent : null,
                onTap: () => setState(() => _consent = !_consent),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: OrbieIcon(OrbieIcons.info, color: OrbieColors.ink),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${l10n.demoTitle} ',
                          style: const TextStyle(
                            color: OrbieColors.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: l10n.demoBody),
                      ],
                    ),
                    style: context.text.bodyMedium,
                  ),
                ),
              ],
            ),
            if (_failed) InlineError(l10n.changeFailed),
            OrbieButton(label: title(_mode), onPressed: _busy ? null : _submit),
          ],
        ),
      ),
      const SizedBox(height: 2),
      OrbieButton(
        label: l10n.continueAsGuest,
        style: OrbieButtonStyle.text,
        onPressed: _leave,
      ),
    ];
  }
}

class _Consent extends StatelessWidget {
  const _Consent({required this.value, required this.onTap, this.error});

  final bool value;
  final VoidCallback onTap;
  final String? error;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TappableRow(
        onTap: onTap,
        toggled: value,
        minHeight: 44,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: value
                  ? OrbieColors.blue
                  : error == null
                  ? OrbieColors.paper
                  : OrbieColors.inputError,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: value
                    ? OrbieColors.blue
                    : error == null
                    ? OrbieColors.inputLine
                    : OrbieColors.errorText,
              ),
            ),
            child: value
                ? const OrbieIcon(
                    OrbieIcons.check,
                    size: 18,
                    stroke: 3,
                    color: OrbieColors.paper,
                  )
                : null,
          ),
          Expanded(
            child: Text(
              context.l10n.consent,
              style: context.text.bodyMedium!.copyWith(color: OrbieColors.ink),
            ),
          ),
        ],
      ),
      if (error != null) ...[const SizedBox(height: 6), InlineError(error!)],
    ],
  );
}

/// Panggung dengan rangkaian yang menggantung dari tepi atas.
class _Panel extends ConsumerWidget {
  const _Panel({
    required this.title,
    required this.body,
    required this.tall,
    this.art,
  });

  final String title;
  final String body;
  final bool tall;
  final Composition? art;

  static const _artWidth = 140.0;
  static const _artInset = 70.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(catalogContextProvider).rules;
    final short = MediaQuery.sizeOf(context).height <= 700;
    return StagePanel(
      minHeight: short
          ? 124
          : tall
          ? 236
          : 156,
      stars: StarPatterns.account,
      child: Stack(
        alignment: tall && !short ? Alignment.bottomLeft : Alignment.centerLeft,
        children: [
          if (art != null)
            Positioned(
              top: -12,
              right: 6,
              width: _artWidth,
              height:
                  24 +
                  _artWidth /
                      CompositionArt.aspectRatio(art!, rules, _artInset),
              child: Transform.rotate(
                angle: 5 * 3.1415926535 / 180,
                alignment: Alignment.topCenter,
                child: Column(
                  children: [
                    Container(
                      width: 3,
                      height: 36,
                      decoration: BoxDecoration(
                        color: OrbieColors.ink,
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    Expanded(
                      child: Transform.translate(
                        offset: const Offset(0, -12),
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          maxHeight: double.infinity,
                          child: AspectRatio(
                            aspectRatio: CompositionArt.aspectRatio(
                              art!,
                              rules,
                              _artInset,
                            ),
                            child: CompositionArt(
                              composition: art!,
                              rules: rules,
                              semanticLabel: context.l10n.compositionArt,
                              inset: _artInset,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              short ? 14 : 20,
              148,
              short ? 14 : 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GradientText(title, style: orbiePanelTitle),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: context.text.bodyLarge!.copyWith(height: 22 / 15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
