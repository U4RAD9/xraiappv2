import 'package:xraiappv2/features/booking/models/xray_view.dart';

class DiagnosticTest {
  const DiagnosticTest({
    required this.id,
    required this.name,
    required this.price,
    this.summaryName,
    this.xRayViews,
    this.groupId,
  });

  final String id;
  final String name;
  final num price;
  final String? summaryName;
  final Set<XRayView>? xRayViews;
  final String? groupId;

  DiagnosticTest copyWith({Set<XRayView>? xRayViews, String? groupId}) {
    return DiagnosticTest(
      id: id,
      name: name,
      price: price,
      summaryName: summaryName,
      xRayViews: xRayViews ?? this.xRayViews,
      groupId: groupId ?? this.groupId,
    );
  }
}
