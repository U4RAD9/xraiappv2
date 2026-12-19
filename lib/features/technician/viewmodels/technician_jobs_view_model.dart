import 'package:flutter/foundation.dart';
import 'package:xraiappv2/features/technician/models/technician.dart';
import 'package:xraiappv2/features/technician/models/technician_job.dart';
import 'package:xraiappv2/features/technician/repositories/technician_jobs_repository.dart';

enum TechnicianJobFilter {
  all('All Jobs'),
  pending('Pending'),
  completed('Completed');

  const TechnicianJobFilter(this.label);

  final String label;
}

class TechnicianJobsViewModel extends ChangeNotifier {
  TechnicianJobsViewModel({
    TechnicianJobsRepository repository = const TechnicianJobsRepository(),
  }) : technician = repository.technician,
       _jobs = List.unmodifiable(repository.jobs);

  final Technician technician;
  final List<TechnicianJob> _jobs;
  TechnicianJobFilter _selectedFilter = TechnicianJobFilter.all;
  TechnicianJob? _selectedJob;

  List<TechnicianJob> get jobs => List.unmodifiable(_jobs);

  List<TechnicianJob> get visibleJobs =>
      List.unmodifiable(switch (_selectedFilter) {
        TechnicianJobFilter.all => _jobs,
        TechnicianJobFilter.pending =>
          _jobs.where((job) => !job.isCompleted).toList(),
        TechnicianJobFilter.completed =>
          _jobs.where((job) => job.isCompleted).toList(),
      });

  TechnicianJobFilter get selectedFilter => _selectedFilter;

  TechnicianJob? get selectedJob => _selectedJob;

  int get pendingCount => _jobs.where((job) => !job.isCompleted).length;

  int get completedCount => _jobs.where((job) => job.isCompleted).length;

  int get payPendingCount => _jobs
      .where((job) => job.paymentStatus == TechnicianPaymentStatus.pending)
      .length;

  int get countForFilter => switch (_selectedFilter) {
    TechnicianJobFilter.all => _jobs.length,
    TechnicianJobFilter.pending => pendingCount,
    TechnicianJobFilter.completed => completedCount,
  };

  void selectFilter(TechnicianJobFilter filter) {
    if (_selectedFilter == filter) return;
    _selectedFilter = filter;
    notifyListeners();
  }

  void selectJob(TechnicianJob job) {
    final selected = _jobs.where((item) => item.id == job.id);
    if (selected.isEmpty) {
      throw ArgumentError.value(job.id, 'job.id', 'Job is not in this list.');
    }
    _selectedJob = selected.first;
    notifyListeners();
  }
}
