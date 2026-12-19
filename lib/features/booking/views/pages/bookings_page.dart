import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xraiappv2/api/models/booking_summary.dart';
import 'package:xraiappv2/api/services/booking_api_service.dart';
import 'package:xraiappv2/api/token_storage.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/viewmodels/bookings_view_model.dart';
import 'package:xraiappv2/features/booking/views/pages/booking_detail_page.dart';

class BookingsPage extends StatefulWidget {
  const BookingsPage({
    required this.onBookTest,
    this.bookingApiService,
    this.tokenStorage,
    super.key,
  });

  final Future<void> Function() onBookTest;
  final BookingApiService? bookingApiService;
  final AuthTokenStore? tokenStorage;

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  late final BookingsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = BookingsViewModel(
      bookingApiService: widget.bookingApiService,
      tokenStorage: widget.tokenStorage,
    );
    unawaited(_viewModel.loadBookings());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _viewModel,
    builder: (context, _) => RefreshIndicator(
      onRefresh: _viewModel.loadBookings,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
        children: [
          Text(
            'My Bookings',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.dashboardPrimaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _BookingFilterChip(
                label: 'Upcoming',
                selected: _viewModel.filter == BookingListFilter.upcoming,
                onTap: () =>
                    _viewModel.selectFilter(BookingListFilter.upcoming),
              ),
              const SizedBox(width: 8),
              _BookingFilterChip(
                label: 'Past',
                selected: _viewModel.filter == BookingListFilter.past,
                onTap: () => _viewModel.selectFilter(BookingListFilter.past),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_viewModel.isLoading && _viewModel.bookings.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_viewModel.error case final error?)
            _BookingsError(message: error, onRetry: _viewModel.loadBookings)
          else if (_viewModel.bookings.isEmpty)
            _NoBookings(onBookTest: _bookTest)
          else if (_viewModel.visibleBookings.isEmpty)
            _NoFilteredBookings(filter: _viewModel.filter)
          else
            for (
              var index = 0;
              index < _viewModel.visibleBookings.length;
              index++
            ) ...[
              _BookingCard(
                booking: _viewModel.visibleBookings[index],
                onTap: () => _openDetails(_viewModel.visibleBookings[index]),
              ),
              if (index < _viewModel.visibleBookings.length - 1)
                const SizedBox(height: 10),
            ],
        ],
      ),
    ),
  );

  Future<void> _bookTest() async {
    await widget.onBookTest();
    if (mounted) await _viewModel.loadBookings();
  }

  void _openDetails(BookingSummary booking) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BookingDetailPage(
          bookingId: booking.bookingId,
          status: booking.status,
          bookingApiService: widget.bookingApiService,
        ),
      ),
    );
  }
}

class _BookingFilterChip extends StatelessWidget {
  const _BookingFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.selectedTimeSlotBackground : AppColors.white,
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColors.teal : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.teal : AppColors.dashboardText,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.onTap});

  final BookingSummary booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.dashboardCard,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    booking.services,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.dashboardPrimaryText,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StatusChip(status: booking.status),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              'For: ${booking.patientName}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.dashboardSecondaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            _BookingInfoRow(
              icon: Icons.event_available_outlined,
              text:
                  '${_formatDate(booking.date)}${_withSeparator(booking.slot)}',
            ),
            const SizedBox(height: 6),
            _BookingInfoRow(
              icon: Icons.location_on_outlined,
              text: booking.location.isNotEmpty
                  ? booking.location
                  : booking.visitType,
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _formatAmount(booking.amount),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.dashboardPrimaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (booking.hasReport)
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 15,
                        color: AppColors.teal,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Report available',
                        style: TextStyle(
                          color: AppColors.teal,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  static String _withSeparator(String value) =>
      value.isEmpty ? '' : ' · $value';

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

  static String _formatAmount(String value) {
    final amount = num.tryParse(value);
    if (amount == null) return value.isEmpty ? '₹0' : '₹$value';
    final formatted = amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2);
    final parts = formatted.split('.');
    final whole = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '₹${parts.length == 1 ? whole : '$whole.${parts.last}'}';
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final isPast = BookingsViewModel.isPastStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: isPast
            ? AppColors.dashboardLightBlue
            : AppColors.dashboardSuccess,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: const TextStyle(
          color: AppColors.dashboardPrimaryText,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _BookingInfoRow extends StatelessWidget {
  const _BookingInfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 15, color: AppColors.dashboardAccent),
      const SizedBox(width: 7),
      Expanded(
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.dashboardSecondaryText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  );
}

class _BookingsError extends StatelessWidget {
  const _BookingsError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => _MessageCard(
    message: message,
    action: TextButton(onPressed: onRetry, child: const Text('Retry')),
  );
}

class _NoBookings extends StatelessWidget {
  const _NoBookings({required this.onBookTest});

  final Future<void> Function() onBookTest;

  @override
  Widget build(BuildContext context) => _MessageCard(
    message: 'No bookings yet',
    action: ElevatedButton(
      onPressed: onBookTest,
      child: const Text('Book a Test'),
    ),
  );
}

class _NoFilteredBookings extends StatelessWidget {
  const _NoFilteredBookings({required this.filter});

  final BookingListFilter filter;

  @override
  Widget build(BuildContext context) => _MessageCard(
    message: filter == BookingListFilter.upcoming
        ? 'No upcoming bookings'
        : 'No past bookings',
  );
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.message, this.action});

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
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.dashboardPrimaryText,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (action != null) ...[const SizedBox(height: 10), action!],
      ],
    ),
  );
}
