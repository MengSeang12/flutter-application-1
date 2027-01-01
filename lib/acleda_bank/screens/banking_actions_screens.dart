import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/banking_models.dart';
import '../state/acleda_controller.dart';
import '../theme/acleda_theme.dart';
import '../widgets/acleda_painters.dart';

void _showBankSnack(BuildContext context, String msg, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AcledaColors.khqrRed : null,
      ),
    );
}

Future<void> showSuccessReceiptDialog(
  BuildContext context, {
  required String title,
  required String amountText,
  required String recipient,
  required String subtitle,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: isDark ? const Color(0xFF0C1E42) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      icon: const Icon(Icons.check_circle_rounded, color: AcledaColors.success, size: 56),
      title: Text(title, textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            amountText,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: isDark ? AcledaColors.gold : AcledaColors.lightNavy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            recipient,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white70 : Colors.grey[600],
            ),
          ),
        ],
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Done'),
          ),
        ),
      ],
    ),
  );
}

// ============================================================================
// 1. TRANSFERS SCREEN
// ============================================================================
class TransfersScreen extends StatefulWidget {
  const TransfersScreen({
    super.key,
    this.initialRecipientName,
    this.initialRecipientAccount,
    this.initialCurrency,
  });

  final String? initialRecipientName;
  final String? initialRecipientAccount;
  final CurrencyCode? initialCurrency;

  @override
  State<TransfersScreen> createState() => _TransfersScreenState();
}

class _TransfersScreenState extends State<TransfersScreen> {
  final _toAccountCtrl = TextEditingController();
  final _toNameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _remarkCtrl = TextEditingController();

