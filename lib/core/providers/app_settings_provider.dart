import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Theme Mode Provider
class ThemeNotifier extends StateNotifier<ThemeMode> {
  static const _themeKey = 'user_theme_mode';

  ThemeNotifier() : super(ThemeMode.system) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getInt(_themeKey);
    if (index != null) {
      state = ThemeMode.values[index];
    }
  }

  Future<void> toggleTheme(bool isDark) async {
    final newMode = isDark ? ThemeMode.dark : ThemeMode.light;
    state = newMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, newMode.index);
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

// Currency details
class CurrencyDetails {
  final String code;
  final String symbol;
  final double rateToUsd; // e.g. 1 USD = X Currency

  const CurrencyDetails({
    required this.code,
    required this.symbol,
    required this.rateToUsd,
  });
}

class CurrencyNotifier extends StateNotifier<CurrencyDetails> {
  static const _currencyKey = 'user_currency_code';

  static const List<CurrencyDetails> supportedCurrencies = [
    CurrencyDetails(code: 'USD', symbol: '\$', rateToUsd: 1.0),
    CurrencyDetails(code: 'EUR', symbol: '€', rateToUsd: 0.92),
    CurrencyDetails(code: 'GBP', symbol: '£', rateToUsd: 0.79),
    CurrencyDetails(code: 'EGP', symbol: 'E£', rateToUsd: 47.50),
    CurrencyDetails(code: 'SAR', symbol: 'SR', rateToUsd: 3.75),
  ];

  CurrencyNotifier() : super(supportedCurrencies[0]) {
    _loadCurrency();
  }

  Future<void> _loadCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_currencyKey) ?? 'USD';
    final match = supportedCurrencies.firstWhere(
      (c) => c.code == code,
      orElse: () => supportedCurrencies[0],
    );
    state = match;
  }

  Future<void> setCurrency(String code) async {
    final match = supportedCurrencies.firstWhere(
      (c) => c.code == code,
      orElse: () => supportedCurrencies[0],
    );
    state = match;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, code);
  }

  /// Converts an amount (assumed in USD) to the active currency value
  double convert(double amountInUsd) {
    return amountInUsd * state.rateToUsd;
  }
}

final currencyProvider =
    StateNotifierProvider<CurrencyNotifier, CurrencyDetails>((ref) {
      return CurrencyNotifier();
    });
