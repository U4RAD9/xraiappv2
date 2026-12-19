import 'package:xraiappv2/features/partner/models/family_photo.dart';

class FamilyMember {
  const FamilyMember({
    required this.memberNumber,
    required this.fullName,
    required this.relationship,
    required this.dateOfBirth,
    required this.age,
    required this.gender,
    this.mobileNumber = '',
    this.photo,
  });

  final int memberNumber;
  final String fullName;
  final String relationship;
  final String dateOfBirth;
  final int age;
  final String mobileNumber;
  final String gender;
  final FamilyPhoto? photo;
}
