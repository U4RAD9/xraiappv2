import 'package:xraiappv2/api/api_client.dart';
import 'package:xraiappv2/api/api_endpoints.dart';
import 'package:xraiappv2/api/models/location_item.dart';
import 'package:xraiappv2/api/models/offer.dart';
import 'package:xraiappv2/api/models/service_group.dart';
import 'package:xraiappv2/api/models/service_item.dart';
import 'package:xraiappv2/api/models/time_slot.dart';

class CatalogueApiService {
  CatalogueApiService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.shared;

  final ApiClient _apiClient;

  static Future<List<ServiceGroup>>? _serviceGroupsCache;
  static Future<List<LocationItem>>? _locationsCache;
  final Map<String, Future<List<ServiceItem>>> _servicesByGroupCache = {};

  Future<List<ServiceGroup>> getServiceGroups() =>
      _loadCachedGroups(_apiClient);

  Future<List<LocationItem>> getLocations() => _loadCachedLocations(_apiClient);

  Future<List<ServiceItem>> getServicesByGroup(String groupId) {
    final cached = _servicesByGroupCache[groupId];
    if (cached != null) return cached;
    final request = _parseList(
      _apiClient.get(
        BookingEndpoints.services,
        queryParameters: {'group_id': groupId},
      ),
      ServiceItem.fromJson,
      'services',
    );
    _servicesByGroupCache[groupId] = request;
    return request.catchError((Object error, StackTrace stackTrace) {
      _servicesByGroupCache.remove(groupId);
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  Future<List<ServiceItem>> getAllServices() async => _parseList(
    _apiClient.get(CatalogueEndpoints.services),
    ServiceItem.fromJson,
    'services',
  );

  Future<num> getPrice({
    required String locationId,
    String? serviceId,
    required String groupId,
  }) async {
    final queryParameters = <String, String>{
      'location_id': locationId,
      'group_id': groupId,
    };
    if (serviceId != null) queryParameters['service_id'] = serviceId;
    final response = await _apiClient.get(
      BookingEndpoints.price,
      queryParameters: queryParameters,
    );
    if (response is! Map<String, dynamic> || response['Price'] is! num) {
      throw const FormatException('Unexpected service price response.');
    }
    return response['Price'] as num;
  }

  Future<List<Offer>> getOffers() async => (await _parseList(
    _apiClient.get(CatalogueEndpoints.offerMaster),
    Offer.fromJson,
    'offers',
  )).where((offer) => offer.isActive == true).toList();

  Future<List<TimeSlot>> getSlots(DateTime date) async => _parseListValue(
    await _apiClient.get(
      BookingEndpoints.slots,
      queryParameters: {'date': _dateOnly(date)},
    ),
    TimeSlot.fromJson,
    'time slots',
  );

  static Future<List<ServiceGroup>> _loadCachedGroups(ApiClient client) {
    final cached = _serviceGroupsCache;
    if (cached != null) return cached;
    final request = _loadList(
      client,
      CatalogueEndpoints.serviceGroups,
      ServiceGroup.fromJson,
      'service groups',
    ).then((items) => items.where((item) => item.isActive != false).toList());
    _serviceGroupsCache = request;
    return request.catchError((Object error, StackTrace stackTrace) {
      _serviceGroupsCache = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  static Future<List<LocationItem>> _loadCachedLocations(ApiClient client) {
    final cached = _locationsCache;
    if (cached != null) return cached;
    final request = _loadList(
      client,
      CatalogueEndpoints.locations,
      LocationItem.fromJson,
      'locations',
    ).then((items) => items.where((item) => item.isActive != false).toList());
    _locationsCache = request;
    return request.catchError((Object error, StackTrace stackTrace) {
      _locationsCache = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  static Future<List<T>> _parseList<T>(
    Future<Object?> response,
    T Function(Object? value) parseItem,
    String name,
  ) async => _parseListValue(await response, parseItem, name);

  static Future<List<T>> _loadList<T>(
    ApiClient client,
    String path,
    T Function(Object? value) parseItem,
    String name,
  ) => _parseList(client.get(path), parseItem, name);

  static List<T> _parseListValue<T>(
    Object? response,
    T Function(Object? value) parseItem,
    String name,
  ) {
    if (response is! List) {
      throw FormatException('Unexpected $name response.');
    }
    return response.map(parseItem).toList(growable: false);
  }

  static String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
