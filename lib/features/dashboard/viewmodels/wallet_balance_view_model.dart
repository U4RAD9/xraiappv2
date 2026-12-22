import 'package:flutter/foundation.dart';
import 'package:xraiappv2/api/services/wallet_api_service.dart';

class WalletBalanceViewModel extends ChangeNotifier {
  WalletBalanceViewModel({WalletApiService? walletApiService})
    : _walletApiService = walletApiService ?? WalletApiService();

  final WalletApiService _walletApiService;
  double? _balance;
  bool _isLoading = true;
  bool _isDisposed = false;

  double? get balance => _balance;
  bool get isLoading => _isLoading;

  String get formattedBalance => formatWalletBalance(_balance ?? 0.0);

  static String formatWalletBalance(double balance) {
    final fixed = balance.abs().toStringAsFixed(2);
    final decimalIndex = fixed.indexOf('.');
    final integer = fixed.substring(0, decimalIndex);
    final groupedInteger = integer.length <= 3
        ? integer
        : '${_groupIndianDigits(integer.substring(0, integer.length - 3))},'
              '${integer.substring(integer.length - 3)}';
    final sign = balance.isNegative ? '-' : '';
    return '₹$sign$groupedInteger${fixed.substring(decimalIndex)}';
  }

  static String _groupIndianDigits(String value) {
    final groups = <String>[];
    var end = value.length;
    while (end > 0) {
      final start = end > 2 ? end - 2 : 0;
      groups.add(value.substring(start, end));
      end = start;
    }
    return groups.reversed.join(',');
  }

  Future<void> loadBalance() async {
    _isLoading = true;
    notifyListeners();
    try {
      _balance = (await _walletApiService.getBalance()).amount;
    } on Exception {
      _balance = 0.0;
    } finally {
      _isLoading = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
