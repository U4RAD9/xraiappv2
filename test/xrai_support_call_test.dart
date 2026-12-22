import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:xraiappv2/core/constants/app_contacts.dart';
import 'package:xraiappv2/core/services/xrai_support_call.dart';

void main() {
  testWidgets('launches the support number in the external dialer', (
    tester,
  ) async {
    Uri? launchedUri;
    LaunchMode? launchedMode;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => callXraiSupport(
                context,
                launcher: (uri, {required mode}) async {
                  launchedUri = uri;
                  launchedMode = mode;
                  return true;
                },
              ),
              child: const Text('Call'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Call'));
    await tester.pump();

    expect(launchedUri, Uri(scheme: 'tel', path: xraiSupportPhone));
    expect(launchedMode, LaunchMode.externalApplication);
  });
}
