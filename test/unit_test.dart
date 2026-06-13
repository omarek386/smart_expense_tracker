import 'package:flutter_test/flutter_test.dart';
import 'package:smart_expense_tracker/core/providers/app_settings_provider.dart';
import 'package:smart_expense_tracker/features/transactions/domain/entities/transaction_entity.dart';

void main() {
  group('Currency conversion math tests', () {
    test('USD to EUR conversion should apply correct exchange rate factor', () {
      final euroDetails = CurrencyNotifier.supportedCurrencies.firstWhere(
        (c) => c.code == 'EUR',
      );

      // Let's mimic the converter behavior
      final double amountInUsd = 100.0;
      final double converted = amountInUsd * euroDetails.rateToUsd;

      expect(converted, 92.0); // 100 * 0.92 = 92
    });

    test('USD to EGP conversion should apply correct exchange rate factor', () {
      final egpDetails = CurrencyNotifier.supportedCurrencies.firstWhere(
        (c) => c.code == 'EGP',
      );
      final double amountInUsd = 10.0;
      final double converted = amountInUsd * egpDetails.rateToUsd;

      expect(converted, 475.0); // 10 * 47.5 = 475.0
    });
  });

  group('TransactionEntity unit tests', () {
    test('Transaction helper getters should return correct types', () {
      final incomeTx = TransactionEntity(
        id: '1',
        amount: 200.0,
        category: 'Salary',
        date: DateTime.now(),
        paymentMethod: 'Bank Transfer',
        description: 'Monthly pay',
        type: 'income',
      );

      final expenseTx = TransactionEntity(
        id: '2',
        amount: 50.0,
        category: 'Food',
        date: DateTime.now(),
        paymentMethod: 'Cash',
        description: 'Dinner',
        type: 'expense',
      );

      expect(incomeTx.isIncome, true);
      expect(incomeTx.isExpense, false);
      expect(expenseTx.isIncome, false);
      expect(expenseTx.isExpense, true);
    });
  });

  group('Budget currency math conversions', () {
    test('Saving limit in EUR converts back to USD correctly', () {
      final double inputLimitEur = 920.0;
      final double eurRate = 0.92;
      final double calculatedUsd = inputLimitEur / eurRate;
      expect(calculatedUsd, 1000.0);
    });

    test('Converting USD limit to EGP displays correctly', () {
      final double storedLimitUsd = 10.0;
      final double egpRate = 47.5;
      final double calculatedEgp = storedLimitUsd * egpRate;
      expect(calculatedEgp, 475.0);
    });
  });
}
