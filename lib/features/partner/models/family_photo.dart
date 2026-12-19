import 'dart:typed_data';

class FamilyPhoto {
  const FamilyPhoto({required this.name, this.path, this.bytes});

  final String name;
  final String? path;
  final Uint8List? bytes;
}
