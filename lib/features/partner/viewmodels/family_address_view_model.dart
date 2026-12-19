import 'package:flutter/foundation.dart';
import 'package:xraiappv2/features/partner/models/family_address.dart';

enum FamilyAddressField {
  mobileNumber,
  addressLine1,
  addressLine2,
  pincode,
  village,
  gramPanchayat,
  district,
  block,
  state,
}

class FamilyAddressViewModel extends ChangeNotifier {
  final Map<String, String> _errors = {};
  FamilyAddress? _savedAddress;

  String mobileNumber = '';
  String addressLine1 = '';
  String addressLine2 = '';
  String pincode = '';
  String village = '';
  String gramPanchayat = '';
  String district = '';
  String block = '';
  String state = '';

  Map<String, String> get errors => Map.unmodifiable(_errors);

  FamilyAddress? get savedAddress => _savedAddress;

  void updateField(FamilyAddressField field, String value) {
    switch (field) {
      case FamilyAddressField.mobileNumber:
        mobileNumber = value;
      case FamilyAddressField.addressLine1:
        addressLine1 = value;
      case FamilyAddressField.addressLine2:
        addressLine2 = value;
      case FamilyAddressField.pincode:
        pincode = value;
      case FamilyAddressField.village:
        village = value;
      case FamilyAddressField.gramPanchayat:
        gramPanchayat = value;
      case FamilyAddressField.district:
        district = value;
      case FamilyAddressField.block:
        block = value;
      case FamilyAddressField.state:
        state = value;
    }
    _errors.remove(field.name);
    _savedAddress = null;
    notifyListeners();
  }

  FamilyAddress? validateAndSave() {
    final nextErrors = <String, String>{};
    if (!RegExp(r'^\d{10}$').hasMatch(mobileNumber.trim())) {
      nextErrors[FamilyAddressField.mobileNumber.name] =
          'Enter a valid 10-digit mobile number.';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(pincode.trim())) {
      nextErrors[FamilyAddressField.pincode.name] =
          'Enter a valid 6-digit pincode.';
    }
    if (village.trim().isEmpty) {
      nextErrors[FamilyAddressField.village.name] = 'Enter a village.';
    }
    if (district.trim().isEmpty) {
      nextErrors[FamilyAddressField.district.name] = 'Enter a district.';
    }
    if (state.trim().isEmpty) {
      nextErrors[FamilyAddressField.state.name] = 'Enter a state.';
    }

    _errors
      ..clear()
      ..addAll(nextErrors);
    if (_errors.isNotEmpty) {
      _savedAddress = null;
      notifyListeners();
      return null;
    }

    _savedAddress = FamilyAddress(
      mobileNumber: mobileNumber.trim(),
      addressLine1: addressLine1.trim(),
      addressLine2: addressLine2.trim(),
      pincode: pincode.trim(),
      village: village.trim(),
      gramPanchayat: gramPanchayat.trim(),
      district: district.trim(),
      block: block.trim(),
      state: state.trim(),
    );
    notifyListeners();
    return _savedAddress;
  }
}
