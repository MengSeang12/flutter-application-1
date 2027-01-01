import 'package:flutter/material.dart';

import '../models/banking_models.dart';

/// Expressive 3D avatar mood/emotion variants for the center Hero bubble.
enum AvatarEmotion {
  wink('Thumbs Up', 'assets/images/user_avatar.jpg'),
  excited('Cheerful', 'assets/images/user_avatar_excited.jpg'),
  love('Warm Heart', 'assets/images/user_avatar_love.jpg');

  const AvatarEmotion(this.label, this.assetPath);
  final String label;
  final String assetPath;
}

/// Central reactive controller for ACLEDA Mobile banking state.
class AcledaController extends ChangeNotifier {
  AcledaController() {
    _seedInitialData();
  }

  ThemeMode _themeMode = ThemeMode.dark;
  bool _useSkyTheme = true;
  bool _ambientMotion = true;
  AvatarEmotion _avatarEmotion = AvatarEmotion.wink;
  bool _isKhmer = false;
  bool _hideBalances = false;
  bool _biometricEnabled = true;
  bool _notificationsEnabled = true;
  bool _isAuthenticated = true;

  String _userName = 'SOPANHA';
  String _fullName = 'Sopanha Sok';
  String _phoneNumber = '+855 12 889 456';
  final String _email = 'sopanha.sok@acledamail.com';
  final String _cifNumber = '000482195';
  String _pinCode = '123456';

  late List<BankAccount> _accounts;
  late List<BankTransaction> _transactions;
  late List<FavoriteRecipient> _favorites;
  late List<BankNotification> _notifications;
  late List<TermDeposit> _deposits;

  // Static reference catalogs
  static const List<ExchangeRateItem> exchangeRates = [
    ExchangeRateItem(code: 'USD', name: 'US Dollar', flag: '🇺🇸', buyKhr: 4010, sellKhr: 4035),
    ExchangeRateItem(code: 'THB', name: 'Thai Baht', flag: '🇹🇭', buyKhr: 116.5, sellKhr: 119.8),
    ExchangeRateItem(code: 'EUR', name: 'Euro', flag: '🇪🇺', buyKhr: 4320, sellKhr: 4410),
    ExchangeRateItem(code: 'VND', name: 'Vietnamese Dong', flag: '🇻🇳', buyKhr: 0.155, sellKhr: 0.165),
    ExchangeRateItem(code: 'JPY', name: 'Japanese Yen', flag: '🇯🇵', buyKhr: 26.1, sellKhr: 27.3),
    ExchangeRateItem(code: 'SGD', name: 'Singapore Dollar', flag: '🇸🇬', buyKhr: 2980, sellKhr: 3045),
  ];

  static const List<MarketProduct> marketProducts = [
    MarketProduct(
      id: 'm1',
      name: 'Kampot Organic Black Pepper',
      seller: 'Kampot Spice Co.',
      category: 'Gourmet',
      priceUsd: 14.50,
      rating: 4.9,
      description:
          'PGI-certified Kampot peppercorns harvested by family farms in southern Cambodia. Rich aroma and crisp heat.',
      icon: Icons.spa_rounded,
      accentColor: Color(0xFFE5B128),
    ),
    MarketProduct(
      id: 'm2',
      name: 'Handwoven Golden Silk Scarf',
      seller: 'Artisans Angkor',
      category: 'Craft',
      priceUsd: 38.00,
      rating: 4.8,
      description:
          'Authentic Khmer hol-dyed mulberry silk scarf crafted on traditional wooden looms in Siem Reap.',
      icon: Icons.checkroom_rounded,
      accentColor: Color(0xFFEC4899),
    ),
    MarketProduct(
      id: 'm3',
      name: 'Mondulkiri Arabica Roast',
      seller: 'Highland Beans KH',
      category: 'Coffee',
      priceUsd: 12.00,
      rating: 4.7,
      description:
          'Single-origin medium roast beans grown in volcanic soil at 800m elevation in Mondulkiri province.',
      icon: Icons.coffee_rounded,
      accentColor: Color(0xFF8B5CF6),
    ),
    MarketProduct(
      id: 'm4',
      name: 'Smart Bluetooth Earbuds Pro',
      seller: 'Phnom Penh Tech Hub',
      category: 'Electronics',
      priceUsd: 49.00,
      rating: 4.6,
      description:
          'Active noise cancellation, 30-hour USB-C charging case, and crystal-clear voice pickup.',
      icon: Icons.headphones_rounded,
      accentColor: Color(0xFF3B82F6),
    ),
    MarketProduct(
      id: 'm5',
      name: 'Natural Palm Sugar Jar Duo',
      seller: 'Kampong Speu Farm',
      category: 'Gourmet',
      priceUsd: 9.50,
      rating: 4.8,
      description:
          'Pure unrefined sugar palm nectar slow-cooked into velvety caramelised paste.',
      icon: Icons.eco_rounded,
      accentColor: Color(0xFF10B981),
    ),
    MarketProduct(
      id: 'm6',
      name: 'Khmer Heritage Ceramic Tea Set',
      seller: 'Banteay Pottery',
      category: 'Home',
      priceUsd: 42.00,
      rating: 4.9,
      description:
          'Hand-glazed celadon teapot and four cups inspired by Angkorian stoneware.',
      icon: Icons.local_cafe_rounded,
      accentColor: Color(0xFF0EA5E9),
    ),
  ];

