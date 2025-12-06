/// Phase 2C: Container for transactions with their loading state and breakdown
/// Eliminates 4x duplication in PaymentMethodDetailsProvider
class TransactionSet {
  final List<dynamic> transactions;
  final bool isLoading;
  final String? error;
  final Map<String, double> categoryBreakdown;

  const TransactionSet({
    required this.transactions,
    required this.isLoading,
    this.error,
    required this.categoryBreakdown,
  });

  factory TransactionSet.empty() {
    return const TransactionSet(
      transactions: [],
      isLoading: false,
      categoryBreakdown: {},
    );
  }

  factory TransactionSet.loading() {
    return const TransactionSet(
      transactions: [],
      isLoading: true,
      categoryBreakdown: {},
    );
  }

  factory TransactionSet.error(String error) {
    return TransactionSet(
      transactions: [],
      isLoading: false,
      error: error,
      categoryBreakdown: {},
    );
  }
}
