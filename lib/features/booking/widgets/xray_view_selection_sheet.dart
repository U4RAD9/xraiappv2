import 'package:flutter/material.dart';
import 'package:xraiappv2/core/constants/app_colors.dart';
import 'package:xraiappv2/features/booking/models/xray_view.dart';
import 'package:xraiappv2/features/booking/viewmodels/test_selection_view_model.dart';

class XRayViewSelectionSheet extends StatelessWidget {
  const XRayViewSelectionSheet({required this.viewModel, super.key});

  final TestSelectionViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SELECT VIEW',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.dashboardText,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _XRayViewOption(
                        key: const ValueKey('xray-view-option-single'),
                        view: XRayView.singleView,
                        isSelected: viewModel.pendingXRayViews.contains(
                          XRayView.singleView,
                        ),
                        onTap: () => viewModel.toggleXRayViewSelection(
                          XRayView.singleView,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _XRayViewOption(
                        key: const ValueKey('xray-view-option-double'),
                        view: XRayView.doubleView,
                        isSelected: viewModel.pendingXRayViews.contains(
                          XRayView.doubleView,
                        ),
                        onTap: () => viewModel.toggleXRayViewSelection(
                          XRayView.doubleView,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    key: const ValueKey('xray-view-confirm'),
                    onPressed: viewModel.canConfirmXRayViewSelection
                        ? () => Navigator.of(context).pop(true)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.background,
                      foregroundColor: AppColors.white,
                      disabledBackgroundColor: AppColors.border,
                      disabledForegroundColor: AppColors.mutedText,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'Confirm',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _XRayViewOption extends StatelessWidget {
  const _XRayViewOption({
    required this.view,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final XRayView view;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.softTeal : AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 76,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.teal : AppColors.border,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Text(
            view.label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.dashboardText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
