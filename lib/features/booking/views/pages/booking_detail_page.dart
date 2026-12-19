import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xraiappv2/api/models/booking_details.dart' as api;
import 'package:xraiappv2/api/services/booking_api_service.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/viewmodels/booking_detail_view_model.dart';
import 'package:xraiappv2/features/dashboard/widgets/dashboard_visit_tracker.dart';

class BookingDetailPage extends StatefulWidget {
  const BookingDetailPage({
    required this.bookingId,
    this.status = '',
    this.bookingApiService,
    super.key,
  });

  final String bookingId;
  final String status;
  final BookingApiService? bookingApiService;

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  late final BookingDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = BookingDetailViewModel(
      bookingId: widget.bookingId,
      status: widget.status,
      bookingApiService: widget.bookingApiService,
    );
    unawaited(_viewModel.load());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _viewModel,
    builder: (context, _) => Scaffold(
      backgroundColor: AppColors.dashboardCanvas,
      appBar: AppBar(
        title: const Text('Booking Details'),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.dashboardPrimaryText,
      ),
      body: RefreshIndicator(
        onRefresh: _viewModel.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          children: [
            if (_viewModel.isLoading && _viewModel.details == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_viewModel.error case final error?)
              _DetailMessage(
                message: error,
                action: TextButton(
                  onPressed: _viewModel.load,
                  child: const Text('Retry'),
                ),
              )
            else if (_viewModel.details case final details?)
              ..._buildDetails(details),
          ],
        ),
      ),
    ),
  );

  List<Widget> _buildDetails(api.BookingDetails details) {
    final patient = details.patient;
    final address = [
      patient.address.trim(),
      if (patient.pin.trim().isNotEmpty) patient.pin.trim(),
    ].where((part) => part.isNotEmpty).join(', ');
    final reports = [
      for (final service in details.services)
        for (final file in service.reportFiles)
          if (file.trim().isNotEmpty) (service.service, file),
    ];

    return [
      _DetailsCard(
        title: 'Booking',
        children: [
          _DataRow(label: 'Booking ID', value: widget.bookingId),
          _DataRow(
            label: 'Status',
            value: widget.status.isEmpty ? 'Not available' : widget.status,
          ),
        ],
      ),
      const SizedBox(height: 10),
      _DetailsCard(
        title: 'Patient',
        children: [
          _DataRow(label: 'Name', value: patient.patientName),
          _DataRow(
            label: 'Age',
            value: patient.age == null ? '' : '${patient.age}',
          ),
          _DataRow(label: 'Gender', value: patient.gender),
          _DataRow(label: 'Address', value: address),
        ],
      ),
      const SizedBox(height: 10),
      _DetailsCard(
        title: 'Visit',
        children: [
          _DataRow(label: 'Visit type', value: details.visitType),
          _DataRow(label: 'Date', value: _formatDate(details.visitDate)),
          _DataRow(label: 'Slot', value: details.slotName),
          _DataRow(label: 'Location', value: details.locationName),
          _DataRow(label: 'Payment mode', value: details.paymentMode),
        ],
      ),
      const SizedBox(height: 10),
      _DetailsCard(
        title: 'Services',
        children: [
          if (details.services.isEmpty)
            const Text(
              'No services available',
              style: TextStyle(color: AppColors.dashboardSecondaryText),
            )
          else
            for (final service in details.services)
              _DataRow(
                label: [
                  service.service,
                  if (service.bodyPart.isNotEmpty) service.bodyPart,
                ].join(' · '),
                value: _formatAmount(service.price),
              ),
        ],
      ),
      const SizedBox(height: 10),
      _DetailsCard(
        title: 'Totals',
        children: [
          _DataRow(
            label: 'Gross amount',
            value: _formatAmount(
              details.grossAmount == 0 ? details.amount : details.grossAmount,
            ),
          ),
          _DataRow(
            label: 'Discount',
            value: _formatAmount(details.totalDiscount),
          ),
          _DataRow(
            label: 'Net payable',
            value: _formatAmount(details.netAmount),
            emphasized: true,
          ),
        ],
      ),
      const SizedBox(height: 10),
      _DetailsCard(
        title: 'Visit Tracker',
        children: [
          DashboardVisitTracker(
            isAssigned: _viewModel.isAssigned,
            isOnTheWay: _viewModel.isOnTheWay,
            isDone: _viewModel.trackerStage == 3,
          ),
          if (_viewModel.trackingError case final error?) ...[
            const SizedBox(height: 8),
            Text(
              error,
              style: const TextStyle(color: AppColors.dashboardSecondaryText),
            ),
          ],
          if (_viewModel.tracking?.markers.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            const Text(
              'Technician is on the way',
              style: TextStyle(
                color: AppColors.dashboardPrimaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Last update: ${_formatTimestamp(_viewModel.tracking!.markers.last.timestamp)}',
              style: const TextStyle(color: AppColors.dashboardSecondaryText),
            ),
          ],
        ],
      ),
      const SizedBox(height: 10),
      _DetailsCard(
        title: 'Reports',
        children: [
          if (reports.isEmpty)
            const Text(
              'Report will appear here once it is ready',
              style: TextStyle(color: AppColors.dashboardSecondaryText),
            )
          else
            for (final report in reports)
              _DocumentRow(
                label: report.$1,
                buttonLabel: 'View Report',
                onPressed: () => _openFile(report.$2),
              ),
        ],
      ),
      if (details.prescriptionFile.trim().isNotEmpty) ...[
        const SizedBox(height: 10),
        _DetailsCard(
          title: 'Prescription',
          children: [
            _DocumentRow(
              label: 'Prescription',
              buttonLabel: 'View Prescription',
              onPressed: () => _openFile(details.prescriptionFile),
            ),
          ],
        ),
      ],
    ];
  }

  Future<void> _openFile(String filename) async {
    final opened = await _viewModel.openFile(filename);
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open the file')));
    }
  }

  static String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String _formatTimestamp(String value) {
    final timestamp = DateTime.tryParse(value);
    if (timestamp == null) return value;
    return '${_formatDate(value)} ${timestamp.hour.toString().padLeft(2, '0')}:'
        '${timestamp.minute.toString().padLeft(2, '0')}';
  }

  static String _formatAmount(num amount) =>
      '₹${amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2)}';
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.dashboardCard,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.dashboardBorder),
      boxShadow: [
        BoxShadow(
          color: AppColors.dashboardPrimaryText.withValues(alpha: 0.045),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.dashboardPrimaryText,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );
}

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.dashboardSecondaryText),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: AppColors.dashboardPrimaryText,
                fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.label,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String label;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.dashboardPrimaryText,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        TextButton(onPressed: onPressed, child: Text(buttonLabel)),
      ],
    ),
  );
}

class _DetailMessage extends StatelessWidget {
  const _DetailMessage({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.dashboardCard,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.dashboardBorder),
    ),
    child: Column(
      children: [
        Text(message, textAlign: TextAlign.center),
        if (action != null) ...[const SizedBox(height: 8), action!],
      ],
    ),
  );
}
