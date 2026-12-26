import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';

typedef LocalizedMessage = String Function(AppLocalizations l10n);

class ToastData {
  const ToastData(
    this.message, {
    this.isError = false,
    this.actionLabel,
    this.onAction,
  });

  final LocalizedMessage message;
  final bool isError;
  final LocalizedMessage? actionLabel;
  final VoidCallback? onAction;
}

/// Satu pesan singkat. Pesan gagal menetap sampai ditutup.
class ToastNotifier extends Notifier<ToastData?> {
  Timer? _timer;

  @override
  ToastData? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void show(ToastData toast) {
    _timer?.cancel();
    state = toast;
    if (!toast.isError) {
      _timer = Timer(Duration(seconds: toast.onAction == null ? 4 : 7), hide);
    }
  }

  void error(LocalizedMessage message) =>
      show(ToastData(message, isError: true));

  void hide() {
    _timer?.cancel();
    state = null;
  }
}

final toastProvider = NotifierProvider<ToastNotifier, ToastData?>(
  ToastNotifier.new,
);
