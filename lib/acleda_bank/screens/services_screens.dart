import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/banking_models.dart';
import '../state/acleda_controller.dart';
import '../theme/acleda_theme.dart';
import '../widgets/acleda_painters.dart';
import 'banking_actions_screens.dart';

// ============================================================================
// ACCOUNTS SCREEN
// ============================================================================
class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Accounts'),
        actions: [
          IconButton(
            tooltip: app.hideBalances ? 'Show balances' : 'Hide balances',
            onPressed: app.toggleHideBalances,
            icon: Icon(
              app.hideBalances ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Balances',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.grey[700],
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          app.hideBalances
                              ? '•••,•••,••• ៛'
                              : '${formatKhrNumber(app.totalKhrBalance)} ៛',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          app.hideBalances
                              ? '\$••,•••.••'
                              : formatCurrency(app.totalUsdBalance, CurrencyCode.usd),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: isDark ? AcledaColors.gold : AcledaColors.lightNavy,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('All Accounts', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final acc in app.accounts) ...[
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: acc.currency == CurrencyCode.khr
                            ? AcledaColors.gold.withValues(alpha: 0.2)
                            : AcledaColors.usdBlue.withValues(alpha: 0.2),
                        child: Text(
                          acc.currency == CurrencyCode.khr ? '៛' : '\$',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: acc.currency == CurrencyCode.khr
                                ? AcledaColors.gold
                                : AcledaColors.usdBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(acc.title,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            Text(
                              '${acc.type} • ${acc.accountNumber}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.white60 : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy account number',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: acc.accountNumber));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Copied ${acc.accountNumber}')),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 19),
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Available Balance',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark ? Colors.white60 : Colors.grey[600],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            app.hideBalances
                                ? '••••••'
                                : formatCurrency(acc.balance, acc.currency),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const TransfersScreen()),
            ),
            icon: const Icon(Icons.swap_horiz_rounded),
            label: const Text('Transfer from Account'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TRANSACTION HISTORY + RECEIPT SHEET
// ============================================================================
class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final txns = app.transactions.where((t) {
      if (_filter == 'Incoming') return t.isCredit;
      if (_filter == 'Outgoing') return !t.isCredit;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Transaction History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: ['All', 'Incoming', 'Outgoing'].map((f) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: txns.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) => TransactionTile(txn: txns[index]),
            ),
          ),
        ],
      ),
    );
  }
}

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.txn});

  final BankTransaction txn;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sign = txn.isCredit ? '+' : '-';
    final amountColor = txn.isCredit
        ? AcledaColors.success
        : (isDark ? Colors.white : const Color(0xFF101D36));

    return GlassCard(
      onTap: () => showTransactionReceiptSheet(context, txn),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 16,
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: (txn.isCredit ? AcledaColors.success : AcledaColors.usdBlue)
                .withValues(alpha: 0.16),
            child: Icon(
              txn.icon,
              size: 20,
              color: txn.isCredit ? AcledaColors.success : AcledaColors.usdBlue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  txn.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
                const SizedBox(height: 2),
                Text(
                  '${txn.subtitle} • ${formatShortDateTime(txn.date)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white60 : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$sign${formatCurrency(txn.amount, txn.currency)}',
            style: TextStyle(
              color: amountColor,
              fontWeight: FontWeight.w800,
              fontSize: 14.5,
            ),
          ),
        ],
      ),
    );
  }
}

void showTransactionReceiptSheet(BuildContext context, BankTransaction txn) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: isDark ? const Color(0xFF0B1C3D) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Icon(Icons.check_circle_rounded, color: AcledaColors.success, size: 48),
          const SizedBox(height: 8),
          Text(
            '${txn.isCredit ? '+' : '-'}${formatCurrency(txn.amount, txn.currency)}',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          Text(txn.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const Divider(height: 28),
          _ReceiptRow('Reference ID', txn.id),
          _ReceiptRow('Account', txn.accountName),
          _ReceiptRow('Description', txn.subtitle),
          _ReceiptRow('Date', formatShortDateTime(txn.date)),
          _ReceiptRow('Fee', txn.fee == 0 ? 'Free' : formatCurrency(txn.fee, txn.currency)),
          const _ReceiptRow('Status', 'Completed'),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ),
        ],
      ),
    ),
  );
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[500])),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// DEPOSITS SCREEN
// ============================================================================
class DepositsScreen extends StatefulWidget {
  const DepositsScreen({super.key});

