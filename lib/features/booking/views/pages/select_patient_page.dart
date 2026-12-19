import 'package:flutter/material.dart';
import 'dart:async';
import 'package:xraiappv2/api/services/patients_api_service.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/core/constants/app_routes.dart';
import 'package:xraiappv2/features/booking/models/booking_flow_arguments.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/viewmodels/select_patient_view_model.dart';
import 'package:xraiappv2/features/booking/widgets/booking_progress_indicator.dart';
import 'package:xraiappv2/features/booking/widgets/patient_selection_card.dart';

class SelectPatientPage extends StatefulWidget {
  const SelectPatientPage({
    this.patientsApiService,
    this.bookingFlowArguments = const BookingFlowArguments(),
    super.key,
  });

  final PatientsApiService? patientsApiService;
  final BookingFlowArguments bookingFlowArguments;

  @override
  State<SelectPatientPage> createState() => _SelectPatientPageState();
}

class _SelectPatientPageState extends State<SelectPatientPage> {
  late final SelectPatientViewModel _viewModel;
  late final ScrollController _scrollController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = SelectPatientViewModel(
      patientsApiService: widget.patientsApiService,
    );
    _scrollController = ScrollController()
      ..addListener(_loadNextPageWhenNeeded);
    unawaited(_viewModel.loadPatients());
  }

  void _loadNextPageWhenNeeded() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 240) {
      unawaited(_viewModel.loadNextPage());
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadNextPageWhenNeeded)
      ..dispose();
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.light().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.background,
          brightness: Brightness.light,
        ),
      ),
      child: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, _) {
          return Scaffold(
            backgroundColor: AppColors.dashboardBackground,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 22, 8),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          tooltip: 'Back',
                          icon: const Icon(Icons.arrow_back_rounded),
                          color: AppColors.dashboardText,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: BookingProgressIndicator(activeStep: 0),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _viewModel.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.teal,
                            ),
                          )
                        : _viewModel.loadError != null &&
                              _viewModel.patients.isEmpty
                        ? _buildLoadError()
                        : RefreshIndicator(
                            onRefresh: _viewModel.loadPatients,
                            child: SingleChildScrollView(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                20,
                                20,
                                24,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Who is this test for?',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color: AppColors.dashboardText,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.5,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Select the family member who needs diagnostic testing, or add a new person below.',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppColors.mutedText,
                                          height: 1.45,
                                        ),
                                  ),
                                  const SizedBox(height: 18),
                                  TextField(
                                    key: const ValueKey('patient-search'),
                                    controller: _searchController,
                                    onChanged: _viewModel.updateSearch,
                                    textInputAction: TextInputAction.search,
                                    decoration: InputDecoration(
                                      hintText: 'Search patients by name',
                                      prefixIcon: const Icon(
                                        Icons.search_rounded,
                                      ),
                                      filled: true,
                                      fillColor: AppColors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  if (_viewModel.patients.isEmpty)
                                    Container(
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        color: AppColors.white,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Text(
                                        'No patients yet. Add one to continue.',
                                        key: ValueKey('no-saved-patients'),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: AppColors.mutedText,
                                        ),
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
                                        onEdit: () => _editPatient(
                                          _viewModel.patients[index],
                                        ),
                                      ),
                                      if (index <
                                          _viewModel.patients.length - 1)
                                        const SizedBox(height: 10),
                                    ],
                                  if (_viewModel.isLoadingMore)
                                    const Padding(
                                      padding: EdgeInsets.all(14),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: AppColors.teal,
                                        ),
                                      ),
                                    ),
                                  if (_viewModel.loadError != null &&
                                      _viewModel.patients.isNotEmpty)
                                    TextButton(
                                      onPressed: _viewModel.loadNextPage,
                                      child: const Text(
                                        'Retry loading patients',
                                      ),
                                    ),
                                  const SizedBox(height: 14),
                                  AddPatientCard(
                                    key: const ValueKey('add-new-patient'),
                                    onTap: _addNewPatient,
                                  ),
                                ],
                              ),
                            ),
                          ),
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
                    key: const ValueKey('patient-selection-continue'),
                    onPressed: _viewModel.canContinue && !_viewModel.isLoading
                        ? _continueToTestSelection
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.background,
                      foregroundColor: AppColors.white,
                      disabledBackgroundColor: const Color(0xFFD4DEDA),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Continue'),
                  ),
                ),
              ),
            ),
          );
        },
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
            _viewModel.loadError!,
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

  Future<void> _addNewPatient() async {
    final patient = await Navigator.of(
      context,
    ).pushNamed<Patient>(AppRoutes.addPatient);
    if (patient == null || !mounted) return;
    await _viewModel.loadPatients(selectPatientId: patient.id);
  }

  Future<void> _editPatient(Patient currentPatient) async {
    final patient = await Navigator.of(
      context,
    ).pushNamed<Patient>(AppRoutes.addPatient, arguments: currentPatient);
    if (patient == null || !mounted) return;
    await _viewModel.loadPatients(selectPatientId: patient.id);
  }

  void _continueToTestSelection() {
    final selectedPatient = _viewModel.selectedPatient;
    if (selectedPatient == null) return;
    Navigator.of(context).pushNamed<void>(
      AppRoutes.selectTests,
      arguments: widget.bookingFlowArguments.withPatient(selectedPatient),
    );
  }
}
