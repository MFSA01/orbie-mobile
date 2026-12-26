import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/orbie_colors.dart';
import '../../../domain/entities/account.dart';
import '../../../domain/entities/catalog_product.dart';
import '../../../domain/services/catalog_context.dart';
import '../../illustration/product_art.dart';
import '../../state/catalog_state.dart';
import '../../state/server_guard.dart';
import '../../state/session_state.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/orbie_text_field.dart';
import '../../widgets/tappable.dart';

List<CatalogProduct> _avatars(CatalogContext catalog) => [
  ...catalog.byRole(ProductRole.base),
  ...catalog.byRole(ProductRole.charm),
];

/// Gambar profil bundar dari ilustrasi produk.
class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({super.key, required this.productId, this.size = 72});

  final String productId;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final options = _avatars(ref.watch(catalogContextProvider));
    final found = options.indexWhere((p) => p.id == productId);
    final index = found < 0 ? 0 : found;
    final product = options[index];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: OrbieColors.avatarTints[index % OrbieColors.avatarTints.length],
      ),
      child: ProductArt(
        product: product,
        colorId: product.role == ProductRole.base ? 'pink' : null,
        size: size * 0.8,
      ),
    );
  }
}

class EditProfileForm extends ConsumerStatefulWidget {
  const EditProfileForm({super.key, required this.account});

  final Account account;

  @override
  ConsumerState<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends ConsumerState<EditProfileForm> {
  late final _name = TextEditingController(text: widget.account.name);
  late String _avatar = widget.account.avatarProductId;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final name = _name.text.trim();
    if (name.isEmpty || name.length > Account.maxNameLength) {
      setState(() => _error = name.isEmpty ? l10n.errName : l10n.errNameLong);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(sessionProvider.notifier)
          .updateProfile(name: name, avatarProductId: _avatar);
      if (mounted) Navigator.pop(context, true);
    } on ServerUnavailableException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.serverUnavailableMessage;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.changeFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = _avatars(ref.watch(catalogContextProvider));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.profilePicture, style: context.text.labelMedium),
        const SizedBox(height: 8),
        for (var i = 0; i < options.length; i += 3)
          Padding(
            padding: EdgeInsets.only(top: i > 0 ? 12 : 0),
            child: Row(
              children: [
                for (final p in options.skip(i).take(3))
                  Expanded(
                    child: Center(
                      child: Tappable(
                        onTap: () => setState(() => _avatar = p.id),
                        label: p.name.of(context.lang),
                        selected: p.id == _avatar,
                        radius: 999,
                        builder: (context, _) => Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              width: 3,
                              color: p.id == _avatar
                                  ? OrbieColors.blue
                                  : Colors.transparent,
                            ),
                          ),
                          child: ProfileAvatar(productId: p.id),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 20),
        OrbieTextField(
          label: l10n.name,
          controller: _name,
          error: _error,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: _busy ? null : _submit,
        ),
        const SizedBox(height: 16),
        OrbieButton(label: l10n.saveProfile, onPressed: _busy ? null : _submit),
      ],
    );
  }
}
