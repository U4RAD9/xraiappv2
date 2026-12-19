import 'package:flutter/foundation.dart';
import 'package:xraiappv2/features/partner/models/family_head.dart';
import 'package:xraiappv2/features/partner/models/family_member.dart';
import 'package:xraiappv2/features/partner/models/family_photo.dart';

enum FamilyHeadField { fullName, loanNumber, dateOfBirth, age, mobileNumber }

enum FamilyMemberField {
  fullName,
  relationship,
  dateOfBirth,
  age,
  mobileNumber,
}

class FamilyRegistrationViewModel extends ChangeNotifier {
  static const maximumFamilyMembers = 3;
  static const genders = ['Male', 'Female', 'Others'];
  static const relationships = [
    'Spouse',
    'Son',
    'Daughter',
    'Father',
    'Mother',
    'Brother',
    'Sister',
    'Other',
  ];

  final Map<String, String> _familyHeadErrors = {};
  final Map<String, String> _familyMemberErrors = {};
  final List<FamilyMember> _members = [];

  FamilyHead? _familyHead;
  int? _selectedMemberNumber;
  int? _editingMemberIndex;
  bool _familyHeadDraftActive = false;
  bool _familyMemberDraftActive = false;

  String familyHeadFullName = '';
  String familyHeadLoanNumber = '';
  String familyHeadDateOfBirth = '';
  String familyHeadAge = '';
  String familyHeadMobileNumber = '';
  String? familyHeadGender;
  FamilyPhoto? familyHeadPhoto;

  String memberFullName = '';
  String? memberRelationship;
  String memberDateOfBirth = '';
  String memberAge = '';
  String memberMobileNumber = '';
  String? memberGender;
  FamilyPhoto? memberPhoto;

  FamilyHead? get familyHead => _familyHead;

  FamilyHead get requiredFamilyHead =>
      _familyHead ??
      (throw StateError('Save the Family Head before adding family members.'));

  List<FamilyMember> get members => List.unmodifiable(_members);

  Map<String, String> get familyHeadErrors =>
      Map.unmodifiable(_familyHeadErrors);

  Map<String, String> get familyMemberErrors =>
      Map.unmodifiable(_familyMemberErrors);

  int get totalMemberCount => (_familyHead == null ? 0 : 1) + _members.length;

  bool get canAddMember =>
      _familyHead != null && totalMemberCount < maximumFamilyMembers;

  int get selectedMemberNumber => _selectedMemberNumber ?? 1;

  int get currentMemberNumber {
    final editingIndex = _editingMemberIndex;
    return editingIndex == null ? totalMemberCount + 1 : editingIndex + 2;
  }

  bool get isEditingMember => _editingMemberIndex != null;

  void beginFamilyHeadDraft() {
    if (_familyHeadDraftActive) return;
    final savedHead = _familyHead;
    if (savedHead != null) {
      familyHeadFullName = savedHead.fullName;
      familyHeadLoanNumber = savedHead.loanNumber;
      familyHeadDateOfBirth = savedHead.dateOfBirth;
      familyHeadAge = savedHead.age.toString();
      familyHeadMobileNumber = savedHead.mobileNumber;
      familyHeadGender = savedHead.gender;
      familyHeadPhoto = savedHead.photo;
    }
    _familyHeadDraftActive = true;
    _familyHeadErrors.clear();
    notifyListeners();
  }

  void updateFamilyHeadField(FamilyHeadField field, String value) {
    switch (field) {
      case FamilyHeadField.fullName:
        familyHeadFullName = value;
      case FamilyHeadField.loanNumber:
        familyHeadLoanNumber = value;
      case FamilyHeadField.dateOfBirth:
        familyHeadDateOfBirth = value;
      case FamilyHeadField.age:
        familyHeadAge = value;
      case FamilyHeadField.mobileNumber:
        familyHeadMobileNumber = value;
    }
    _familyHeadErrors.remove(field.name);
    notifyListeners();
  }

