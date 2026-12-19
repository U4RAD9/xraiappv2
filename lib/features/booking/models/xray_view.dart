enum XRayView { singleView, doubleView }

extension XRayViewLabel on XRayView {
  String get label => switch (this) {
    XRayView.singleView => 'Single View X-Ray',
    XRayView.doubleView => 'Double View X-Ray',
  };
}
