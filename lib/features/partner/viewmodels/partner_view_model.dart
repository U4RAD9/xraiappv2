import 'package:flutter/foundation.dart';
import 'package:xraiappv2/features/partner/models/family_patient.dart';
import 'package:xraiappv2/features/partner/viewmodels/family_address_view_model.dart';
import 'package:xraiappv2/features/partner/viewmodels/family_registration_view_model.dart';
import 'package:xraiappv2/features/partner/models/health_package.dart';
import 'package:xraiappv2/features/partner/models/partner_profile.dart';
import 'package:xraiappv2/features/partner/models/partner_wallet.dart';

class PartnerViewModel extends ChangeNotifier {
  PartnerViewModel({
    this.profile = PartnerProfile.demo,
    this.wallet = PartnerWallet.demo,
    List<FamilyPatient>? familyPatients,
  }) : _familyPatients = List.unmodifiable(
         familyPatients ?? FamilyPatient.demoPatients,
       );

  final PartnerProfile profile;
  final PartnerWallet wallet;
  final FamilyAddressViewModel familyAddressViewModel =
      FamilyAddressViewModel();
  final FamilyRegistrationViewModel familyRegistrationViewModel =
      FamilyRegistrationViewModel();
  final List<FamilyPatient> _familyPatients;
  int _selectedTab = 0;
  late String _familyIdQuery = '';
  HealthPackage _selectedPackage = HealthPackage.demoPackage;
  HealthPackage? _confirmedPackage;

  int get selectedTab => _selectedTab;

  String get familyIdQuery => _familyIdQuery;

  HealthPackage get selectedPackage => _selectedPackage;

  HealthPackage? get confirmedPackage => _confirmedPackage;

  void selectPackage(HealthPackage package) {
    if (!HealthPackage.availablePackages.any(
      (availablePackage) => availablePackage.id == package.id,
    )) {
      return;
    }
    if (_selectedPackage.id == package.id) return;
    _selectedPackage = package;
    _confirmedPackage = null;
    notifyListeners();
  }

  HealthPackage confirmSelectedPackage() {
    final package = _selectedPackage;
    _confirmedPackage = package;
    notifyListeners();
    return package;
  }

  List<FamilyPatient> get familyPatients => List.unmodifiable(_familyPatients);

  List<FamilyPatient> get filteredFamilyPatients {
    final query = _familyIdQuery.trim().toLowerCase();
    if (query.isEmpty) return familyPatients;
    return List.unmodifiable(
      _familyPatients.where(
        (patient) => patient.familyId.toLowerCase().contains(query),
      ),
    );
  }

  void selectTab(int index) {
    if (index < 0 || index > 2 || index == _selectedTab) return;
    _selectedTab = index;
    notifyListeners();
  }

  void updateFamilyIdQuery(String value) {
    if (_familyIdQuery == value) return;
    _familyIdQuery = value;
    notifyListeners();
  }

  @override
  void dispose() {
    familyAddressViewModel.dispose();
    familyRegistrationViewModel.dispose();
    super.dispose();
  }
}
