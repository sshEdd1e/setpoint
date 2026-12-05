import 'package:flutter/material.dart';

/// Centraliza o conteúdo e limita a largura, para a página ficar legível
/// tanto no computador quanto no celular (aplicação web responsiva).
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child, this.maxWidth = 960});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }
}
