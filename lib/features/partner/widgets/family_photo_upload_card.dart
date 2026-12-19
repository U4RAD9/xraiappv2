import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/partner/models/family_photo.dart';

Future<FamilyPhoto?> pickFamilyPhoto() async {
  final files = await FilePicker.pickFiles(type: FileType.image);
  if (files.isEmpty) return null;
  final file = files.first;
  return FamilyPhoto(
    name: file.name,
    path: file.path,
    bytes: await file.readAsBytes(),
  );
}

class FamilyPhotoUploadCard extends StatelessWidget {
  const FamilyPhotoUploadCard({
    required this.label,
    required this.photo,
    required this.onChoose,
    required this.onRemove,
    this.emptyText = 'Choose file',
    super.key,
  });

  final String label;
  final FamilyPhoto? photo;
  final VoidCallback onChoose;
  final VoidCallback onRemove;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.dashboardText,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 7),
        Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onChoose,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              constraints: const BoxConstraints(minHeight: 66),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  FamilyPhotoAvatar(photo: photo, size: 43, showAddIcon: true),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          photo?.name ?? emptyText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.dashboardText,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        if (photo != null)
                          const Text(
                            'Tap to replace',
                            style: TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 10,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (photo != null)
                    IconButton(
                      key: const ValueKey('family-photo-remove'),
                      onPressed: onRemove,
                      tooltip: 'Remove photo',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.mutedText,
                        size: 18,
                      ),
                    )
                  else
                    const Icon(
                      Icons.upload_file_outlined,
                      color: AppColors.teal,
                      size: 19,
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class FamilyPhotoAvatar extends StatelessWidget {
  const FamilyPhotoAvatar({
    required this.photo,
    required this.size,
    this.showAddIcon = false,
    super.key,
  });

  final FamilyPhoto? photo;
  final double size;
  final bool showAddIcon;

  @override
  Widget build(BuildContext context) {
    final bytes = photo?.bytes;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bytes == null ? AppColors.softTeal : AppColors.white,
        border: Border.all(color: AppColors.teal, width: 1),
        image: bytes == null
            ? null
            : DecorationImage(image: MemoryImage(bytes), fit: BoxFit.cover),
      ),
      alignment: Alignment.center,
      child: bytes != null
          ? null
          : Icon(
              showAddIcon ? Icons.add_rounded : Icons.person_outline_rounded,
              size: size * 0.53,
              color: AppColors.teal,
            ),
    );
  }
}
