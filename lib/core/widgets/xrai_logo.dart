import 'package:flutter/material.dart';

class XraiLogo extends StatelessWidget {
  const XraiLogo({this.width = 74, this.height = 92, super.key});

  static const assetPath = 'assets/images/xrai_logo.png';

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      key: const ValueKey('xrai-logo'),
      width: width,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'XRAi logo',
    );
  }
}