  @override
  State<DepositsScreen> createState() => _DepositsScreenState();
}

class _DepositsScreenState extends State<DepositsScreen> {
  final _amountCtrl = TextEditingController(text: '500');
  int _months = 12;
  String? _accountId;

  double get _rate => _months == 12 ? 5.50 : (_months == 6 ? 4.75 : 4.00);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _accountId ??= AcledaScope.read(context).accountsFor(CurrencyCode.usd).first.id;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _openDeposit() async {
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (amount < 50) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimum deposit amount is 50.')),
      );
      return;
    }
    final app = AcledaScope.read(context);
    final acc = app.accounts.firstWhere((a) => a.id == _accountId);
    final err = app.openTermDeposit(
      accountId: acc.id,
      amount: amount,
      months: _months,
      ratePercent: _rate,
    );
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    await showSuccessReceiptDialog(
      context,
      title: 'Term Deposit Opened',
      amountText: formatCurrency(amount, acc.currency),
      recipient: '$_months Months @ ${_rate.toStringAsFixed(2)}% p.a.',
      subtitle: 'Auto-maturity enabled',
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Term Deposits')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Active Deposits', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final d in app.deposits) ...[
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AcledaColors.gold,
                    child: Icon(Icons.trending_up_rounded, color: AcledaColors.navyDeep),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${d.ratePercent.toStringAsFixed(2)}% p.a. • Est. interest +${formatCurrency(d.estimatedInterest, d.currency)}',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  Text(
                    formatCurrency(d.principal, d.currency),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),
          const Text('Open New Term Deposit', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _accountId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Funding Account'),
            items: app.accounts
                .map((a) => DropdownMenuItem(
                      value: a.id,
                      child: Text('${a.title} ${a.maskedNumber} (${formatCurrency(a.balance, a.currency)})'),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _accountId = v),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [3, 6, 12].map((m) {
              return ChoiceChip(
                label: Text('$m Months (${m == 12 ? '5.50%' : m == 6 ? '4.75%' : '4.00%'})'),
                selected: _months == m,
                onSelected: (_) => setState(() => _months = m),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Principal Amount'),
          ),
          const SizedBox(height: 18),
          FilledButton(onPressed: _openDeposit, child: const Text('Open Term Deposit')),
        ],
      ),
    );
  }
}

