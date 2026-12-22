class WalletBalance {
  const WalletBalance(this.amount);

  final double amount;
}

class WalletApiService {
  Future<WalletBalance> getBalance() async {
    // TODO: customer wallet endpoint is pending from the backend.
    return const WalletBalance(0.0);
  }
}
