import 'package:flutter/painting.dart';

/// Token warna dari DESIGN.md bagian 2.1 dan 2.2.
abstract final class OrbieColors {
  static const pink = Color(0xFFFF72B6);
  static const softPink = Color(0xFFFFE4F1);
  static const blue = Color(0xFF5263FF);
  static const blueDeep = Color(0xFF4553E6);
  static const ink = Color(0xFF25243A);
  static const inkMuted = Color(0xFF5A5872);
  static const frost = Color(0xFFF6F7FC);
  static const paper = Color(0xFFFFFFFF);
  static const mist = Color(0xFFF4F6FC);
  static const cardLine = Color(0xFFD7DDEB);
  static const chrome = Color(0xFFB8C3D5);
  static const success = Color(0xFFE4F7EF);
  static const warning = Color(0xFFFFF0CC);
  static const error = Color(0xFFFFE1E6);
  static const errorText = Color(0xFF8E3349);
  static const lilac = Color(0xFFBDA9FF);
  static const cyan = Color(0xFF83E7F2);

  // Turunan pastel
  static const violet = Color(0xFF8B6BFF);
  static const fold = Color(0xFFD3C6FF);
  static const pinkTint = Color(0xFFFFF3F9);
  static const pinkLine = Color(0xFFFF9CCB);
  static const warningLine = Color(0xFFF3DDA6);

  // Teks di atas kartu malam
  static const nightText = Color(0xFFD5D3EA);

  // Warna keadaan
  static const outlinePressed = Color(0xFFEEF1FF);
  static const iconPressed = Color(0xFFE9ECF8);
  static const inputLine = Color(0xFF7A87A1);
  static const placeholder = Color(0xFF6E6C86);
  static const inputError = Color(0xFFFFF7F8);
  static const successText = Color(0xFF1C6B4B);
  static const scrim = Color(0x7A25243A);

  // Kartu folder di Koleksi
  static const folderLine = Color(0xFFD5D9EC);

  // Latar gambar profil
  static const avatarTints = [
    softPink,
    success,
    outlinePressed,
    warning,
    Color(0xFFE3F8FB),
    Color(0xFFF0EBFF),
  ];

  /// Ubin ikon di menu Profil, bergiliran.
  static const menuTiles = [
    Color(0xFFFFD6E8),
    Color(0xFFDDD2FF),
    Color(0xFFC9F3F8),
  ];
}
