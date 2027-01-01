import 'package:flutter/material.dart';

enum CurrencyCode { khr, usd }

class BankAccount {
  BankAccount({
    required this.id,
    required this.title,
    required this.accountNumber,
    required this.currency,
    required this.balance,
    required this.type,
    this.isPrimary = false,
  });

  final String id;
  final String title;
  final String accountNumber;
  final CurrencyCode currency;
  double balance;
  final String type;
  final bool isPrimary;

  String get maskedNumber {
    if (accountNumber.length < 4) return accountNumber;
    return '•• ${accountNumber.substring(accountNumber.length - 4)}';
  }
}

enum TransactionKind { transfer, payment, topUp, qrPay, receive, deposit }

class BankTransaction {
  const BankTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.currency,
    required this.isCredit,
    required this.date,
    required this.kind,
    required this.accountName,
    this.fee = 0,
  });

  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final CurrencyCode currency;
  final bool isCredit;
  final DateTime date;
  final TransactionKind kind;
  final String accountName;
  final double fee;

  IconData get icon {
    switch (kind) {
      case TransactionKind.transfer:
        return Icons.swap_horiz_rounded;
      case TransactionKind.payment:
        return Icons.receipt_long_outlined;
      case TransactionKind.topUp:
        return Icons.smartphone_rounded;
      case TransactionKind.qrPay:
        return Icons.qr_code_scanner_rounded;
      case TransactionKind.receive:
        return Icons.arrow_downward_rounded;
      case TransactionKind.deposit:
        return Icons.trending_up_rounded;
    }
  }
}

class FavoriteRecipient {
  const FavoriteRecipient({
    required this.id,
    required this.name,
    required this.bankName,
    required this.accountNumber,
    required this.currency,
    this.category = 'Transfer',
  });

  final String id;
  final String name;
  final String bankName;
  final String accountNumber;
  final CurrencyCode currency;
  final String category;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    return parts.take(2).map((e) => e[0].toUpperCase()).join();
  }
}

enum NotificationCategory { transaction, promotion, security }

class BankNotification {
  BankNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    required this.category,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime date;
  final NotificationCategory category;
  bool isRead;
}

class TermDeposit {
  const TermDeposit({
    required this.id,
    required this.title,
    required this.principal,
    required this.currency,
    required this.ratePercent,
    required this.months,
    required this.startDate,
  });

  final String id;
  final String title;
  final double principal;
  final CurrencyCode currency;
  final double ratePercent;
  final int months;
  final DateTime startDate;

  double get estimatedInterest =>
      principal * (ratePercent / 100) * (months / 12);
}

class MarketProduct {
  const MarketProduct({
    required this.id,
    required this.name,
    required this.seller,
    required this.category,
    required this.priceUsd,
    required this.rating,
    required this.description,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String name;
  final String seller;
  final String category;
  final double priceUsd;
  final double rating;
  final String description;
  final IconData icon;
  final Color accentColor;
}

class ExchangeRateItem {
  const ExchangeRateItem({
    required this.code,
    required this.name,
    required this.flag,
    required this.buyKhr,
    required this.sellKhr,
  });

  final String code;
  final String name;
  final String flag;
  final double buyKhr;
  final double sellKhr;
}

class BranchLocation {
  const BranchLocation({
    required this.name,
    required this.address,
    required this.distance,
    required this.isAtm24h,
    required this.services,
  });

  final String name;
  final String address;
  final String distance;
  final bool isAtm24h;
  final String services;
}

/// Formats integer Riel amounts like `750,345,000`.
String formatKhrNumber(double value) {
  final rounded = value.round();
  final str = rounded.abs().toString();
  final formatted = str.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return rounded < 0 ? '-$formatted' : formatted;
}

/// Formats USD amounts like `15,000.56`.
String formatUsdNumber(double value) {
  final parts = value.abs().toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final sign = value < 0 ? '-' : '';
  return '$sign$whole.${parts[1]}';
}

String formatCurrency(double value, CurrencyCode currency, {bool withSymbol = true}) {
  if (currency == CurrencyCode.khr) {
    final numStr = formatKhrNumber(value);
    return withSymbol ? '$numStr ៛' : numStr;
  }
  final numStr = formatUsdNumber(value);
  return withSymbol ? '\$$numStr' : numStr;
}

String formatShortDateTime(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${months[d.month - 1]} ${d.year}, $hh:$mm';
}
