import 'package:xraiappv2/features/partner/models/family_photo.dart';

class FamilyHead {
  const FamilyHead({
    required this.fullName,
    required this.dateOfBirth,
    required this.age,
    required this.gender,
    this.loanNumber = '',
    this.mobileNumber = '',
    this.photo,
  });

  final String fullName;
  final String loanNumber;
  final String dateOfBirth;
  final int age;
  final String mobileNumber;
  final String gender;
  final FamilyPhoto? photo;
}
