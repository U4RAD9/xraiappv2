import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/models/booking_details.dart';
import 'package:xraiappv2/features/booking/models/xray_view.dart';

class BookingPlaceholderPage extends StatelessWidget {
  const BookingPlaceholderPage({
    required this.title,
    required this.message,
    required this.icon,
    this.booking,
    super.key,
  });

  final String title;
  final String message;
  final IconData icon;
  final BookingDetails? booking;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.light().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.background,
          brightness: Brightness.light,
        ),
      ),
      child: Scaffold(
        backgroundColor: AppColors.dashboardBackground,
        appBar: AppBar(
          title: Text(title),
          backgroundColor: AppColors.dashboardBackground,
          foregroundColor: AppColors.dashboardText,
          elevation: 0,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: AppColors.softTeal,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 34, color: AppColors.teal),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.dashboardText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.mutedText,
                    ),
                  ),
                  if (booking != null) ...[
                    const SizedBox(height: 20),
                    BookingDetailsSummary(booking: booking!),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BookingDetailsSummary extends StatelessWidget {
  const BookingDetailsSummary({required this.booking, super.key});

  final BookingDetails booking;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Patient: ${booking.patient.name}',
            style: const TextStyle(
              color: AppColors.dashboardText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          for (final test in booking.tests) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    test.xRayViews == null || test.xRayViews!.isEmpty
                        ? test.name
                        : '${test.name} - ${test.xRayViews!.map((view) => view.label).join(', ')}',
                    style: const TextStyle(color: AppColors.dashboardText),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '₹${test.price}',
                  style: const TextStyle(
                    color: AppColors.dashboardText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          const Divider(height: 16),
          const Text(
            'Home Visit',
            style: TextStyle(
              color: AppColors.dashboardText,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Time slot: ${booking.timeSlot}',
            style: const TextStyle(color: AppColors.mutedText),
          ),
          if (booking.address case final address?) ...[
            const SizedBox(height: 5),
            Text(
              '${address.label}: ${address.lineOne}, ${address.lineTwo}',
              style: const TextStyle(color: AppColors.mutedText, height: 1.4),
            ),
          ],
          if (booking.prescription case final prescription?) ...[
            const SizedBox(height: 5),
            Text(
              'Prescription: ${prescription.name}',
              style: const TextStyle(color: AppColors.mutedText),
            ),
          ],
          const SizedBox(height: 5),
          Text(
            'Payment: ${booking.paymentMode.label}',
            style: const TextStyle(color: AppColors.mutedText),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total',
                  style: TextStyle(
                    color: AppColors.dashboardText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '₹${booking.totalPrice}',
                style: const TextStyle(
                  color: AppColors.teal,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
