import 'package:flutter_test/flutter_test.dart';
import 'package:anual_project_2026/providers/dashboard_provider.dart';

void main() {
  late DashboardProvider provider;

  setUp(() {
    provider = DashboardProvider();
  });

  group('DashboardProvider - Initialization', () {
    test('should initialize with null dashboard', () {
      expect(provider.dashboard, isNull);
      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
    });

    test('provider can be created without errors', () {
      expect(provider, isNotNull);
      expect(provider.dashboard, isNull);
    });

    test('provider notifies listeners', () {
      bool notified = false;
      provider.addListener(() {
        notified = true;
      });

      provider.clear();
      expect(notified, isTrue);
    });
  });

  group('DashboardProvider - Clear Method', () {
    test('should clear dashboard data', () {
      provider.clear();

      expect(provider.dashboard, isNull);
      expect(provider.error, isNull);
      expect(provider.isLoading, isFalse);
    });

    test('should notify listeners when clearing', () {
      int notificationCount = 0;
      provider.addListener(() => notificationCount++);

      provider.clear();

      expect(notificationCount, 1);
    });
  });

  group('DashboardProvider - Financial Calculations with Null Dashboard', () {
    test('should return 0 for total income when dashboard is null', () {
      expect(provider.getTotalIncome(), 0.0);
    });

    test('should return 0 for total expenses when dashboard is null', () {
      expect(provider.getTotalExpenses(), 0.0);
    });

    test('should return 0 for net balance when dashboard is null', () {
      expect(provider.getNetBalance(), 0.0);
    });
  });

  group('DashboardProvider - Chart Data with Null Dashboard', () {
    test('should return empty list for category chart data when dashboard is null', () {
      final chartData = provider.getCategoryChartData();
      expect(chartData, isEmpty);
    });

    test('should return empty list for payment method chart data when dashboard is null', () {
      final chartData = provider.getPaymentMethodChartData();
      expect(chartData, isEmpty);
    });

    test('should return empty list for trends data when dashboard is null', () {
      final trendsData = provider.getTrendsData();
      expect(trendsData, isEmpty);
    });

    test('should return empty list for payment method totals', () {
      final paymentMethodTotals = provider.getPaymentMethodTotals();
      expect(paymentMethodTotals, isEmpty);
    });
  });

  group('DashboardProvider - Error Handling', () {
    test('should have null error initially', () {
      expect(provider.error, isNull);
    });

    test('should clear error when clearing dashboard', () {
      provider.clear();
      expect(provider.error, isNull);
    });
  });

  group('DashboardProvider - Loading State', () {
    test('should not be loading initially', () {
      expect(provider.isLoading, isFalse);
    });

    test('should not be loading after clear', () {
      provider.clear();
      expect(provider.isLoading, isFalse);
    });
  });
}