  String _transferType = 'ACLEDA Account';
  String? _selectedAccountId;
  bool _saveFavorite = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialRecipientAccount != null) {
      _toAccountCtrl.text = widget.initialRecipientAccount!;
    }
    if (widget.initialRecipientName != null) {
      _toNameCtrl.text = widget.initialRecipientName!;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final accounts = AcledaScope.read(context).accounts;
    if (_selectedAccountId == null && accounts.isNotEmpty) {
      if (widget.initialCurrency != null) {
        final match = accounts.where((a) => a.currency == widget.initialCurrency);
        _selectedAccountId = match.isNotEmpty ? match.first.id : accounts.first.id;
      } else {
        _selectedAccountId = accounts.firstWhere((a) => a.currency == CurrencyCode.usd).id;
      }
    }
  }

  @override
  void dispose() {
    _toAccountCtrl.dispose();
    _toNameCtrl.dispose();
    _amountCtrl.dispose();
    _remarkCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final app = AcledaScope.read(context);
    final account = app.accounts.firstWhere((a) => a.id == _selectedAccountId);
    final toAcc = _toAccountCtrl.text.trim();
    final toName = _toNameCtrl.text.trim().isEmpty ? 'Account $toAcc' : _toNameCtrl.text.trim();
    final amount = double.tryParse(_amountCtrl.text.trim().replaceAll(',', '')) ?? 0;

    if (toAcc.isEmpty || amount <= 0) {
      _showBankSnack(context, 'Enter a valid destination account and amount.', isError: true);
      return;
    }

    final fee = _transferType == 'Local Bank (Bakong)'
        ? (account.currency == CurrencyCode.usd ? 0.50 : 2000.0)
        : 0.0;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Transfer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SummaryRow('From', '${account.title} ${account.maskedNumber}'),
            _SummaryRow('To', '$toName ($toAcc)'),
            _SummaryRow('Channel', _transferType),
            _SummaryRow('Amount', formatCurrency(amount, account.currency)),
            _SummaryRow('Fee', fee == 0 ? 'Free' : formatCurrency(fee, account.currency)),
            if (_remarkCtrl.text.trim().isNotEmpty)
              _SummaryRow('Remark', _remarkCtrl.text.trim()),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final error = app.performDebit(
      accountId: account.id,
      amount: amount,
      fee: fee,
      title: toName,
      subtitle: '$_transferType • $toAcc',
      kind: TransactionKind.transfer,
    );

    if (error != null) {
      _showBankSnack(context, error, isError: true);
      return;
    }

    if (_saveFavorite) {
      app.addFavorite(
        FavoriteRecipient(
          id: 'fav_${DateTime.now().millisecondsSinceEpoch}',
          name: toName,
          bankName: _transferType,
          accountNumber: toAcc,
          currency: account.currency,
        ),
      );
    }

    await showSuccessReceiptDialog(
      context,
      title: 'Transfer Successful',
      amountText: formatCurrency(amount, account.currency),
      recipient: 'To $toName',
      subtitle: 'Account: $toAcc',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final selectedAccount = app.accounts.firstWhere((a) => a.id == _selectedAccountId);

    return Scaffold(
      appBar: AppBar(title: const Text('Transfers')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['ACLEDA Account', 'Own Account', 'Local Bank (Bakong)'].map((t) {
              return ChoiceChip(
                label: Text(t),
                selected: _transferType == t,
                onSelected: (_) => setState(() => _transferType = t),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          if (app.favorites.isNotEmpty) ...[
            const Text('Quick Favorites', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: app.favorites.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final fav = app.favorites[index];
                  return ActionChip(
                    avatar: CircleAvatar(
                      backgroundColor: AcledaColors.gold,
                      child: Text(
                        fav.initials,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AcledaColors.navyDeep,
                        ),
                      ),
                    ),
                    label: Text(fav.name),
                    onPressed: () {
                      setState(() {
                        _toNameCtrl.text = fav.name;
                        _toAccountCtrl.text = fav.accountNumber;
                        final matchingAcc = app.accounts.where((a) => a.currency == fav.currency);
                        if (matchingAcc.isNotEmpty) _selectedAccountId = matchingAcc.first.id;
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
          DropdownButtonFormField<String>(
            key: ValueKey(_selectedAccountId),
            initialValue: _selectedAccountId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'From Account'),
            items: app.accounts
                .map(
                  (a) => DropdownMenuItem(
                    value: a.id,
                    child: Text(
                      '${a.title} ${a.maskedNumber} (${formatCurrency(a.balance, a.currency)})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (val) => setState(() => _selectedAccountId = val),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _toAccountCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Destination Account Number',
              hintText: '0001-XXXX-XXXX-XX',
              prefixIcon: Icon(Icons.account_balance_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _toNameCtrl,
            decoration: const InputDecoration(
              labelText: 'Recipient Name (Optional)',
              hintText: 'e.g. Dara Chan',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount (${selectedAccount.currency == CurrencyCode.usd ? 'USD' : 'KHR'})',
              prefixIcon: const Icon(Icons.payments_outlined),
              suffixText: selectedAccount.currency == CurrencyCode.usd ? 'USD' : 'KHR',
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _remarkCtrl,
            decoration: const InputDecoration(
              labelText: 'Remark (Optional)',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Save to Favorites'),
            value: _saveFavorite,
            onChanged: (v) => setState(() => _saveFavorite = v ?? false),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _submit,
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 2. SCAN QR & MY KHQR SCREENS
// ============================================================================
class ScanQrScreen extends StatefulWidget {
  const ScanQrScreen({super.key});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {
  String _selectedAccountId = 'acc_usd_1';
  bool _flashOn = false;

  static const _sampleMerchants = [
    ('Brown Coffee & Bakery', 'KHQR • BKK1 Branch', 4.75, CurrencyCode.usd),
    ('Aeon Mall Supermarket', 'KHQR • Sen Sok', 26.40, CurrencyCode.usd),
    ('Phnom Penh Noodle House', 'KHQR • Local Merchant', 32000.0, CurrencyCode.khr),
  ];

  Future<void> _payMerchant(String merchant, String sub, double amount, CurrencyCode currency) async {
    final app = AcledaScope.read(context);
    final accs = app.accountsFor(currency);
    final account = accs.first;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('KHQR Payment Detected'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SummaryRow('Merchant', merchant),
            _SummaryRow('Detail', sub),
            _SummaryRow('Amount', formatCurrency(amount, currency)),
            _SummaryRow('Pay From', '${account.title} ${account.maskedNumber}'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Pay Now'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final err = app.performDebit(
      accountId: account.id,
      amount: amount,
      title: merchant,
      subtitle: sub,
      kind: TransactionKind.qrPay,
    );
    if (err != null) {
      _showBankSnack(context, err, isError: true);
      return;
    }

    await showSuccessReceiptDialog(
      context,
      title: 'KHQR Paid',
      amountText: formatCurrency(amount, currency),
      recipient: merchant,
      subtitle: sub,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF040A17),
      appBar: AppBar(
        title: const Text('Scan KHQR'),
        backgroundColor: const Color(0xFF040A17),
        actions: [
          IconButton(
            tooltip: 'My KHQR',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const MyKhqrScreen()),
            ),
            icon: const Icon(Icons.qr_code_2_rounded),
          ),
          IconButton(
            tooltip: 'Flashlight',
            onPressed: () => setState(() => _flashOn = !_flashOn),
            icon: Icon(_flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AcledaColors.gold, width: 2.5),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.qr_code_scanner_rounded,
                    size: 112,
                    color: _flashOn
                        ? AcledaColors.goldBright
                        : Colors.white.withValues(alpha: 0.8),
                  ),
                  Positioned(
                    bottom: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AcledaColors.khqrRed,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'KHQR',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Align a KHQR or ACLEDA QR inside the frame to pay instantly.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<String>(
            initialValue: _selectedAccountId,
            isExpanded: true,
            dropdownColor: const Color(0xFF0C1E42),
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Default Payment Account',
              labelStyle: TextStyle(color: Colors.white70),
            ),
            items: app.accounts
                .map(
                  (a) => DropdownMenuItem(
                    value: a.id,
                    child: Text('${a.title} ${a.maskedNumber}'),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedAccountId = v);
            },
          ),
          const SizedBox(height: 24),
          const Text(
            'Simulate Merchant KHQR Scan',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 10),
          for (final m in _sampleMerchants) ...[
            GlassCard(
              onTap: () => _payMerchant(m.$1, m.$2, m.$3, m.$4),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AcledaColors.khqrRed,
                    child: Icon(Icons.store_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.$1,
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w700)),
                        Text(m.$2,
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  Text(
                    formatCurrency(m.$3, m.$4),
                    style: const TextStyle(
                      color: AcledaColors.gold,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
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

class MyKhqrScreen extends StatefulWidget {
  const MyKhqrScreen({super.key});

  @override
  State<MyKhqrScreen> createState() => _MyKhqrScreenState();
}

class _MyKhqrScreenState extends State<MyKhqrScreen> {
  CurrencyCode _currency = CurrencyCode.usd;
  double? _requestedAmount;

  Future<void> _setAmount() async {
    final ctrl = TextEditingController(
      text: _requestedAmount?.toString() ?? '',
    );
    final res = await showDialog<double?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Receive Amount'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Amount (${_currency == CurrencyCode.usd ? 'USD' : 'KHR'})',
            hintText: 'Leave blank for any amount',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, double.tryParse(ctrl.text.trim())),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (mounted) setState(() => _requestedAmount = (res != null && res > 0) ? res : null);
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final acc = app.accountsFor(_currency).first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My KHQR'),
        actions: [
          IconButton(
            tooltip: 'Scan KHQR',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const ScanQrScreen()),
            ),
            icon: const Icon(Icons.qr_code_scanner_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<CurrencyCode>(
            segments: const [
              ButtonSegment(value: CurrencyCode.usd, label: Text('USD Account')),
              ButtonSegment(value: CurrencyCode.khr, label: Text('KHR Account')),
            ],
            selected: {_currency},
            onSelectionChanged: (s) => setState(() {
              _currency = s.first;
              _requestedAmount = null;
            }),
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: const BoxDecoration(
                    color: AcledaColors.khqrRed,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: const Center(
                    child: Text(
                      'KHQR',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        app.fullName.toUpperCase(),
                        style: const TextStyle(
                          color: AcledaColors.navyDeep,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        acc.accountNumber,
                        style: TextStyle(color: Colors.grey[700], fontSize: 13),
                      ),
                      if (_requestedAmount != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          formatCurrency(_requestedAmount!, _currency),
                          style: const TextStyle(
                            color: AcledaColors.navyRoyal,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      KhqrMatrixWidget(
                        data: 'ACLEDA:${acc.accountNumber}:${_requestedAmount ?? 0}',
                        size: 200,
                        centerCurrencyLabel: _currency == CurrencyCode.usd ? '\$' : '៛',
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Scan with ACLEDA Mobile or any Bakong banking app',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _setAmount,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Set Amount'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: acc.accountNumber));
                    _showBankSnack(context, 'Account number copied & KHQR ready to share.');
                  },
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Share QR'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 3. MOBILE TOP-UP SCREEN
// ============================================================================
class MobileTopUpScreen extends StatefulWidget {
  const MobileTopUpScreen({super.key});

  @override
  State<MobileTopUpScreen> createState() => _MobileTopUpScreenState();
}

class _MobileTopUpScreenState extends State<MobileTopUpScreen> {
  final _phoneCtrl = TextEditingController(text: '010 889 456');
  String _operator = 'Smart';
  double _amount = 5.0;
  String? _accountId;

  static const _operators = ['Smart', 'Cellcard', 'Metfone', 'Seatel'];
  static const _amounts = [1.0, 2.0, 5.0, 10.0, 20.0, 50.0];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _accountId ??= AcledaScope.read(context)
        .accountsFor(CurrencyCode.usd)
        .first
        .id;
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty) {
      _showBankSnack(context, 'Please enter a phone number.', isError: true);
      return;
    }
    final app = AcledaScope.read(context);
    final err = app.performDebit(
      accountId: _accountId!,
      amount: _amount,
      title: '$_operator Top-up',
      subtitle: phone,
      kind: TransactionKind.topUp,
    );
    if (err != null) {
      _showBankSnack(context, err, isError: true);
      return;
    }
    await showSuccessReceiptDialog(
      context,
      title: 'Top-up Completed',
      amountText: formatCurrency(_amount, CurrencyCode.usd),
      recipient: '$_operator • $phone',
      subtitle: 'Instant prepaid balance credited',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final usdAccounts = app.accountsFor(CurrencyCode.usd);

    return Scaffold(
      appBar: AppBar(title: const Text('Mobile Top-up')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Select Operator', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: _operators.map((op) {
              return ChoiceChip(
                label: Text(op),
                selected: _operator == op,
                onSelected: (_) => setState(() => _operator = op),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: '012 345 678',
              prefixIcon: Icon(Icons.smartphone_rounded),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _accountId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Pay From'),
            items: usdAccounts
                .map((a) => DropdownMenuItem(
                      value: a.id,
                      child: Text('${a.title} ${a.maskedNumber} (${formatCurrency(a.balance, a.currency)})'),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _accountId = v),
          ),
          const SizedBox(height: 18),
          const Text('Select Amount (USD)', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _amounts.map((amt) {
              return ChoiceChip(
                label: Text('\$${amt.toStringAsFixed(0)}'),
                selected: _amount == amt,
                onSelected: (_) => setState(() => _amount = amt),
              );
            }).toList(),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _submit,
            child: Text('Top Up ${formatCurrency(_amount, CurrencyCode.usd)}'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 4. BILL PAYMENTS SCREEN
// ============================================================================
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final _billIdCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _biller = 'EDC Electricity';
  String? _accountId;

  static const _billers = [
    ('EDC Electricity', Icons.bolt_rounded),
    ('PPWSA Water', Icons.water_drop_outlined),
    ('Ezecom Fiber', Icons.wifi_rounded),
    ('University Tuition', Icons.school_outlined),
    ('Prudential Insurance', Icons.health_and_safety_outlined),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _accountId ??= AcledaScope.read(context).accounts.first.id;
  }

  @override
  void dispose() {
    _billIdCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final billId = _billIdCtrl.text.trim();
    final amount = double.tryParse(_amountCtrl.text.trim().replaceAll(',', '')) ?? 0;
    if (billId.isEmpty || amount <= 0) {
      _showBankSnack(context, 'Enter bill/invoice number and valid amount.', isError: true);
      return;
    }

    final app = AcledaScope.read(context);
    final acc = app.accounts.firstWhere((a) => a.id == _accountId);
    final err = app.performDebit(
      accountId: acc.id,
      amount: amount,
      title: _biller,
      subtitle: 'Bill ID #$billId',
      kind: TransactionKind.payment,
    );
    if (err != null) {
      _showBankSnack(context, err, isError: true);
      return;
    }
    await showSuccessReceiptDialog(
      context,
      title: 'Bill Paid',
      amountText: formatCurrency(amount, acc.currency),
      recipient: _biller,
      subtitle: 'Invoice #$billId settled',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final acc = app.accounts.firstWhere((a) => a.id == _accountId);

    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Select Biller', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _billers.map((b) {
              return ChoiceChip(
                avatar: Icon(b.$2, size: 18),
                label: Text(b.$1),
                selected: _biller == b.$1,
                onSelected: (_) => setState(() => _biller = b.$1),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _accountId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Pay From'),
            items: app.accounts
                .map((a) => DropdownMenuItem(
                      value: a.id,
                      child: Text('${a.title} ${a.maskedNumber} (${formatCurrency(a.balance, a.currency)})'),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _accountId = v),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _billIdCtrl,
            decoration: const InputDecoration(
              labelText: 'Consumer / Invoice ID',
              hintText: 'e.g. 88291044',
              prefixIcon: Icon(Icons.confirmation_number_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount (${acc.currency == CurrencyCode.usd ? 'USD' : 'KHR'})',
              prefixIcon: const Icon(Icons.payments_outlined),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _pay, child: const Text('Pay Bill')),
        ],
      ),
    );
  }
}

// ============================================================================
// 5. PAY-ME & QUICK CASH SCREENS
// ============================================================================
class PayMeScreen extends StatefulWidget {
  const PayMeScreen({super.key});

  @override
  State<PayMeScreen> createState() => _PayMeScreenState();
}

class _PayMeScreenState extends State<PayMeScreen> {
  final _amountCtrl = TextEditingController(text: '25.00');
  final _noteCtrl = TextEditingController(text: 'Lunch split');
  CurrencyCode _currency = CurrencyCode.usd;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Pay-Me')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<CurrencyCode>(
            segments: const [
              ButtonSegment(value: CurrencyCode.usd, label: Text('USD')),
              ButtonSegment(value: CurrencyCode.khr, label: Text('KHR')),
            ],
            selected: {_currency},
            onSelectionChanged: (s) => setState(() => _currency = s.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Request Amount (${_currency == CurrencyCode.usd ? 'USD' : 'KHR'})',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            decoration: const InputDecoration(labelText: 'Note'),
          ),
          const SizedBox(height: 20),
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  'Request from ${app.fullName}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 12),
                KhqrMatrixWidget(
                  data: 'PAYME:${app.cifNumber}:$amount:${_currency.name}',
                  size: 170,
                  centerCurrencyLabel: _currency == CurrencyCode.usd ? '\$' : '៛',
                ),
                const SizedBox(height: 12),
                Text(
                  amount > 0 ? formatCurrency(amount, _currency) : 'Any Amount',
                  style: const TextStyle(
                    color: AcledaColors.gold,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: amount <= 0
                ? null
                : () async {
                    app.receivePayment(
                      currency: _currency,
                      amount: amount,
                      fromName: 'Incoming Pay-Me Link',
                      subtitle: _noteCtrl.text.trim().isEmpty
                          ? 'Pay-Me Request Paid'
                          : _noteCtrl.text.trim(),
                    );
                    await showSuccessReceiptDialog(
                      context,
                      title: 'Payment Received',
                      amountText: '+${formatCurrency(amount, _currency)}',
                      recipient: 'Credited to your primary account',
                      subtitle: 'Pay-Me request completed',
                    );
                  },
            icon: const Icon(Icons.download_done_rounded),
            label: const Text('Simulate Incoming Payment'),
          ),
        ],
      ),
    );
  }
}

class QuickCashScreen extends StatefulWidget {
  const QuickCashScreen({super.key});

  @override
  State<QuickCashScreen> createState() => _QuickCashScreenState();
}

class _QuickCashScreenState extends State<QuickCashScreen> {
  String? _accountId;
  double _amount = 50;
  String? _generatedCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _accountId ??= AcledaScope.read(context).accountsFor(CurrencyCode.usd).first.id;
  }

  void _generate() {
    final app = AcledaScope.read(context);
    final err = app.performDebit(
      accountId: _accountId!,
      amount: _amount,
      title: 'Quick Cash ATM Code',
      subtitle: 'Cardless ATM Withdrawal',
      kind: TransactionKind.transfer,
    );
    if (err != null) {
      _showBankSnack(context, err, isError: true);
      return;
    }
    final rnd = math.Random();
    final code = List.generate(6, (_) => rnd.nextInt(10)).join();
    setState(() => _generatedCode = code);
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final usdAccounts = app.accountsFor(CurrencyCode.usd);

    return Scaffold(
      appBar: AppBar(title: const Text('Quick Cash')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Withdraw cash at any ACLEDA ATM without a physical card using a one-time 6-digit code.',
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _accountId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Source Account'),
            items: usdAccounts
                .map((a) => DropdownMenuItem(
                      value: a.id,
                      child: Text('${a.title} ${a.maskedNumber} (${formatCurrency(a.balance, a.currency)})'),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _accountId = v),
          ),
          const SizedBox(height: 16),
          const Text('Cash Amount (USD)', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: [20.0, 50.0, 100.0, 200.0, 500.0].map((a) {
              return ChoiceChip(
                label: Text('\$${a.toInt()}'),
                selected: _amount == a,
                onSelected: (_) => setState(() => _amount = a),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _generate,
            child: Text('Generate Code for \$${_amount.toInt()}'),
          ),
          if (_generatedCode != null) ...[
            const SizedBox(height: 24),
            GlassCard(
              padding: const EdgeInsets.all(20),
              borderColor: AcledaColors.gold,
              child: Column(
                children: [
                  const Text('ONE-TIME ATM CASH CODE',
                      style: TextStyle(fontSize: 12, letterSpacing: 1.4)),
                  const SizedBox(height: 8),
                  Text(
                    '${_generatedCode!.substring(0, 3)} ${_generatedCode!.substring(3)}',
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: AcledaColors.gold,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text('Valid for 30 minutes at any ACLEDA ATM'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
