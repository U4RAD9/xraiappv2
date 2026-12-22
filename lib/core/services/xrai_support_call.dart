import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:xraiappv2/core/constants/app_contacts.dart';

typedef SupportDialerLauncher = Future<bool> Function(
  Uri uri, {
  required LaunchMode mode,
});

Future<void> callXraiSupport(
  BuildContext context, {
  SupportDialerLauncher? launcher,
}) async {
  final uri = Uri(scheme: 'tel', path: xraiSupportPhone);
  var opened = false;
  try {
    opened = await (launcher ?? launchUrl)(
      uri,
      mode: LaunchMode.externalApplication,
    );
  } on Exception {
    opened = false;
  }

  if (opened || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: const Text(
        'Could not open the dialer. Please call $xraiSupportPhoneDisplay.',
      ),
      action: SnackBarAction(
        label: 'Copy',
        onPressed: () {
          Clipboard.setData(const ClipboardData(text: xraiSupportPhone));
        },
      ),
    ),
  );
}