  static const List<BranchLocation> branches = [
    BranchLocation(
      name: 'ACLEDA Headquarters',
      address: '#61, Preah Monivong Blvd, Sangkat Srah Chork, Phnom Penh',
      distance: '0.8 km',
      isAtm24h: true,
      services: 'Full Branch • 24/7 Cash-In ATM • VTM',
    ),
    BranchLocation(
      name: 'BKK1 Branch & Self-Banking',
      address: '#218, Preah Norodom Blvd, Boeung Keng Kang 1',
      distance: '1.6 km',
      isAtm24h: true,
      services: 'Branch • 24/7 ATM • Instant Card Issuance',
    ),
    BranchLocation(
      name: 'Toul Kork Branch',
      address: 'St. 289, Sangkat Boeung Kak 1, Khan Toul Kork',
      distance: '2.9 km',
      isAtm24h: true,
      services: 'Branch • 24/7 ATM • Business Desk',
    ),
    BranchLocation(
      name: 'AEON Mall Sen Sok ATM',
      address: 'Ground Floor, AEON Mall 2, Sen Sok, Phnom Penh',
      distance: '5.4 km',
      isAtm24h: true,
      services: '24/7 ATM • Cash Deposit Machine',
    ),
  ];

  void _seedInitialData() {
    final now = DateTime.now();
    // Matches the exact totals displayed in the screenshot:
    // 750,345,000 KHR and 15,000.56 USD across accounts
    _accounts = [
      BankAccount(
        id: 'acc_khr_1',
        title: 'Savings KHR',
        accountNumber: '0001-0294-8590-34',
        currency: CurrencyCode.khr,
        balance: 750345000,
        type: 'Savings Account',
        isPrimary: true,
      ),
      BankAccount(
        id: 'acc_usd_1',
        title: 'Savings USD',
        accountNumber: '0001-0294-8548-21',
        currency: CurrencyCode.usd,
        balance: 12550.56,
        type: 'Savings Account',
        isPrimary: true,
      ),
      BankAccount(
        id: 'acc_usd_2',
        title: 'Current USD',
        accountNumber: '0001-0311-7710-88',
        currency: CurrencyCode.usd,
        balance: 2450.00,
        type: 'Current Account',
      ),
    ];

    _transactions = [
      BankTransaction(
        id: 'TXN948210',
        title: 'Brown Coffee BKK1',
        subtitle: 'KHQR Payment',
        amount: 4.50,
        currency: CurrencyCode.usd,
        isCredit: false,
        date: now.subtract(const Duration(hours: 2)),
        kind: TransactionKind.qrPay,
        accountName: 'Savings USD •• 4821',
      ),
      BankTransaction(
        id: 'TXN948199',
        title: 'Dara Chan',
        subtitle: 'Incoming Transfer',
        amount: 250.00,
        currency: CurrencyCode.usd,
        isCredit: true,
        date: now.subtract(const Duration(hours: 7)),
        kind: TransactionKind.receive,
        accountName: 'Savings USD •• 4821',
      ),
      BankTransaction(
        id: 'TXN948155',
        title: 'EDC Electricity',
        subtitle: 'Utility Bill • Inv #88291',
        amount: 145000,
        currency: CurrencyCode.khr,
        isCredit: false,
        date: now.subtract(const Duration(days: 1, hours: 3)),
        kind: TransactionKind.payment,
        accountName: 'Savings KHR •• 9034',
      ),
      BankTransaction(
        id: 'TXN948102',
        title: 'Smart Axiata Top-up',
        subtitle: '010 889 456',
        amount: 5.00,
        currency: CurrencyCode.usd,
        isCredit: false,
        date: now.subtract(const Duration(days: 2)),
        kind: TransactionKind.topUp,
        accountName: 'Savings USD •• 4821',
      ),
      BankTransaction(
        id: 'TXN948040',
        title: 'Vannak Pich',
        subtitle: 'Bakong Transfer',
        amount: 1200000,
        currency: CurrencyCode.khr,
        isCredit: false,
        date: now.subtract(const Duration(days: 3)),
        kind: TransactionKind.transfer,
        accountName: 'Savings KHR •• 9034',
      ),
    ];

    _favorites = [
      const FavoriteRecipient(
        id: 'fav1',
        name: 'Dara Chan',
        bankName: 'ACLEDA Bank',
        accountNumber: '0001-0982-4412-10',
        currency: CurrencyCode.usd,
      ),
      const FavoriteRecipient(
        id: 'fav2',
        name: 'Vannak Pich',
        bankName: 'Bakong / ABA',
        accountNumber: '002-449-120',
        currency: CurrencyCode.khr,
      ),
      const FavoriteRecipient(
        id: 'fav3',
        name: 'Sreynoch Kem',
        bankName: 'ACLEDA Bank',
        accountNumber: '0001-0552-8871-04',
        currency: CurrencyCode.usd,
      ),
      const FavoriteRecipient(
        id: 'fav4',
        name: 'EDC Phnom Penh',
        bankName: 'Utility Biller',
        accountNumber: '88291044',
        currency: CurrencyCode.khr,
        category: 'Bill Payment',
      ),
    ];

    _notifications = [
      BankNotification(
        id: 'n1',
        title: 'Incoming Transfer +\$250.00',
        body: 'You received \$250.00 from Dara Chan into Savings USD •• 4821.',
        date: now.subtract(const Duration(hours: 7)),
        category: NotificationCategory.transaction,
      ),
      BankNotification(
        id: 'n2',
        title: 'Special Term Deposit Rate 6.25%',
        body: 'Earn up to 6.25% p.a. when opening a 12-month KHR Term Deposit on ACLEDA Mobile.',
        date: now.subtract(const Duration(days: 1)),
        category: NotificationCategory.promotion,
      ),
      BankNotification(
        id: 'n3',
        title: 'Security Login Notice',
        body: 'Your account was accessed with Face ID on your primary device.',
        date: now.subtract(const Duration(days: 2)),
        category: NotificationCategory.security,
        isRead: true,
      ),
    ];

    _deposits = [
      TermDeposit(
        id: 'TD-2041',
        title: '12-Month High Yield USD',
        principal: 5000,
        currency: CurrencyCode.usd,
        ratePercent: 5.50,
        months: 12,
        startDate: now.subtract(const Duration(days: 60)),
      ),
    ];
  }

