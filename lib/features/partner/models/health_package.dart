enum HealthPackageIcon { wellness, cardiac }

class HealthPackage {
  const HealthPackage({
    required this.id,
    required this.name,
    required this.price,
    required this.icon,
    this.testCount,
    this.reportLanguage,
    this.maxMembers,
    this.services = const [],
    this.turnaroundTime,
    this.sampleDescription,
    this.isPrepaid = true,
    this.hasCampSpecialRate = true,
    this.readyForBilling = true,
  });

  static const demoPackage = HealthPackage(
    id: 'demo-package',
    name: 'Demo Package',
    price: 2500,
    icon: HealthPackageIcon.wellness,
    testCount: '2 Tests',
    reportLanguage: 'English',
    maxMembers: '3 Members',
    services: [
      PackageServiceGroup(
        title: 'Comprehensive Health Package',
        services: [
          'Fasting Blood Glucose',
          'Lipid Screen',
          'Complete Hemogram',
        ],
      ),
      PackageServiceGroup(
        title: 'Doctor tele-consultation',
        services: ['Physician review, risk stratification & digital Rx'],
      ),
    ],
    turnaroundTime: '6-12 hrs',
    sampleDescription: 'Venous blood + vitals',
  );

  static const seniorCardiac = HealthPackage(
    id: 'senior-cardiac',
    name: 'Senior Cardiac',
    price: 3200,
    icon: HealthPackageIcon.cardiac,
  );

  static const availablePackages = [demoPackage, seniorCardiac];

  final String id;
  final String name;
  final int price;
  final HealthPackageIcon icon;
  final String? testCount;
  final String? reportLanguage;
  final String? maxMembers;
  final List<PackageServiceGroup> services;
  final String? turnaroundTime;
  final String? sampleDescription;
  final bool isPrepaid;
  final bool hasCampSpecialRate;
  final bool readyForBilling;

  String get formattedPrice =>
      '₹${price.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',')}';
}

class PackageServiceGroup {
  const PackageServiceGroup({required this.title, required this.services});

  final String title;
  final List<String> services;
}
