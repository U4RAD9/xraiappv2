import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/ai_vitals/models/ai_vitals_launch_request.dart';
import 'package:xraiappv2/features/ai_vitals/viewmodels/ai_vitals_web_view_view_model.dart';

class AiVitalsWebViewPage extends StatefulWidget {
  const AiVitalsWebViewPage({required this.launchRequest, super.key});

  final AiVitalsLaunchRequest launchRequest;

  @override
  State<AiVitalsWebViewPage> createState() => _AiVitalsWebViewPageState();
}

class _AiVitalsWebViewPageState extends State<AiVitalsWebViewPage>
    with WidgetsBindingObserver {
  late final WebViewController _controller;
  final AiVitalsWebViewViewModel _viewModel = AiVitalsWebViewViewModel();
  late final String _bridgeToken = _generateBridgeToken();
  bool _isRequestingCamera = true;
  bool _cameraGranted = false;
  bool _isLoading = false;
  bool _openSettingsOnResume = false;
  bool _cameraSettingsRequired = false;
  double _progress = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = WebViewController(
      onPermissionRequest: _onWebViewPermissionRequest,
    );
    unawaited(_configureAndLoad());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _viewModel.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _openSettingsOnResume) {
      _openSettingsOnResume = false;
      unawaited(_requestCameraAndLoad());
    }
  }

  Future<void> _configureAndLoad() async {
    if (!AiVitalsLaunchRequest.isTrustedUrl(widget.launchRequest.signedUrl)) {
      setState(() {
        _isRequestingCamera = false;
        _errorMessage = 'The scan launch URL is invalid or not trusted.';
      });
      return;
    }

    try {
      await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      if (!mounted) return;
      await _controller.addJavaScriptChannel(
        'XraiNative',
        onMessageReceived: _handleJavaScriptMessage,
      );
      if (!mounted) return;
      await _controller.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _isLoading = true;
              _progress = 0;
              _errorMessage = null;
            });
          },
          onProgress: (progress) {
            if (!mounted) return;
            setState(() => _progress = progress / 100);
          },
          onPageFinished: (url) {
            if (!mounted) return;
            setState(() {
              _isLoading = false;
              _progress = 1;
            });
            unawaited(_installJavaScriptBridge(url));
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == false || !mounted) return;
            _showLoadError();
          },
          onHttpError: (error) {
            if (error.request?.uri != widget.launchRequest.signedUrl ||
                !mounted) {
              return;
            }
            _showLoadError();
          },
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            if (uri != null && AiVitalsLaunchRequest.isTrustedUrl(uri)) {
              return NavigationDecision.navigate;
            }
            if (request.isMainFrame && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'For your security, external links are blocked.',
                  ),
                ),
              );
            }
            return NavigationDecision.prevent;
          },
        ),
      );
      if (!mounted) return;
      await _requestCameraAndLoad();
    } on StateError {
      _showLoadError();
    } on Exception {
      _showLoadError();
    }
  }

  Future<void> _installJavaScriptBridge(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null || !AiVitalsLaunchRequest.isTrustedUrl(uri)) return;
    try {
      await _controller.runJavaScript(_bridgeAdapterScript);
    } on StateError {
      _showBridgeError();
    } on Exception {
      _showBridgeError();
    }
  }

  String get _bridgeAdapterScript =>
      '''
(function() {
  if (window.top !== window ||
      location.origin !== 'https://${AiVitalsLaunchRequest.trustedHost}') return;
  if (window.XraiBridge &&
      window.XraiBridge.__nativeAdapterToken === '$_bridgeToken') return;
  const token = '$_bridgeToken';
  const send = function(event, payload) {
    if (window.top !== window ||
        location.origin !== 'https://${AiVitalsLaunchRequest.trustedHost}' ||
        !window.XraiNative ||
        typeof window.XraiNative.postMessage !== 'function') return;
    window.XraiNative.postMessage(JSON.stringify({
      token: token,
      event: event,
      payload: payload
    }));
  };
  const bridge = {
    onReportReady: function(json) { send('report_ready', json); },
    onError: function(json) { send('error', json); },
    onClose: function() { send('close', null); }
  };
  Object.defineProperty(bridge, '__nativeAdapterToken', { value: token });
  Object.freeze(bridge);
  Object.defineProperty(window, 'XraiBridge', {
    value: bridge,
    writable: false,
    configurable: true
  });
})();
''';

  Future<void> _handleJavaScriptMessage(JavaScriptMessage message) async {
    if (!mounted) return;
    try {
      final currentUrl = await _controller.currentUrl();
      if (!mounted) return;
      final uri = currentUrl == null ? null : Uri.tryParse(currentUrl);
      if (uri == null || !AiVitalsLaunchRequest.isTrustedUrl(uri)) return;

      final result = _viewModel.handleMessage(
        message.message,
        bridgeToken: _bridgeToken,
        expectedPatientId: widget.launchRequest.patient.id,
      );
      switch (result) {
        case AiVitalsBridgeMessageResult.reportReady:
          unawaited(_saveAndOpenReport());
          break;
        case AiVitalsBridgeMessageResult.invalidReport:
          _showBridgeMessage(
            'The report response was invalid. Please try again.',
          );
          break;
        case AiVitalsBridgeMessageResult.scanError:
          _showBridgeMessage(
            'The AI Vitals scan could not be completed. Please try again.',
          );
          break;
        case AiVitalsBridgeMessageResult.close:
          await Navigator.of(context).maybePop();
          break;
        case AiVitalsBridgeMessageResult.malformed:
        case AiVitalsBridgeMessageResult.ignored:
          break;
      }
    } on StateError {
      return;
    } on Exception {
      return;
    }
  }

  Future<void> _saveAndOpenReport() async {
    await _viewModel.saveAndOpenReport();
    if (!mounted) return;
    final message = _viewModel.reportProcessingMessage;
    if (message != null) _showBridgeMessage(message);
  }

  void _showBridgeMessage(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showBridgeError() {
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _errorMessage =
          'Unable to connect securely to AI Vitals. Reload and try again.';
    });
  }

  String _generateBridgeToken() {
    final random = Random.secure();
    return List<String>.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Future<void> _requestCameraAndLoad() async {
    if (!mounted) return;
    if (!AiVitalsLaunchRequest.isTrustedUrl(widget.launchRequest.signedUrl)) {
      setState(() {
        _isRequestingCamera = false;
        _errorMessage = 'The scan launch URL is invalid or not trusted.';
      });
      return;
    }
    setState(() {
      _isRequestingCamera = true;
      _errorMessage = null;
      _cameraSettingsRequired = false;
    });

    try {
      final status = await Permission.camera.request();
      if (!mounted) return;
      if (!status.isGranted) {
        setState(() {
          _isRequestingCamera = false;
          _cameraGranted = false;
          _cameraSettingsRequired =
              status.isPermanentlyDenied || status.isRestricted;
          _errorMessage = _cameraSettingsRequired
              ? 'Camera access is blocked. Enable it in your device settings to use AI Vitals.'
              : 'Camera access is needed for the AI Vitals scan. You can retry the request.';
        });
        return;
      }

      setState(() {
        _isRequestingCamera = false;
        _cameraGranted = true;
        _isLoading = true;
      });
      await _controller.loadRequest(widget.launchRequest.signedUrl);
    } on StateError {
      _showLoadError();
    } on Exception {
      _showLoadError();
    }
  }

  void _onWebViewPermissionRequest(WebViewPermissionRequest request) {
    unawaited(_handleWebViewPermissionRequest(request));
  }

  Future<void> _handleWebViewPermissionRequest(
    WebViewPermissionRequest request,
  ) async {
    final requestsOnlyCamera =
        request.types.length == 1 &&
        request.types.contains(WebViewPermissionResourceType.camera);
    if (!requestsOnlyCamera) {
      await request.deny();
      if (mounted) {
        setState(() {
          _errorMessage =
              'The page requested access beyond the camera. That request was blocked.';
        });
      }
      return;
    }

    try {
      var status = await Permission.camera.status;
      if (!status.isGranted) {
        status = await Permission.camera.request();
      }
      if (status.isGranted) {
        await request.grant();
        return;
      }

      await request.deny();
      if (!mounted) return;
      setState(() {
        _cameraGranted = false;
        _cameraSettingsRequired =
            status.isPermanentlyDenied || status.isRestricted;
        _errorMessage = _cameraSettingsRequired
            ? 'Camera access is blocked. Enable it in your device settings to use AI Vitals.'
            : 'Camera access is needed for the AI Vitals scan. You can retry the request.';
      });
    } on StateError {
      await request.deny();
      _showLoadError();
    } on Exception {
      await request.deny();
      _showLoadError();
    }
  }

  Future<void> _retry() async {
    if (!_cameraGranted) {
      await _requestCameraAndLoad();
      return;
    }
    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });
    try {
      await _controller.reload();
    } on StateError {
      _showLoadError();
    } on Exception {
      _showLoadError();
    }
  }

  Future<void> _openSettings() async {
    _openSettingsOnResume = true;
    try {
      final opened = await openAppSettings();
      if (!opened) _showSettingsError();
    } on StateError {
      _showSettingsError();
    } on Exception {
      _showSettingsError();
    }
  }

  void _showSettingsError() {
    if (!mounted) return;
    _openSettingsOnResume = false;
    setState(() {
      _errorMessage =
          'Unable to open device settings. Please enable camera access in the app settings.';
    });
  }

  void _showLoadError() {
    if (!mounted) return;
    setState(() {
      _isRequestingCamera = false;
      _isLoading = false;
      _errorMessage =
          'We couldn’t load AI Vitals. Check your connection and try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final patient = widget.launchRequest.patient;
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      appBar: AppBar(
        backgroundColor: AppColors.dashboardBackground,
        foregroundColor: AppColors.dashboardText,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AI Vitals'),
            Text(
              '${patient.name} · ${patient.age} yrs · ${patient.gender}',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppColors.mutedText),
            ),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, _) {
          final content = _isRequestingCamera
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.teal),
                )
              : _errorMessage != null
              ? _buildError()
              : Stack(
                  children: [
                    WebViewWidget(controller: _controller),
                    if (_isLoading)
                      Align(
                        alignment: Alignment.topCenter,
                        child: LinearProgressIndicator(
                          value: _progress == 0 ? null : _progress,
                          color: AppColors.teal,
                          backgroundColor: AppColors.softTeal,
                        ),
                      ),
                  ],
                );

          return Stack(
            fit: StackFit.expand,
            children: [
              content,
              if (_viewModel.reportProcessingState ==
                  AiVitalsReportProcessingState.loading)
                ColoredBox(
                  color: Colors.black.withValues(alpha: 0.25),
                  child: Center(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 20,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              color: AppColors.teal,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Saving and opening report...',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildError() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.videocam_off_outlined,
            color: AppColors.teal,
            size: 42,
          ),
          const SizedBox(height: 14),
          Text(
            _errorMessage!,
            key: const ValueKey('ai-vitals-webview-error'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.mutedText),
          ),
          const SizedBox(height: 16),
          if (_cameraSettingsRequired)
            OutlinedButton(
              onPressed: _openSettings,
              child: const Text('Open device settings'),
            ),
          if (!_cameraSettingsRequired)
            ElevatedButton(
              onPressed: _retry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.background,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Retry'),
            ),
        ],
      ),
    ),
  );
}
