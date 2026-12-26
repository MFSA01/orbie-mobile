import 'package:flutter/material.dart';

import 'backdrops.dart';

/// Isi halaman: bisa digulir, tepi 20, dan lebar maksimal 480.
class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 40),
  });

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    // Di bawah navigasi, padding bawah berisi tinggi bar dan area sistem.
    padding:
        padding + EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

/// Kerangka layar: latar pastel, area aman atas, header tetap, lalu isi.
class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.header, required this.body});

  final Widget header;
  final Widget body;

  @override
  Widget build(BuildContext context) => Backdrop.page(
    child: SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              header,
              Expanded(child: body),
            ],
          ),
        ),
      ),
    ),
  );
}