  void selectFamilyHeadGender(String gender) {
    if (!genders.contains(gender) || familyHeadGender == gender) return;
    familyHeadGender = gender;
    _familyHeadErrors.remove('gender');
    notifyListeners();
  }

  void setFamilyHeadPhoto(FamilyPhoto photo) {
    familyHeadPhoto = photo;
    notifyListeners();
  }

  void removeFamilyHeadPhoto() {
    if (familyHeadPhoto == null) return;
    familyHeadPhoto = null;
    notifyListeners();
  }

  bool saveFamilyHead() {
    final errors = <String, String>{};
    final gender = familyHeadGender;
    if (familyHeadFullName.trim().isEmpty) {
      errors[FamilyHeadField.fullName.name] = 'Enter the Family Head name.';
    }
    if (!_isValidDate(familyHeadDateOfBirth)) {
      errors[FamilyHeadField.dateOfBirth.name] =
          'Enter a valid date of birth (DD/MM/YYYY).';
    }
    if (!_isValidAge(familyHeadAge)) {
      errors[FamilyHeadField.age.name] = 'Enter a valid age.';
    }
    if (familyHeadMobileNumber.trim().isNotEmpty &&
        !_isValidMobile(familyHeadMobileNumber)) {
      errors[FamilyHeadField.mobileNumber.name] =
          'Enter a valid 10-digit mobile number.';
    }
    if (gender == null) {
      errors['gender'] = 'Select a gender.';
    }

    _familyHeadErrors
      ..clear()
      ..addAll(errors);
    if (_familyHeadErrors.isNotEmpty || gender == null) {
      notifyListeners();
      return false;
    }

    _familyHead = FamilyHead(
      fullName: familyHeadFullName.trim(),
      loanNumber: familyHeadLoanNumber.trim(),
      dateOfBirth: familyHeadDateOfBirth.trim(),
      age: int.parse(familyHeadAge.trim()),
      mobileNumber: familyHeadMobileNumber.trim(),
      gender: gender,
      photo: familyHeadPhoto,
    );
    _familyHeadDraftActive = false;
    _selectedMemberNumber ??= 1;
    notifyListeners();
    return true;
  }

  void selectMemberNumber(int memberNumber) {
    if (memberNumber < 1 || memberNumber > totalMemberCount) return;
    if (_selectedMemberNumber == memberNumber) return;
    _selectedMemberNumber = memberNumber;
    notifyListeners();
  }

  bool beginAddMember() {
    if (!canAddMember) return false;
    if (_familyMemberDraftActive && _editingMemberIndex == null) return true;
    _editingMemberIndex = null;
    _resetMemberDraft();
    _familyMemberDraftActive = true;
    _familyMemberErrors.clear();
    _selectedMemberNumber = currentMemberNumber;
    notifyListeners();
    return true;
  }

  bool beginEditMember(int memberIndex) {
    if (memberIndex < 0 || memberIndex >= _members.length) return false;
    if (_familyMemberDraftActive && _editingMemberIndex == memberIndex) {
      return true;
    }
    final member = _members[memberIndex];
    _editingMemberIndex = memberIndex;
    memberFullName = member.fullName;
    memberRelationship = member.relationship;
    memberDateOfBirth = member.dateOfBirth;
    memberAge = member.age.toString();
    memberMobileNumber = member.mobileNumber;
    memberGender = member.gender;
    memberPhoto = member.photo;
    _familyMemberDraftActive = true;
    _familyMemberErrors.clear();
    _selectedMemberNumber = member.memberNumber;
    notifyListeners();
    return true;
  }

  void updateFamilyMemberField(FamilyMemberField field, String value) {
    switch (field) {
      case FamilyMemberField.fullName:
        memberFullName = value;
      case FamilyMemberField.relationship:
        memberRelationship = value;
      case FamilyMemberField.dateOfBirth:
        memberDateOfBirth = value;
      case FamilyMemberField.age:
        memberAge = value;
      case FamilyMemberField.mobileNumber:
        memberMobileNumber = value;
    }
    _familyMemberErrors.remove(field.name);
    notifyListeners();
  }

