import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xraiappv2/api/services/auth_api_service.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/auth/viewmodels/welcome_view_model.dart';
import 'package:xraiappv2/features/auth/widgets/welcome_animation.dart';
import 'package:xraiappv2/features/auth/widgets/welcome_action_button.dart';
import 'package:xraiappv2/features/auth/widgets/welcome_brand_header.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({this.authApiService, this.tokenStorage, super.key});

  final AuthApiService? authApiService;
  final AuthTokenStore? tokenStorage;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  late final WelcomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WelcomeViewModel(
      authApiService: widget.authApiService,
      tokenStorage: widget.tokenStorage,
    );
    unawaited(_restoreSession());
  }

  Future<void> _restoreSession() async {
    final isValid = await _viewModel.restoreSession();
    if (!mounted) return;
    if (isValid) {
      await Navigator.of(
        context,
      ).pushNamedAndRemoveUntil<void>(AppRoutes.dashboard, (route) => false);
      return;
    }
    if (_viewModel.restoreError case final error?) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: welcomeBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final viewportHeight = constraints.maxHeight;
            final scooterHeight =
                constraints.maxWidth * scooterWidthFactor * 340 / 370;
            final sceneHeight = math.max(
              minimumSceneHeight,
              math.max(
                viewportHeight * sceneHeightFactor,
                scooterHeight + viewportHeight * roadOffset + 8,
              ),
            );

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: viewportHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(28, 30, 28, 0),
                      child: WelcomeBrandHeader(),
                    ),
                    SizedBox(
                      width: double.infinity,
                      height: sceneHeight,
                      child: const WelcomeAnimation(),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          WelcomeActionButton(
                            label: 'Sign up',
                            outlined: false,
                            onPressed: () => _viewModel.openSignUp(context),
                          ),
                          const SizedBox(height: 14),
                          WelcomeActionButton(
                            label: 'Log in',
                            outlined: true,
                            onPressed: () => _viewModel.openLogin(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