// ============================================================================
// LOANS SCREEN (INTERACTIVE EMI CALCULATOR)
// ============================================================================
class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  double _loanAmount = 5000;
  int _months = 24;
  final double _annualRate = 9.0;

  double get _monthlyEmi {
    final r = (_annualRate / 100) / 12;
    final factor = math.pow(1 + r, _months);
    return (_loanAmount * r * factor) / (factor - 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loans')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ESTIMATED MONTHLY INSTALLMENT',
                    style: TextStyle(fontSize: 11, letterSpacing: 1.2)),
                const SizedBox(height: 6),
                Text(
                  '${formatCurrency(_monthlyEmi, CurrencyCode.usd)} / mo',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AcledaColors.gold,
                  ),
                ),
                const SizedBox(height: 4),
                Text('Interest Rate: ${_annualRate.toStringAsFixed(1)}% p.a. • Term: $_months months'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Loan Amount: ${formatCurrency(_loanAmount, CurrencyCode.usd)}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          Slider(
            min: 500,
            max: 50000,
            divisions: 99,
            value: _loanAmount,
            onChanged: (v) => setState(() => _loanAmount = v.roundToDouble()),
          ),
          const SizedBox(height: 8),
          Text('Duration: $_months Months', style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [12, 24, 36, 48, 60].map((m) {
              return ChoiceChip(
                label: Text('${m}m'),
                selected: _months == m,
                onSelected: (_) => setState(() => _months = m),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              showSuccessReceiptDialog(
                context,
                title: 'Loan Inquiry Submitted',
                amountText: formatCurrency(_loanAmount, CurrencyCode.usd),
                recipient: 'Term: $_months months',
                subtitle: 'An ACLEDA Loan Officer will contact you within 24 hours.',
              );
            },
            child: const Text('Request Loan Consultation'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// EXCHANGE RATE & CURRENCY CONVERTER SCREEN
// ============================================================================
class ExchangeRateScreen extends StatefulWidget {
  const ExchangeRateScreen({super.key});

  @override
  State<ExchangeRateScreen> createState() => _ExchangeRateScreenState();
}

class _ExchangeRateScreenState extends State<ExchangeRateScreen> {
  final _amountCtrl = TextEditingController(text: '100');
  String _selectedCode = 'USD';

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = AcledaController.exchangeRates.firstWhere((e) => e.code == _selectedCode);
    final input = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final convertedKhr = input * item.buyKhr;

    return Scaffold(
      appBar: AppBar(title: const Text('Exchange Rate')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Currency Converter', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(labelText: 'Amount'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCode,
                        isExpanded: true,
                        items: AcledaController.exchangeRates
                            .map((r) => DropdownMenuItem(value: r.code, child: Text(r.code)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedCode = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '= ${formatKhrNumber(convertedKhr)} ៛ (KHR)',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AcledaColors.gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Today\'s Counter Rates (vs KHR)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final rate in AcledaController.exchangeRates) ...[
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Text(rate.flag, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rate.code, style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text(rate.name, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Buy: ${rate.buyKhr} ៛',
                          style: const TextStyle(color: AcledaColors.success, fontWeight: FontWeight.w600)),
                      Text('Sell: ${rate.sellKhr} ៛',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

// ============================================================================
// CAMBODIA MARKET + PRODUCT DETAIL SCREEN
// ============================================================================
class CambodiaMarketScreen extends StatefulWidget {
  const CambodiaMarketScreen({super.key});

  @override
  State<CambodiaMarketScreen> createState() => _CambodiaMarketScreenState();
}

class _CambodiaMarketScreenState extends State<CambodiaMarketScreen> {
  String _query = '';
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    final products = AcledaController.marketProducts.where((p) {
      final matchCat = _category == 'All' || p.category == _category;
      final matchQ = _query.isEmpty ||
          p.name.toLowerCase().contains(_query.toLowerCase()) ||
          p.seller.toLowerCase().contains(_query.toLowerCase());
      return matchCat && matchQ;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Cambodia Market')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search Cambodian products...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['All', 'Gourmet', 'Craft', 'Coffee', 'Electronics', 'Home'].map((c) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 230,
                mainAxisExtent: 215,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final item = products[index];
                return GlassCard(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => MarketProductDetailScreen(product: item),
                    ),
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 82,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: item.accentColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(item.icon, size: 42, color: item.accentColor),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                formatCurrency(item.priceUsd, CurrencyCode.usd),
                                style: const TextStyle(
                                  color: AcledaColors.gold,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.star_rounded, size: 15, color: AcledaColors.gold),
                          Text(' ${item.rating}', style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class MarketProductDetailScreen extends StatefulWidget {
  const MarketProductDetailScreen({super.key, required this.product});

  final MarketProduct product;

  @override
  State<MarketProductDetailScreen> createState() => _MarketProductDetailScreenState();
}

class _MarketProductDetailScreenState extends State<MarketProductDetailScreen> {
  int _qty = 1;

  Future<void> _buyNow() async {
    final app = AcledaScope.read(context);
    final usdAccount = app.accountsFor(CurrencyCode.usd).first;
    final total = widget.product.priceUsd * _qty;

    final err = app.performDebit(
      accountId: usdAccount.id,
      amount: total,
      title: widget.product.name,
      subtitle: 'Cambodia Market • Qty $_qty',
      kind: TransactionKind.payment,
    );
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }

    await showSuccessReceiptDialog(
      context,
      title: 'Order Confirmed',
      amountText: formatCurrency(total, CurrencyCode.usd),
      recipient: '${widget.product.name} × $_qty',
      subtitle: 'Seller: ${widget.product.seller}',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(title: Text(p.category)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 210,
            decoration: BoxDecoration(
              color: p.accentColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(p.icon, size: 96, color: p.accentColor),
          ),
          const SizedBox(height: 20),
          Text(p.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Sold by ${p.seller}  •  ★ ${p.rating}'),
          const SizedBox(height: 14),
          Text(
            formatCurrency(p.priceUsd, CurrencyCode.usd),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: AcledaColors.gold,
            ),
          ),
          const SizedBox(height: 18),
          const Text('Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(p.description, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text('Quantity', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
              IconButton.outlined(
                onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                icon: const Icon(Icons.remove),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text('$_qty', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              ),
              IconButton.outlined(
                onPressed: () => setState(() => _qty++),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _buyNow,
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text('Pay ${formatCurrency(p.priceUsd * _qty, CurrencyCode.usd)} with ACLEDA'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TOANCHET SUPER-APP HUB (4 O'CLOCK ORBITAL SHORTCUT)
// ============================================================================
class ToanchetHubScreen extends StatelessWidget {
  const ToanchetHubScreen({super.key});

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final quickModules = [
      (
        'Cambodia Market',
        'Artisan goods & shop',
        Icons.storefront_rounded,
        AcledaColors.gold,
        () => _push(context, const CambodiaMarketScreen()),
      ),
      (
        'Scan KHQR',
        'Pay local merchants',
        Icons.qr_code_scanner_rounded,
        AcledaColors.khqrRed,
        () => _push(context, const ScanQrScreen()),
      ),
      (
        'Quick Cash',
        'Cardless ATM code',
        Icons.payments_outlined,
        AcledaColors.usdBlue,
        () => _push(context, const QuickCashScreen()),
      ),
      (
        'CSX Trade',
        'Cambodia stock market',
        Icons.candlestick_chart_outlined,
        AcledaColors.success,
        () => _push(context, const CsxTradeScreen()),
      ),
      (
        'Exchange Rate',
        'USD • THB • EUR • JPY',
        Icons.currency_exchange_rounded,
        AcledaColors.goldBright,
        () => _push(context, const ExchangeRateScreen()),
      ),
      (
        'Public Services',
        'Tax, NSSF & Ministry',
        Icons.account_balance_outlined,
        const Color(0xFF38BDF8),
        () => _push(context, const PublicServicesScreen()),
      ),
      (
        'Branch Locator',
        'ATMs & 24/7 VTMs',
        Icons.location_on_outlined,
        const Color(0xFFA78BFA),
        () => _push(context, const LocatorScreen()),
      ),
      (
        '24/7 Support',
        'Call center & FAQs',
        Icons.support_agent_rounded,
        const Color(0xFFF472B6),
        () => _push(context, const SupportScreen()),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Toanchet')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(18),
            borderColor: AcledaColors.gold,
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AcledaColors.gold.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(child: OrbitalToanchetIcon(size: 36)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ACLEDA Toanchet Ecosystem',
                        style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Shop local merchants, scan KHQR, check CSX stocks, and access public services.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: isDark ? Colors.white70 : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 106,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: quickModules.length,
            itemBuilder: (context, index) {
              final item = quickModules[index];
              return GlassCard(
                onTap: item.$5,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.$3, color: item.$4, size: 26),
                    const SizedBox(height: 8),
                    Text(
                      item.$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                    Text(
                      item.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark ? Colors.white60 : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Featured in Cambodia Market',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                onPressed: () => _push(context, const CambodiaMarketScreen()),
                child: const Text('Browse all', style: TextStyle(color: AcledaColors.gold)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final product in AcledaController.marketProducts.take(3)) ...[
            GlassCard(
              onTap: () => _push(context, MarketProductDetailScreen(product: product)),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: product.accentColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(product.icon, color: product.accentColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${product.seller} • ★ ${product.rating}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white60 : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatCurrency(product.priceUsd, CurrencyCode.usd),
                    style: const TextStyle(
                      color: AcledaColors.gold,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

// ============================================================================
// BRANCH & ATM LOCATOR / CSX / PUBLIC SERVICES / SUPPORT
// ============================================================================
class LocatorScreen extends StatelessWidget {
  const LocatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Branch & ATM Locator')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: AcledaController.branches.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final b = AcledaController.branches[index];
          return GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  backgroundColor: AcledaColors.gold,
                  child: Icon(Icons.location_on_rounded, color: AcledaColors.navyDeep),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          ),
                          Text(b.distance,
                              style: const TextStyle(
                                  color: AcledaColors.gold, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(b.address, style: const TextStyle(fontSize: 12.5)),
                      const SizedBox(height: 6),
                      Text(b.services,
                          style: const TextStyle(fontSize: 11.5, color: AcledaColors.usdBlue)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class CsxTradeScreen extends StatelessWidget {
  const CsxTradeScreen({super.key});

  static const _stocks = [
    ('ABC', 'ACLEDA Bank Plc.', '7,420 KHR', '+1.36%', true),
    ('PWSA', 'Phnom Penh Water Supply', '7,280 KHR', '+0.55%', true),
    ('PPAP', 'Phnom Penh Autonomous Port', '13,600 KHR', '-0.44%', false),
    ('PAS', 'Sihanoukville Port', '12,420 KHR', '+0.81%', true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CSX Trade')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const GlassCard(
            padding: EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cambodia Securities Exchange',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                SizedBox(height: 4),
                Text('CSX Index: 428.64  (+0.92%)',
                    style: TextStyle(color: AcledaColors.success, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final s in _stocks) ...[
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AcledaColors.gold.withValues(alpha: 0.2),
                    child: Text(s.$1,
                        style: const TextStyle(
                            color: AcledaColors.gold, fontWeight: FontWeight.w800, fontSize: 11)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.$1, style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text(s.$2, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(s.$3, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(
                        s.$4,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: s.$5 ? AcledaColors.success : AcledaColors.khqrRed,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class PublicServicesScreen extends StatelessWidget {
  const PublicServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      ('General Department of Taxation', 'Tax payments & declarations', Icons.account_balance_rounded),
      ('NSSF Contribution', 'National Social Security Fund', Icons.health_and_safety_outlined),
      ('Ministry of Public Works', 'Vehicle tax & driver license fees', Icons.directions_car_outlined),
      ('Passport & Civil Services', 'Ministry of Interior fee collection', Icons.badge_outlined),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Public Services')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return GlassCard(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const PaymentsScreen()),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AcledaColors.usdBlue.withValues(alpha: 0.18),
                  child: Icon(item.$3, color: AcledaColors.usdBlue),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(item.$2, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          );
        },
      ),
    );
  }
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('24/7 Customer Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const GlassCard(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(Icons.support_agent_rounded, size: 54, color: AcledaColors.gold),
                SizedBox(height: 10),
                Text('ACLEDA Bank Call Center (24/7)',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                SizedBox(height: 6),
                Text('023 994 444  •  015 999 233'),
                SizedBox(height: 4),
                Text('inquiry@acledabank.com.kh', style: TextStyle(color: AcledaColors.usdBlue)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final q in const [
            ('How to reset my PIN?', 'Go to Menu > Settings > Change 6-digit PIN or contact any branch.'),
            ('Is KHQR free to use?', 'Yes, scanning and receiving via KHQR has zero transaction fee.'),
            ('What are daily transfer limits?', 'Standard daily transfer limit is \$10,000 USD or 40,000,000 KHR.'),
          ]) ...[
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(q.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(q.$2, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
