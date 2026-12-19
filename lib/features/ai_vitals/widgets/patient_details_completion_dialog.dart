import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/models/patient.dart';
import 'package:xraiappv2/features/booking/widgets/gender_selector.dart';

class PatientDetailsCompletion {
  const PatientDetailsCompletion({required this.age, required this.gender});

  final int age;
  final String gender;
}

class PatientDetailsCompletionDialog extends StatefulWidget {
  const PatientDetailsCompletionDialog({required this.patient, super.key});

  final Patient patient;

  @override
  State<PatientDetailsCompletionDialog> createState() =>
      _PatientDetailsCompletionDialogState();
}

class _PatientDetailsCompletionDialogState
    extends State<PatientDetailsCompletionDialog> {
  late final TextEditingController _ageController;
  late final bool _needsAge;
  late final bool _needsGender;
  String? _gender;
  String? _ageError;
  String? _genderError;

  @override
  void initState() {
    super.initState();
    final age = widget.patient.age;
    _needsAge = age == null || age < 0 || age > 120;
    final gender = widget.patient.gender?.trim();
    _needsGender = gender == null || !_genderOptions.contains(gender);
    _ageController = TextEditingController(
      text: _needsAge ? '' : age.toString(),
    );
    _gender = _needsGender ? null : gender;
  }

  static const _genderOptions = ['Male', 'Female', 'Others'];

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      title: const Text('Complete patient details'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Please provide the missing details for ${widget.patient.name}.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
            ),
            if (_needsAge) ...[
              const SizedBox(height: 18),
              TextField(
                key: const ValueKey('ai-vitals-patient-age'),
                controller: _ageController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                decoration: InputDecoration(
                  labelText: 'Age (years)',
                  errorText: _ageError,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
            if (_needsGender) ...[
              const SizedBox(height: 18),
              GenderSelector(
                selectedGender: _gender,
                errorText: _genderError,
                onSelected: (value) => setState(() {
                  _gender = value;
                  _genderError = null;
                }),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('ai-vitals-patient-details-save'),
          onPressed: _save,
          child: const Text('Save and continue'),
        ),
      ],
    );
  }

  void _save() {
    final age = int.tryParse(_ageController.text.trim()) ?? widget.patient.age;
    final gender = _gender ?? widget.patient.gender;
    setState(() {
      _ageError = _needsAge && (age == null || age < 0 || age > 120)
          ? 'Enter an age from 0 to 120.'
          : null;
      _genderError = _needsGender && (gender == null || gender.isEmpty)
          ? 'Select a gender.'
          : null;
    });
    if (_ageError != null ||
        _genderError != null ||
        age == null ||
        gender == null) {
      return;
    }
    Navigator.of(
      context,
    ).pop(PatientDetailsCompletion(age: age, gender: gender));
  }
}