  void selectMemberRelationship(String? relationship) {
    if (relationship != null && !relationships.contains(relationship)) return;
    if (memberRelationship == relationship) return;
    memberRelationship = relationship;
    _familyMemberErrors.remove(FamilyMemberField.relationship.name);
    notifyListeners();
  }

  void selectMemberGender(String gender) {
    if (!genders.contains(gender) || memberGender == gender) return;
    memberGender = gender;
    _familyMemberErrors.remove('gender');
    notifyListeners();
  }

  void setMemberPhoto(FamilyPhoto photo) {
    memberPhoto = photo;
    notifyListeners();
  }

  void removeMemberPhoto() {
    if (memberPhoto == null) return;
    memberPhoto = null;
    notifyListeners();
  }

  bool saveMember() {
    final errors = <String, String>{};
    final relationship = memberRelationship;
    final gender = memberGender;
    if (memberFullName.trim().isEmpty) {
      errors[FamilyMemberField.fullName.name] = 'Enter the member name.';
    }
    if (relationship == null) {
      errors[FamilyMemberField.relationship.name] =
          'Select a relationship to the Family Head.';
    }
    if (!_isValidDate(memberDateOfBirth)) {
      errors[FamilyMemberField.dateOfBirth.name] =
          'Enter a valid date of birth (DD/MM/YYYY).';
    }
    if (!_isValidAge(memberAge)) {
      errors[FamilyMemberField.age.name] = 'Enter a valid age.';
    }
    if (memberMobileNumber.trim().isNotEmpty &&
        !_isValidMobile(memberMobileNumber)) {
      errors[FamilyMemberField.mobileNumber.name] =
          'Enter a valid 10-digit mobile number.';
    }
    if (gender == null) {
      errors['gender'] = 'Select a gender.';
    }

    _familyMemberErrors
      ..clear()
      ..addAll(errors);
    if (_familyMemberErrors.isNotEmpty ||
        relationship == null ||
        gender == null) {
      notifyListeners();
      return false;
    }

    final editingIndex = _editingMemberIndex;
    if (editingIndex == null && !canAddMember) {
      _familyMemberErrors['memberLimit'] =
          'A maximum of 3 family members is allowed.';
      notifyListeners();
      return false;
    }

    final memberNumber = editingIndex == null
        ? totalMemberCount + 1
        : editingIndex + 2;
    final member = FamilyMember(
      memberNumber: memberNumber,
      fullName: memberFullName.trim(),
      relationship: relationship,
      dateOfBirth: memberDateOfBirth.trim(),
      age: int.parse(memberAge.trim()),
      mobileNumber: memberMobileNumber.trim(),
      gender: gender,
      photo: memberPhoto,
    );
    if (editingIndex == null) {
      _members.add(member);
    } else {
      _members[editingIndex] = member;
    }
    _selectedMemberNumber = memberNumber;
    _editingMemberIndex = null;
    _familyMemberDraftActive = false;
    _familyMemberErrors.clear();
    notifyListeners();
    return true;
  }

  void _resetMemberDraft() {
    memberFullName = '';
    memberRelationship = null;
    memberDateOfBirth = '';
    memberAge = '';
    memberMobileNumber = '';
    memberGender = null;
    memberPhoto = null;
  }

  bool _isValidMobile(String value) =>
      RegExp(r'^\d{10}$').hasMatch(value.trim());

  bool _isValidAge(String value) {
    final age = int.tryParse(value.trim());
    return age != null && age > 0;
  }

  bool _isValidDate(String value) {
    final parts = value.trim().split('/');
    if (parts.length != 3) return false;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null || year < 1900) {
      return false;
    }
    final date = DateTime(year, month, day);
    final isValid = date.year == year && date.month == month && date.day == day;
    return isValid && !date.isAfter(DateTime.now());
  }
}
