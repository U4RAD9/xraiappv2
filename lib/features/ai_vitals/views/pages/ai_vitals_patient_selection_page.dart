import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/ai_vitals/viewmodels/ai_vitals_patient_selection_view_model.dart';
import 'package:xraiappv2/features/ai_vitals/widgets/patient_details_completion_dialog.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/widgets/patient_selection_card.dart';

class AiVitalsPatientSelectionPage extends StatefulWidget {
  const AiVitalsPatientSelectionPage({super.key});

  @override
  State<AiVitalsPatientSelectionPage> createState() =>
      _AiVitalsPatientSelectionPageState();
}

class _AiVitalsPatientSelectionPageState
    extends State<AiVitalsPatientSelectionPage> {
  final AiVitalsPatientSelectionViewModel _viewModel =
      AiVitalsPatientSelectionViewModel();

  @override
  void initState() {
    super.initState();
    unawaited(_viewModel.loadPatients());
  }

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
        body: _viewModel.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.teal),
              )
            : _viewModel.errorMessage != null && _viewModel.patients.isEmpty
            ? _buildLoadError()
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Who needs an AI Vitals scan?',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppColors.dashboardText,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Choose a saved patient to continue.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_viewModel.errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _viewModel.errorMessage!,
                          style: const TextStyle(color: Color(0xFFC65353)),
                        ),
                      ),
                    if (_viewModel.patients.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'No saved patients yet. Add a patient to get started.',
                          key: ValueKey('ai-vitals-no-patients'),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.mutedText),
                        ),
                      )
                    else
                      for (
                        var index = 0;
                        index < _viewModel.patients.length;
                        index++
                      ) ...[
                        PatientSelectionCard(
                          patient: _viewModel.patients[index],
                          isSelected:
                              _viewModel.selectedPatientId ==
                              _viewModel.patients[index].id,
                          onTap: () => _viewModel.selectPatient(
                            _viewModel.patients[index],
                          ),
                        ),
                        if (index < _viewModel.patients.length - 1)
                          const SizedBox(height: 10),
                      ],
                    const SizedBox(height: 14),
                    AddPatientCard(
                      key: const ValueKey('ai-vitals-add-patient'),
                      onTap: _addPatient,
                    ),
                  ],
                ),
              ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                key: const ValueKey('ai-vitals-patient-continue'),
                onPressed:
                    _viewModel.selectedPatient == null || _viewModel.isSaving
                    ? null
                    : _continue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.background,
                  foregroundColor: AppColors.white,
                  disabledBackgroundColor: const Color(0xFFD4DEDA),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _viewModel.isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Text('Continue'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadError() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _viewModel.errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.mutedText),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: _viewModel.loadPatients,
            child: const Text('Retry'),
          ),
        ],
      ),
    ),
  );

  Future<void> _addPatient() async {
    final patient = await Navigator.of(
      context,
    ).pushNamed<Patient>(AppRoutes.addPatient);
    if (patient == null || !mounted) return;
    await _viewModel.loadPatients(selectPatientId: patient.id);
  }

  Future<void> _continue() async {
    final patient = _viewModel.selectedPatient;
    if (patient == null) return;
    final hasAge =
        patient.age != null && patient.age! >= 0 && patient.age! <= 120;
    final hasGender = const [
      'Male',
      'Female',
      'Others',
    ].contains(patient.gender?.trim());
    var selectedPatient = patient;

    if (!hasAge || !hasGender) {
      final completion = await showDialog<PatientDetailsCompletion>(
        context: context,
        builder: (_) => PatientDetailsCompletionDialog(patient: patient),
      );
      if (completion == null || !mounted) return;
      final saved = await _viewModel.savePatientDetails(
        patient: patient,
        age: completion.age,
        gender: completion.gender,
      );
      if (!mounted) return;
      if (!saved) return;
      selectedPatient = _viewModel.selectedPatient ?? patient;
    }

    await Navigator.of(
      context,
    ).pushNamed<void>(AppRoutes.aiVitals, arguments: selectedPatient);
  }
}
