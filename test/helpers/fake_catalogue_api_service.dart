import 'package:xraiappv2/api/models/location_item.dart';
import 'package:xraiappv2/api/models/offer.dart';
import 'package:xraiappv2/api/models/service_group.dart';
import 'package:xraiappv2/api/models/service_item.dart';
import 'package:xraiappv2/api/models/time_slot.dart';
import 'package:xraiappv2/api/services/catalogue_api_service.dart';

class FakeCatalogueApiService extends CatalogueApiService {
  FakeCatalogueApiService({
    List<ServiceGroup>? serviceGroups,
    Map<String, List<ServiceItem>>? servicesByGroup,
    this.failingPriceIds = const {},
  }) : groups = serviceGroups ?? _defaultGroups,
       _servicesByGroup = servicesByGroup ?? _defaultServicesByGroup;

  static const _defaultGroups = [
    ServiceGroup(
      serviceGroupId: 'group-1',
      serviceGroupName: 'Diagnostics',
      isActive: true,
    ),
  ];

  static const _defaultServices = [
    ServiceItem(serviceId: 'chest-x-ray', serviceName: 'Chest X-Ray'),
    ServiceItem(serviceId: 'ecg-12-lead', serviceName: 'ECG (12 Lead)'),
    ServiceItem(serviceId: 'blood-test', serviceName: 'Blood Test'),
  ];

  static const _defaultServicesByGroup = {'group-1': _defaultServices};

  final List<ServiceGroup> groups;
  final Map<String, List<ServiceItem>> _servicesByGroup;
  final locations = const [
    LocationItem(
      locationId: 'location-1',
      locationName: 'Gurugram 560001',
      isActive: true,
    ),
    LocationItem(
      locationId: 'location-2',
      locationName: 'Gurgaon 122002',
      isActive: true,
    ),
  ];

  List<ServiceItem> get services => [
    for (final serviceList in _servicesByGroup.values) ...serviceList,
  ];

  final prices = const {
    'chest-x-ray': 800,
    'ecg-12-lead': 500,
    'blood-test': 400,
    'xray-single': 400,
    'xray-double': 800,
  };
  final Set<String> failingPriceIds;
  final requestedPrices = <String>[];

  @override
  Future<List<ServiceGroup>> getServiceGroups() async => groups;

  @override
  Future<List<LocationItem>> getLocations() async => locations;

  @override
  Future<List<ServiceItem>> getServicesByGroup(String groupId) async =>
      _servicesByGroup[groupId] ?? const [];

  @override
  Future<List<ServiceItem>> getAllServices() async => services;

  @override
  Future<num> getPrice({
    required String locationId,
    required String serviceId,
    required String groupId,
  }) async {
    requestedPrices.add('$locationId:$groupId:$serviceId');
    if (failingPriceIds.contains(serviceId)) {
      throw Exception('Test price failure for $serviceId');
    }
    return prices[serviceId]!;
  }

  @override
  Future<List<Offer>> getOffers() async => const [];

  @override
  Future<List<TimeSlot>> getSlots(DateTime date) async => const [
    TimeSlot(slotId: 'slot-1', slotName: '9 - 10 AM'),
    TimeSlot(slotId: 'slot-2', slotName: '2 - 3 PM'),
  ];
}
