import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:open_filex/open_filex.dart';
import 'package:xraiappv2/features/ai_vitals/models/ai_vitals_report.dart';
import 'package:xraiappv2/features/ai_vitals/repositories/ai_vitals_report_repository.dart';
import 'package:xraiappv2/features/ai_vitals/viewmodels/ai_vitals_web_view_view_model.dart';

const _patientId = 'patient-ai-vitals';
const _bridgeToken = 'test-bridge-token';

final _pdfBase64 = base64.encode(
  utf8.encode('%PDF-1.7\n1 0 obj\n<<>>\nendobj\n%%EOF'),
);

Map<String, Object?> _reportPayload({String filename = 'vitals.pdf'}) => {
  'patient_id': _patientId,
  'scan_id': 'scan-123',
  'report_id': 'report-123',
  'report_filename': filename,
  'report_mime_type': 'application/pdf',
  'report_pdf_base64': _pdfBase64,
};

AiVitalsReport _report({String filename = 'vitals.pdf'}) =>
    AiVitalsReport.fromJson(
      _reportPayload(filename: filename),
      expectedPatientId: _patientId,
    );

String _reportReadyMessage() => jsonEncode({
  'token': _bridgeToken,
  'event': 'report_ready',
  'payload': jsonEncode(_reportPayload()),
});

void main() {
  test('saves PDF with a safe filename and opens the saved file', () async {
    final documentsDirectory = await Directory.systemTemp.createTemp(
      'ai-vitals-report-',
    );
    addTearDown(() => documentsDirectory.delete(recursive: true));

    String? openedPath;
    final repository = LocalAiVitalsReportRepository(
      documentsDirectoryProvider: () async => documentsDirectory,
      openFile: (path) async {
        openedPath = path;
        return OpenResult();
      },
    );

    final file = await repository.saveAndOpen(
      _report(filename: r'..\..\vitals.pdf'),
    );

    expect(file.parent.path, documentsDirectory.path);
    expect(file.path, openedPath);
    final filename = file.path.substring(documentsDirectory.path.length + 1);
    expect(filename.contains('/'), isFalse);
    expect(filename.contains(r'\'), isFalse);
    expect(filename.startsWith('..'), isFalse);
    expect(await file.readAsBytes(), base64.decode(_pdfBase64));
  });

  test(
    'reports an error when the PDF viewer cannot open the saved file',
    () async {
      final documentsDirectory = await Directory.systemTemp.createTemp(
        'ai-vitals-report-error-',
      );
      addTearDown(() => documentsDirectory.delete(recursive: true));

      final repository = LocalAiVitalsReportRepository(
        documentsDirectoryProvider: () async => documentsDirectory,
        openFile: (_) async => OpenResult(type: ResultType.noAppToOpen),
      );

      await expectLater(
        repository.saveAndOpen(_report()),
        throwsA(isA<AiVitalsReportOpenException>()),
      );
      expect(
        await File(
          '${documentsDirectory.path}${Platform.pathSeparator}vitals.pdf',
        ).exists(),
        isTrue,
      );
    },
  );

  test(
    'shows loading and success and processes duplicate callbacks once',
    () async {
      final documentsDirectory = await Directory.systemTemp.createTemp(
        'ai-vitals-report-processing-',
      );
      addTearDown(() => documentsDirectory.delete(recursive: true));

      var openCalls = 0;
      final repository = LocalAiVitalsReportRepository(
        documentsDirectoryProvider: () async => documentsDirectory,
        openFile: (_) async {
          openCalls++;
          return OpenResult();
        },
      );
      final viewModel = AiVitalsWebViewViewModel(reportRepository: repository);
      expect(
        viewModel.handleMessage(
          _reportReadyMessage(),
          bridgeToken: _bridgeToken,
          expectedPatientId: _patientId,
        ),
        AiVitalsBridgeMessageResult.reportReady,
      );

      final firstProcessing = viewModel.saveAndOpenReport();
      expect(
        viewModel.reportProcessingState,
        AiVitalsReportProcessingState.loading,
      );
      final duplicateProcessing = viewModel.saveAndOpenReport();
      await Future.wait([firstProcessing, duplicateProcessing]);

      expect(openCalls, 1);
      expect(
        viewModel.reportProcessingState,
        AiVitalsReportProcessingState.success,
      );
      expect(
        viewModel.reportProcessingMessage,
        'The AI Vitals report was saved and opened.',
      );
      viewModel.dispose();
    },
  );

  test(
    'surfaces a generic processing error without exposing file details',
    () async {
      final documentsDirectory = await Directory.systemTemp.createTemp(
        'ai-vitals-report-processing-error-',
      );
      addTearDown(() => documentsDirectory.delete(recursive: true));

      final viewModel = AiVitalsWebViewViewModel(
        reportRepository: LocalAiVitalsReportRepository(
          documentsDirectoryProvider: () async => documentsDirectory,
          openFile: (_) async => OpenResult(type: ResultType.error),
        ),
      );
      viewModel.handleMessage(
        _reportReadyMessage(),
        bridgeToken: _bridgeToken,
        expectedPatientId: _patientId,
      );

      await viewModel.saveAndOpenReport();

      expect(
        viewModel.reportProcessingState,
        AiVitalsReportProcessingState.error,
      );
      expect(
        viewModel.reportProcessingMessage,
        'Unable to save or open the AI Vitals report. Please try again.',
      );
      viewModel.dispose();
    },
  );
}
