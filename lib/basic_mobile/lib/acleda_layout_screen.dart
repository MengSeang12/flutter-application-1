import 'package:flutter/material.dart';
import 'package:flutter_application_1/basic_mobile/lib/main_menu_drawer.dart';

class AcledaLayoutScreen extends StatelessWidget {
  const AcledaLayoutScreen({super.key});

  static const Color navyDark = Color(0xFF1E3A63);
  static const Color navyDeep = Color(0xFF132644);
  static const Color gridLine = Color(0xFF2E4F7E);
  static const Color goldAccent = Color(0xFFE5B128);
  static const Color pageBg = Color(0xFFF3F4F8);

  void _openCustomRoute(BuildContext context, String title) {
    Widget? page;
    if (title == "Transfers") {
      page = const _TransferPage();
    } else if (title == "Scan QR") {
      page = const _ScanQrPage();
    } else if (title == "Mobile Top-up") {
      page = const _MobileTopUpPage();
    }

    if (page != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => page!));
    }
  }

  /// Handles a tap on an item in the main menu drawer.
  void _openMenuItem(BuildContext context, MainMenuItem item) {
    const customPages = {"Transfers", "Scan QR", "Mobile Top-up"};
    if (customPages.contains(item.title)) {
      _openCustomRoute(context, item.title);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ActionDetailPage(
          title: item.title,
          subtitle: item.subtitle,
          icon: item.icon,
        ),
      ),
    );
  }

  void _openActionSheet(
    BuildContext context, {
    required String title,
    required String subtitle,
    IconData icon = Icons.info_outline,
  }) {
    final bool hasCustomPage =
        title == "Transfers" || title == "Scan QR" || title == "Mobile Top-up";

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: navyDark,
                    foregroundColor: Colors.white,
                    child: Icon(icon),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: navyDark,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    if (hasCustomPage) {
                      _openCustomRoute(context, title);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => _ActionDetailPage(
                            title: title,
                            subtitle: subtitle,
                            icon: icon,
                          ),
                        ),
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: navyDark,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text("Open $title"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<_QuickAction> actions = [
      const _QuickAction(
        "Pay-Me",
        Icons.receipt_long_outlined,
        "Generate or view your personal payment request.",
      ),
      const _QuickAction(
        "Deposits",
        Icons.show_chart,
        "Open term deposits, savings plans, and interest rates.",
      ),
      const _QuickAction(
        "Transfers",
        Icons.swap_horiz,
        "Transfer funds between accounts or to other banks.",
      ),
      const _QuickAction(
        "Mobile Top-up",
        Icons.smartphone,
        "Buy prepaid credit or data packages instantly.",
      ),
      const _QuickAction(
        "Loans",
        Icons.volunteer_activism_outlined,
        "View active loans or apply for a new loan.",
      ),
      const _QuickAction(
        "Quick Cash",
        Icons.request_quote_outlined,
        "Send cash for fast pickup or instant withdrawal.",
      ),
      const _QuickAction(
        "Payments",
        Icons.description_outlined,
        "Pay utility bills, merchant invoices, and services.",
      ),
      const _QuickAction(
        "Scan QR",
        Icons.qr_code_scanner,
        "Scan KHQR / QR codes to pay merchants quickly.",
      ),
      const _QuickAction(
        "Accounts",
        Icons.account_balance_wallet_outlined,
        "Check balances, account numbers, and statements.",
      ),
    ];

    return Scaffold(
      backgroundColor: pageBg,
      drawer: MainMenuDrawer(
        onItemSelected: (item) => _openMenuItem(context, item),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: navyDark,
                child: Column(
                  children: [
                    _buildTopHeader(context),
                    _buildActionGrid(context, actions),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildFeatureCardsRow(context),
              const SizedBox(height: 16),
              _buildPromoBanner(context),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          Builder(
            builder: (scaffoldContext) => IconButton(
              tooltip: "Main Menu",
              onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
              icon: const Icon(Icons.menu, color: Colors.white, size: 26),
            ),
          ),
          const SizedBox(width: 2),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _openActionSheet(
              context,
              title: "ACLEDA Bank",
              subtitle: "Home dashboard & account overview.",
              icon: Icons.account_balance,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Row(
                    children: [
                      Text(
                        "អេស៊ីលីដា",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.flutter_dash, color: goldAccent, size: 26),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 2),
                    child: Text(
                      "ACLEDA BANK",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Stack(
            children: [
              IconButton(
                onPressed: () => _openActionSheet(
                  context,
                  title: "Notifications",
                  subtitle: "Recent transaction alerts and messages.",
                  icon: Icons.notifications_none,
                ),
                icon: const Icon(
                  Icons.notifications_none,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              Positioned(
                right: 11,
                top: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () => _openActionSheet(
              context,
              title: "My QR Code",
              subtitle: "Show your QR code to receive payments.",
              icon: Icons.qr_code_2,
            ),
            icon: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(
                Icons.qr_code_2,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionGrid(BuildContext context, List<_QuickAction> actions) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.92,
      ),
      itemBuilder: (context, index) {
        final item = actions[index];
        final int row = index ~/ 3;
        final int col = index % 3;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            splashColor: Colors.white.withValues(alpha: 0.14),
            highlightColor: Colors.white.withValues(alpha: 0.08),
            onTap: () => _openActionSheet(
              context,
              title: item.label,
              subtitle: item.description,
              icon: item.icon,
            ),
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: row == 0
                      ? const BorderSide(color: gridLine, width: 0.8)
                      : BorderSide.none,
                  right: col < 2
                      ? const BorderSide(color: gridLine, width: 0.8)
                      : BorderSide.none,
                  bottom: row < 2
                      ? const BorderSide(color: gridLine, width: 0.8)
                      : BorderSide.none,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.icon, color: Colors.white, size: 42),
                  const SizedBox(height: 12),
                  Text(
                    item.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureCardsRow(BuildContext context) {
    final cards = [
      _FeatureItem(
        title: "Cambodia Market",
        subtitle: "Order your preferred goods here",
        icon: Icons.storefront,
        leading: _assetOrFallback(
          assetPath: 'assets/images/market_shop.png',
          fallback: const Icon(Icons.storefront, color: Colors.orange, size: 36),
        ),
      ),
      _FeatureItem(
        title: "FAVORITES",
        subtitle: "Save recipient information for quick transaction.",
        icon: Icons.favorite_border,
        leading: const CircleAvatar(
          radius: 19,
          backgroundColor: navyDark,
          child: Icon(Icons.favorite_border, color: Colors.white, size: 19),
        ),
      ),
      _FeatureItem(
        title: "PROMOTIONS",
        subtitle: "More discounts & special offer from ACLEDA's partners.",
        icon: Icons.campaign_outlined,
        leading: const CircleAvatar(
          radius: 19,
          backgroundColor: navyDark,
          child: Icon(Icons.campaign_outlined, color: Colors.white, size: 19),
        ),
      ),
    ];

    return SizedBox(
      height: 156,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: cards.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final c = cards[index];
          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            elevation: 2,
            shadowColor: Colors.black.withValues(alpha: 0.12),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _openActionSheet(
                context,
                title: c.title,
                subtitle: c.subtitle,
                icon: c.icon,
              ),
              child: Container(
                width: 152,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    c.leading,
                    const SizedBox(height: 10),
                    Text(
                      c.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: navyDark,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        c.subtitle,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 11.5,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _assetOrFallback({
    required String assetPath,
    required Widget fallback,
  }) {
    return SizedBox(
      width: 38,
      height: 38,
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }

  Widget _buildPromoBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _openActionSheet(
            context,
            title: "Special Loan Offer",
            subtitle:
                "Get your loans for business expansion or other uses quickly.",
            icon: Icons.monetization_on_outlined,
          ),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [navyDeep, Color(0xFF1F4782), Color(0xFF2B5CA3)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Special Loan Offer !",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Get your loans for business expansion or other uses quickly.",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () => _openActionSheet(
                    context,
                    title: "Special Loan Offer",
                    subtitle:
                        "Get your loans for business expansion or other uses quickly.",
                    icon: Icons.monetization_on_outlined,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: goldAccent,
                    foregroundColor: navyDeep,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                  ),
                  child: const Text(
                    "Click Here",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TransferPage extends StatefulWidget {
  const _TransferPage();

  @override
  State<_TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<_TransferPage> {
  final TextEditingController _toAccountController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String _fromAccount = "Savings USD •• 4821";
  String _currency = "USD";

  @override
  void dispose() {
    _toAccountController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submitTransfer() {
    final toAcc = _toAccountController.text.trim();
    final amt = _amountController.text.trim();

    if (toAcc.isEmpty || amt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a destination account and amount.")),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Transfer Summary"),
        content: Text(
          "From: $_fromAccount\nTo: $toAcc\nAmount: $amt $_currency\nRemark: ${_noteController.text.trim().isEmpty ? '-' : _noteController.text.trim()}",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Transferred $amt $_currency to $toAcc.")),
              );
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Transfers"),
        backgroundColor: AcledaLayoutScreen.navyDark,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            value: _fromAccount,
            decoration: const InputDecoration(
              labelText: "From Account",
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: "Savings USD •• 4821", child: Text("Savings USD •• 4821")),
              DropdownMenuItem(value: "Savings KHR •• 9034", child: Text("Savings KHR •• 9034")),
            ],
            onChanged: (val) => setState(() => _fromAccount = val ?? _fromAccount),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _toAccountController,
            decoration: const InputDecoration(
              labelText: "To Account Number",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: "Amount",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _currency,
                  decoration: const InputDecoration(
                    labelText: "Currency",
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: "USD", child: Text("USD")),
                    DropdownMenuItem(value: "KHR", child: Text("KHR")),
                  ],
                  onChanged: (val) => setState(() => _currency = val ?? "USD"),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              labelText: "Remark (Optional)",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _submitTransfer,
            style: FilledButton.styleFrom(
              backgroundColor: AcledaLayoutScreen.navyDark,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text("Continue"),
          ),
        ],
      ),
    );
  }
}

class _ScanQrPage extends StatefulWidget {
  const _ScanQrPage();

  @override
  State<_ScanQrPage> createState() => _ScanQrPageState();
}

class _ScanQrPageState extends State<_ScanQrPage> {
  String _scannedResult = "Align a KHQR or QR code inside the frame";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Scan QR"),
        backgroundColor: AcledaLayoutScreen.navyDark,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AcledaLayoutScreen.goldAccent, width: 3),
              ),
              child: const Icon(
                Icons.qr_code_scanner,
                color: Colors.white,
                size: 96,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _scannedResult,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                setState(() {
                  _scannedResult = "Merchant: Phnom Penh Coffee • Amount: \$3.50 USD";
                });
              },
              style: FilledButton.styleFrom(
                backgroundColor: AcledaLayoutScreen.goldAccent,
                foregroundColor: AcledaLayoutScreen.navyDeep,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              icon: const Icon(Icons.qr_code),
              label: const Text(
                "Simulate KHQR Scan",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileTopUpPage extends StatefulWidget {
  const _MobileTopUpPage();

  @override
  State<_MobileTopUpPage> createState() => _MobileTopUpPageState();
}

class _MobileTopUpPageState extends State<_MobileTopUpPage> {
  final TextEditingController _phoneController = TextEditingController();
  String _operator = "Smart";
  double _selectedAmount = 5.0;
  final List<double> _amounts = [1.0, 2.0, 5.0, 10.0, 20.0];

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mobile Top-up"),
        backgroundColor: AcledaLayoutScreen.navyDark,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Select Operator",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: ["Smart", "Cellcard", "Metfone"].map((op) {
              final selected = _operator == op;
              return ChoiceChip(
                label: Text(op),
                selected: selected,
                onSelected: (_) => setState(() => _operator = op),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: "Phone Number",
              hintText: "010 123 456",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Select Amount (USD)",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: _amounts.map((amt) {
              final selected = _selectedAmount == amt;
              return ChoiceChip(
                label: Text("\$${amt.toStringAsFixed(0)}"),
                selected: selected,
                onSelected: (_) => setState(() => _selectedAmount = amt),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              final phone = _phoneController.text.trim();
              if (phone.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please enter a phone number.")),
                );
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "Top-up \$${_selectedAmount.toStringAsFixed(2)} ($_operator) sent to $phone.",
                  ),
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: AcledaLayoutScreen.navyDark,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text("Top Up \$${_selectedAmount.toStringAsFixed(2)}"),
          ),
        ],
      ),
    );
  }
}

class _ActionDetailPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _ActionDetailPage({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AcledaLayoutScreen.navyDark,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AcledaLayoutScreen.navyDark,
                foregroundColor: Colors.white,
                child: Icon(icon, size: 36),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AcledaLayoutScreen.navyDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.grey[700]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction {
  final String label;
  final IconData icon;
  final String description;
  const _QuickAction(this.label, this.icon, this.description);
}

class _FeatureItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget leading;
  const _FeatureItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.leading,
  });
}