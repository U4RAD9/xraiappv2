class PartnerProfile {
  const PartnerProfile({
    required this.userId,
    required this.clientId,
    required this.email,
    required this.contactNumber,
    required this.group,
  });

  static const demo = PartnerProfile(
    userId: '235',
    clientId: 'CL-4B754F',
    email: 'demo@u4rad.com',
    contactNumber: '7688909125',
    group: 'ChannelPartner',
  );

  final String userId;
  final String clientId;
  final String email;
  final String contactNumber;
  final String group;

  List<PartnerProfileEntry> get entries => [
    PartnerProfileEntry(label: 'USER ID', value: userId),
    PartnerProfileEntry(label: 'CLIENT ID', value: clientId),
    PartnerProfileEntry(label: 'EMAIL', value: email),
    PartnerProfileEntry(label: 'CONTACT NUMBER', value: contactNumber),
    PartnerProfileEntry(label: 'GROUP', value: group),
  ];
}

class PartnerProfileEntry {
  const PartnerProfileEntry({required this.label, required this.value});

  final String label;
  final String value;
}
