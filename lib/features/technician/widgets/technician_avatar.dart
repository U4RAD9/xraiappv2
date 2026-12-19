import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';

class TechnicianAvatar extends StatelessWidget {
  const TechnicianAvatar({
    required this.name,
    required this.size,
    this.imageAsset,
    super.key,
  });

  final String name;
  final double size;
  final String? imageAsset;

  @override
  Widget build(BuildContext context) {
    final image = imageAsset;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.softTeal,
      backgroundImage: image == null ? null : AssetImage(image),
      child: image == null
          ? Text(
              _initials,
              style: TextStyle(
                color: AppColors.teal,
                fontSize: size * 0.28,
                fontWeight: FontWeight.w800,
              ),
            )
          : null,
    );
  }

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2);
    final initials = parts.map((part) => part[0].toUpperCase()).join();
    return initials.isEmpty ? '?' : initials;
  }
}
