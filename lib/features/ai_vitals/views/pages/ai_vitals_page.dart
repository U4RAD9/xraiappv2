import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/ai_vitals/repositories/ai_vitals_launch_url_repository.dart';
import 'package:xraiappv2/features/ai_vitals/viewmodels/ai_vitals_view_model.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';

class AiVitalsPage extends StatefulWidget {
  const AiVitalsPage({
    required this.patient,
    this.launchUrlRepository,
    super.key,
  });

  final Patient patient;
  final AiVitalsLaunchUrlRepository? launchUrlRepository;

  @override
  State<AiVitalsPage> createState() => _AiVitalsPageState();
}

class _AiVitalsPageState extends State<AiVitalsPage> {
  late final AiVitalsViewModel _viewModel = AiVitalsViewModel(
    launchUrlRepository: widget.launchUrlRepository,
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) => Scaffold(
        backgroundColor: AppColors.dashboardBackground,
        appBar: AppBar(
          backgroundColor: AppColors.dashboardBackground,
          foregroundColor: AppColors.dashboardText,
          elevation: 0,
          title: const Text('AI Vitals'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.patient.name,
                        key: const ValueKey('ai-vitals-patient-name'),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.dashboardText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Age: ${widget.patient.age} years',
                        key: const ValueKey('ai-vitals-patient-age-value'),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gender: ${widget.patient.gender}',
                        key: const ValueKey('ai-vitals-patient-gender-value'),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (_viewModel.message case final message?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    message,
                    key: const ValueKey('ai-vitals-launch-message'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.mutedText),
                  ),
                ),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  key: const ValueKey('ai-vitals-start-scan'),
                  onPressed: _viewModel.isPreparingLaunch ? null : _startScan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.background,
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor: AppColors.background.withValues(
                      alpha: 0.55,
                    ),
                    disabledForegroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _viewModel.isPreparingLaunch
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Text('Start AI Vitals Scan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startScan() async {
    final request = await _viewModel.prepareLaunch(widget.patient);
    if (!mounted || request == null) return;
    await Navigator.of(
      context,
    ).pushNamed<void>(AppRoutes.aiVitalsWebView, arguments: request);
  }
}