  // Getters
  ThemeMode get themeMode => _themeMode;
  bool get useSkyTheme => _useSkyTheme;
  bool get ambientMotion => _ambientMotion;
  AvatarEmotion get avatarEmotion => _avatarEmotion;
  bool get isKhmer => _isKhmer;
  bool get hideBalances => _hideBalances;
  bool get biometricEnabled => _biometricEnabled;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get isAuthenticated => _isAuthenticated;

  String greetingForNow([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    if (_isKhmer) {
      if (hour < 12) return 'អរុណសួស្តី';
      if (hour < 17) return 'ទិវាសួស្តី';
      return 'សាយ័ណ្ហសួស្តី';
    }
    if (hour >= 5 && hour < 12) return 'Good Morning';
    if (hour >= 12 && hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String answerAssistantQuery(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) {
      return 'Ask me about your USD/KHR balances, exchange rates, transfers, KHQR, or Toanchet services.';
    }
    if (q.contains('balance') || q.contains('account') || q.contains('money')) {
      if (_hideBalances) {
        return 'Your balances are currently hidden for privacy. Tap the eye icon on the Balances page or in Settings to reveal them.';
      }
      return 'You have ${formatCurrency(totalUsdBalance, CurrencyCode.usd)} and ${formatKhrNumber(totalKhrBalance)} ៛ across ${_accounts.length} active accounts.';
    }
    if (q.contains('rate') || q.contains('exchange') || q.contains('usd') || q.contains('khr')) {
      final usd = exchangeRates.first;
      return 'Today\'s counter USD rate is Buy ${usd.buyKhr.toStringAsFixed(0)} ៛ / Sell ${usd.sellKhr.toStringAsFixed(0)} ៛ per \$1.';
    }
    if (q.contains('transfer') || q.contains('send')) {
      return 'You can send money free to ACLEDA accounts or via Bakong from the Transfer button on the Home ring.';
    }
    if (q.contains('qr') || q.contains('khqr') || q.contains('scan')) {
      return 'Tap the red KHQR icon at the top-right to display your My KHQR code or scan a merchant QR.';
    }
    if (q.contains('toanchet') || q.contains('market') || q.contains('shop')) {
      return 'Toanchet connects you to Cambodia Market (${marketProducts.length} featured local goods), KHQR payments, and CSX Trade.';
    }
    return 'Hi $_userName! I can check your balances (${_accounts.length} accounts), latest ${transactions.length} transactions, exchange rates, or guide you to Transfer, Pay-Me, Payment, or Toanchet.';
  }

  String get userName => _userName;
  String get fullName => _fullName;
  String get phoneNumber => _phoneNumber;
  String get email => _email;
  String get cifNumber => _cifNumber;
  String get pinCode => _pinCode;

  List<BankAccount> get accounts => List.unmodifiable(_accounts);
  List<BankTransaction> get transactions => List.unmodifiable(_transactions);
  List<FavoriteRecipient> get favorites => List.unmodifiable(_favorites);
  List<BankNotification> get notifications => List.unmodifiable(_notifications);
  List<TermDeposit> get deposits => List.unmodifiable(_deposits);

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  double get totalKhrBalance => _accounts
      .where((a) => a.currency == CurrencyCode.khr)
      .fold(0.0, (sum, a) => sum + a.balance);

  double get totalUsdBalance => _accounts
      .where((a) => a.currency == CurrencyCode.usd)
      .fold(0.0, (sum, a) => sum + a.balance);

  List<BankAccount> accountsFor(CurrencyCode currency) =>
      _accounts.where((a) => a.currency == currency).toList();

  // Preferences & Theme
  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setUseSkyTheme(bool value) {
    if (_useSkyTheme == value) return;
    _useSkyTheme = value;
    notifyListeners();
  }

  void setAmbientMotion(bool value) {
    if (_ambientMotion == value) return;
    _ambientMotion = value;
    notifyListeners();
  }

  void setAvatarEmotion(AvatarEmotion emotion) {
    if (_avatarEmotion == emotion) return;
    _avatarEmotion = emotion;
    notifyListeners();
  }

  void cycleAvatarEmotion() {
    const values = AvatarEmotion.values;
    _avatarEmotion = values[(_avatarEmotion.index + 1) % values.length];
    notifyListeners();
  }

  void setKhmer(bool khmer) {
    if (_isKhmer == khmer) return;
    _isKhmer = khmer;
    notifyListeners();
  }

  void toggleHideBalances() {
    _hideBalances = !_hideBalances;
    notifyListeners();
  }

  void setBiometricEnabled(bool value) {
    _biometricEnabled = value;
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void updateProfile({required String displayName, required String fullName, required String phone}) {
    if (displayName.trim().isNotEmpty) _userName = displayName.trim();
    if (fullName.trim().isNotEmpty) _fullName = fullName.trim();
    if (phone.trim().isNotEmpty) _phoneNumber = phone.trim();
    notifyListeners();
  }

  void updatePin(String newPin) {
    if (newPin.length == 6) {
      _pinCode = newPin;
      notifyListeners();
    }
  }

  // Auth
  bool loginWithPin(String pin) {
    if (pin == _pinCode) {
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  String? loginWithCredentials(String phoneOrEmail, String password) {
    if (phoneOrEmail.trim().isEmpty) return 'Enter your phone number or username.';
    if (password.length < 4) return 'Password must be at least 4 characters.';
    _isAuthenticated = true;
    notifyListeners();
    return null;
  }

  void quickDemoLogin() {
    _isAuthenticated = true;
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }

  // Banking operations
  String? performDebit({
    required String accountId,
    required double amount,
    required String title,
    required String subtitle,
    required TransactionKind kind,
    double fee = 0,
  }) {
    if (amount <= 0) return 'Enter an amount greater than 0.';
    final account = _accounts.firstWhere((a) => a.id == accountId);
    final totalDebit = amount + fee;
    if (totalDebit > account.balance) {
      return 'Insufficient balance in ${account.title} (${account.maskedNumber}).';
    }
    account.balance -= totalDebit;
    final now = DateTime.now();
    final txnId = 'TXN${(now.millisecondsSinceEpoch % 900000) + 100000}';

    _transactions.insert(
      0,
      BankTransaction(
        id: txnId,
        title: title,
        subtitle: subtitle,
        amount: amount,
        currency: account.currency,
        isCredit: false,
        date: now,
        kind: kind,
        accountName: '${account.title} ${account.maskedNumber}',
        fee: fee,
      ),
    );

    if (_notificationsEnabled) {
      _notifications.insert(
        0,
        BankNotification(
          id: 'n_${now.microsecondsSinceEpoch}',
          title: '$title (-${formatCurrency(amount, account.currency)})',
          body: '$subtitle completed from ${account.title} ${account.maskedNumber}. Ref: $txnId',
          date: now,
          category: NotificationCategory.transaction,
        ),
      );
    }

    notifyListeners();
    return null;
  }

  void receivePayment({
    required CurrencyCode currency,
    required double amount,
    required String fromName,
    String subtitle = 'Pay-Me Request Paid',
  }) {
    final account = _accounts.firstWhere((a) => a.currency == currency);
    account.balance += amount;
    final now = DateTime.now();
    final txnId = 'TXN${(now.millisecondsSinceEpoch % 900000) + 100000}';
    _transactions.insert(
      0,
      BankTransaction(
        id: txnId,
        title: fromName,
        subtitle: subtitle,
        amount: amount,
        currency: currency,
        isCredit: true,
        date: now,
        kind: TransactionKind.receive,
        accountName: '${account.title} ${account.maskedNumber}',
      ),
    );
    if (_notificationsEnabled) {
      _notifications.insert(
        0,
        BankNotification(
          id: 'n_${now.microsecondsSinceEpoch}',
          title: 'Payment Received +${formatCurrency(amount, currency)}',
          body: '$fromName paid your request into ${account.title} ${account.maskedNumber}.',
          date: now,
          category: NotificationCategory.transaction,
        ),
      );
    }
    notifyListeners();
  }

  String? openTermDeposit({
    required String accountId,
    required double amount,
    required int months,
    required double ratePercent,
  }) {
    final err = performDebit(
      accountId: accountId,
      amount: amount,
      title: 'Term Deposit ($months mo)',
      subtitle: 'Fixed Deposit @ ${ratePercent.toStringAsFixed(2)}% p.a.',
      kind: TransactionKind.deposit,
    );
    if (err != null) return err;

    final account = _accounts.firstWhere((a) => a.id == accountId);
    final now = DateTime.now();
    _deposits.insert(
      0,
      TermDeposit(
        id: 'TD-${(now.millisecondsSinceEpoch % 9000) + 1000}',
        title: '$months-Month ${account.currency == CurrencyCode.usd ? 'USD' : 'KHR'} Deposit',
        principal: amount,
        currency: account.currency,
        ratePercent: ratePercent,
        months: months,
        startDate: now,
      ),
    );
    notifyListeners();
    return null;
  }

  void addFavorite(FavoriteRecipient recipient) {
    _favorites.insert(0, recipient);
    notifyListeners();
  }

  void removeFavorite(String id) {
    _favorites.removeWhere((f) => f.id == id);
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1 && !_notifications[idx].isRead) {
      _notifications[idx].isRead = true;
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }
}

class AcledaScope extends InheritedNotifier<AcledaController> {
  const AcledaScope({
    super.key,
    required AcledaController controller,
    required super.child,
  }) : super(notifier: controller);

  static AcledaController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AcledaScope>()!.notifier!;

  static AcledaController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AcledaScope>()!.notifier!;
}
