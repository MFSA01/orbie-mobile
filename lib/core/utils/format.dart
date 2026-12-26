import 'package:intl/intl.dart';

final _thousands = RegExp(r'\B(?=(\d{3})+(?!\d))');

/// `2920` menjadi `Rp 2.920` di kedua bahasa.
String formatRupiah(int value) =>
    'Rp ${'$value'.replaceAllMapped(_thousands, (_) => '.')}';

String formatDate(DateTime value, String languageCode) =>
    DateFormat('d MMM y', languageCode).format(value.toLocal());
