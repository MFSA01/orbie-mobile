import 'package:flutter/material.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../domain/entities/catalog_product.dart';
import '../../domain/entities/saved_design.dart';
import '../../domain/entities/validation_outcome.dart';
import '../state/toast_state.dart';

extension OrbieContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  TextTheme get text => Theme.of(this).textTheme;
  String get lang => Localizations.localeOf(this).languageCode;
}

extension SlotDisplayName on SavedSlotRecord {
  /// Nama dari pengguna, atau nama otomatis sesuai bahasa aktif.
  String nameIn(AppLocalizations l10n) =>
      displayName.isEmpty ? l10n.slotName(slotId) : displayName;
}

extension RoleLabel on ProductRole {
  String labelIn(AppLocalizations l10n) => switch (this) {
    ProductRole.chain => l10n.roleChain,
    ProductRole.charm => l10n.roleCharm,
    ProductRole.connector => l10n.roleConnector,
    ProductRole.base => l10n.roleBase,
  };
}

LocalizedMessage rejectionMessage(Rejection r) =>
    (l10n) => switch (r.reason) {
      RejectionReason.slotsFull => l10n.rejectFull,
      RejectionReason.chainTooShort => l10n.rejectShort(r.capacity, r.used),
      RejectionReason.structuralPart => l10n.rejectStructural,
      RejectionReason.invalidChoice => l10n.rejectInvalid,
      RejectionReason.restoreMismatch => l10n.rejectRestore,
    };
