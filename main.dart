import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BusinessBuddyApp());
}

const _blue = Color(0xFF5265F5);
const _purple = Color(0xFF8A5CF6);
const _ink = Color(0xFF1E2340);
const _muted = Color(0xFF8186A0);
const _canvas = Color(0xFFF7F8FC);

class BusinessBuddyApp extends StatefulWidget {
  const BusinessBuddyApp({super.key});

  @override
  State<BusinessBuddyApp> createState() => _BusinessBuddyAppState();
}

class _BusinessBuddyAppState extends State<BusinessBuddyApp> {
  late final Future<void> _ready;
  final _data = BusinessData();

  @override
  void initState() {
    super.initState();
    _ready = _data.load();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Business Buddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _canvas,
        colorScheme: ColorScheme.fromSeed(seedColor: _blue),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: _canvas,
          foregroundColor: _ink,
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7F8FC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE9EAF2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _blue, width: 1.5),
          ),
        ),
      ),
      home: FutureBuilder<void>(
        future: _ready,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _StartupError(message: snapshot.error.toString());
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator(color: _blue)),
            );
          }
          return _data.signedIn
              ? BusinessHome(data: _data, onLogout: _logout)
              : LoginPage(onLogin: _login);
        },
      ),
    );
  }

  Future<void> _login(String email, String password) async {
    if (email.trim().toLowerCase() != 'hello@businessbuddy.app' ||
        password != 'buddy123') {
      throw const FormatException('That email or password did not match.');
    }
    _data.signedIn = true;
    await _data.save();
    if (mounted) setState(() {});
  }

  Future<void> _logout() async {
    _data.signedIn = false;
    await _data.save();
    if (mounted) setState(() {});
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 44, color: _blue),
                const SizedBox(height: 12),
                const Text('Could not load your local business data',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );
}

class BusinessData extends ChangeNotifier {
  static const _storageKey = 'business_buddy_data_v1';
  late SharedPreferences _preferences;
  bool signedIn = false;
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> sales = [];
  List<Map<String, dynamic>> expenses = [];
  List<Map<String, dynamic>> customers = [];
  List<Map<String, dynamic>> notifications = [];

  Future<void> load() async {
    _preferences = await SharedPreferences.getInstance();
    final raw = _preferences.getString(_storageKey);
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      signedIn = decoded['signedIn'] == true;
      products = _decodeList(decoded['products']);
      sales = _decodeList(decoded['sales']);
      expenses = _decodeList(decoded['expenses']);
      customers = _decodeList(decoded['customers']);
      notifications = _decodeList(decoded['notifications']);
      return;
    }
    _seed();
    await save();
  }

  List<Map<String, dynamic>> _decodeList(dynamic value) {
    if (value is! List) return [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  void _seed() {
    final now = DateTime.now();
    products = [
      {'id': 'p1', 'name': 'Everyday Tote', 'category': 'Accessories', 'price': 28.0, 'stock': 24},
      {'id': 'p2', 'name': 'Ceramic Coffee Mug', 'category': 'Home & Living', 'price': 18.5, 'stock': 8},
      {'id': 'p3', 'name': 'Studio Notebook', 'category': 'Stationery', 'price': 12.0, 'stock': 42},
      {'id': 'p4', 'name': 'Weekend Candle', 'category': 'Home & Living', 'price': 24.0, 'stock': 3},
    ];
    customers = [
      {'id': 'c1', 'name': 'Olivia Chen', 'phone': '+1 555 010 201', 'email': 'olivia@example.com'},
      {'id': 'c2', 'name': 'Noah Williams', 'phone': '+1 555 010 302', 'email': 'noah@example.com'},
      {'id': 'c3', 'name': 'Ava Patel', 'phone': '+1 555 010 403', 'email': 'ava@example.com'},
    ];
    sales = List.generate(7, (index) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - index));
      final amount = [86.0, 42.0, 128.0, 64.0, 156.0, 92.0, 118.0][index];
      return {
        'id': 's$index',
        'customerId': customers[index % customers.length]['id'],
        'customer': customers[index % customers.length]['name'],
        'productId': products[index % products.length]['id'],
        'product': products[index % products.length]['name'],
        'quantity': 1,
        'total': amount,
        'date': day.toIso8601String(),
        'status': index == 2 ? 'Due' : 'Paid',
      };
    });
    expenses = [
      {'id': 'e1', 'title': 'Packaging supplies', 'category': 'Supplies', 'amount': 86.0, 'date': now.subtract(const Duration(days: 1)).toIso8601String()},
      {'id': 'e2', 'title': 'Studio rent', 'category': 'Rent', 'amount': 320.0, 'date': now.subtract(const Duration(days: 4)).toIso8601String()},
    ];
    notifications = [
      {'id': 'n1', 'title': 'Welcome to Business Buddy', 'body': 'Your workspace is ready. Add a sale to get started.', 'date': now.toIso8601String(), 'read': false},
      {'id': 'n2', 'title': 'Stock running low', 'body': 'Weekend Candle has only 3 units left.', 'date': now.toIso8601String(), 'read': false},
    ];
  }

  Future<void> save() async {
    final stored = await _preferences.setString(
      _storageKey,
      jsonEncode({
        'signedIn': signedIn,
        'products': products,
        'sales': sales,
        'expenses': expenses,
        'customers': customers,
        'notifications': notifications,
      }),
    );
    if (!stored) {
      throw StateError('The device did not save Business Buddy data.');
    }
    notifyListeners();
  }

  double get revenue => sales.fold(0, (sum, item) => sum + _number(item['total']));
  double get costs => expenses.fold(0, (sum, item) => sum + _number(item['amount']));
  double get outstanding => sales
      .where((sale) => sale['status'] == 'Due')
      .fold(0, (sum, sale) => sum + _number(sale['total']));
  int get unreadCount =>
      notifications.where((item) => item['read'] != true).length;
}

double _number(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
String _money(dynamic value) => '\$${_number(value).toStringAsFixed(2)}';
String _date(dynamic value) {
  final parsed = DateTime.tryParse('$value')?.toLocal();
  if (parsed == null) return '—';
  return '${_months[parsed.month - 1]} ${parsed.day}, ${parsed.year}';
}
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

const _sections = [
  _Section('Overview', Icons.grid_view_rounded),
  _Section('Products', Icons.inventory_2_rounded),
  _Section('Sales', Icons.point_of_sale_rounded),
  _Section('Expenses', Icons.receipt_long_rounded),
  _Section('Customers', Icons.people_alt_rounded),
  _Section('Debts', Icons.account_balance_wallet_rounded),
  _Section('Reports', Icons.bar_chart_rounded),
  _Section('Notifications', Icons.notifications_none_rounded),
];

class _Section {
  const _Section(this.title, this.icon);
  final String title;
  final IconData icon;
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onLogin});
  final Future<void> Function(String, String) onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController(text: 'hello@businessbuddy.app');
  final _password = TextEditingController(text: 'buddy123');
  bool _busy = false;
  bool _hidePassword = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onLogin(_email.text, _password.text);
    } on FormatException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (error) {
      if (mounted) setState(() => _error = 'Unable to sign in: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 850;
          return Row(
            children: [
              if (wide)
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_blue, _purple],
                      ),
                    ),
                    padding: const EdgeInsets.all(56),
                    child: const _WelcomePanel(),
                  ),
                ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: _form(),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _form() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (MediaQuery.sizeOf(context).width < 850) ...[
            const _Brand(dark: true),
            const SizedBox(height: 36),
          ],
          const Text('Welcome back',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: _ink)),
          const SizedBox(height: 8),
          const Text('Sign in to pick up where you left off.',
              style: TextStyle(color: _muted, fontSize: 15)),
          const SizedBox(height: 30),
          const _FieldLabel('Email address'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'you@yourbusiness.com', prefixIcon: Icon(Icons.mail_outline_rounded)),
            validator: (value) => value == null || !value.contains('@') ? 'Enter a valid email address.' : null,
          ),
          const SizedBox(height: 18),
          const _FieldLabel('Password'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _password,
            obscureText: _hidePassword,
            decoration: InputDecoration(
              hintText: 'Your password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
                icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              ),
            ),
            validator: (value) => value == null || value.isEmpty ? 'Enter your password.' : null,
            onFieldSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Color(0xFFCE4560))),
          ],
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _busy ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: _blue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _busy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Sign in', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFF0F1FF), borderRadius: BorderRadius.circular(14)),
            child: const Text(
              'Demo account\nhello@businessbuddy.app  ·  buddy123',
              style: TextStyle(color: _ink, height: 1.6, fontSize: 13),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Your workspace is stored on this device. No account or internet required.',
              style: TextStyle(color: _muted, fontSize: 12, height: 1.5)),
        ],
      ),
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const _Brand(dark: false),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Your whole business.\nA little more in sync.',
                  style: TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w800, height: 1.14)),
              const SizedBox(height: 18),
              Text('Sales, stock, customers and cash flow — all in one calm, clear place.',
                  style: TextStyle(color: Colors.white.withValues(alpha: .82), fontSize: 17, height: 1.6)),
              const SizedBox(height: 36),
              const Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _WelcomeChip(icon: Icons.inventory_2_outlined, text: 'Know your stock'),
                  _WelcomeChip(icon: Icons.insights_rounded, text: 'See your progress'),
                  _WelcomeChip(icon: Icons.wifi_off_rounded, text: 'Works offline'),
                ],
              ),
            ],
          ),
          Text('Made for the people building something.',
              style: TextStyle(color: Colors.white.withValues(alpha: .76))),
        ],
      );
}

class _WelcomeChip extends StatelessWidget {
  const _WelcomeChip({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: .18)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ]),
      );
}

class _Brand extends StatelessWidget {
  const _Brand({required this.dark});
  final bool dark;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: dark ? _blue : Colors.white.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Text('business buddy',
              style: TextStyle(color: dark ? _ink : Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
        ],
      );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(color: _ink, fontWeight: FontWeight.w700, fontSize: 13));
}

class BusinessHome extends StatefulWidget {
  const BusinessHome({super.key, required this.data, required this.onLogout});
  final BusinessData data;
  final Future<void> Function() onLogout;

  @override
  State<BusinessHome> createState() => _BusinessHomeState();
}

class _BusinessHomeState extends State<BusinessHome> {
  int _selected = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  BusinessData get data => widget.data;

  Future<void> _refresh() async {
    setState(() {});
    await data.save();
  }

  Future<void> _logout() async {
    await widget.onLogout();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: _ink,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 1120;
    final tablet = width >= 760 && width < 1120;
    final selected = _sections[_selected];
    final page = _buildPage();
    return Scaffold(
      key: _scaffoldKey,
      drawer: width < 760 ? Drawer(child: _drawerContents()) : null,
      body: SafeArea(
        child: Row(
          children: [
            if (desktop)
              SizedBox(width: 250, child: _sidebar()),
            if (tablet)
              NavigationRail(
                selectedIndex: _selected,
                onDestinationSelected: (index) => setState(() => _selected = index),
                labelType: NavigationRailLabelType.all,
                destinations: _sections
                    .map((item) => NavigationRailDestination(
                          icon: Icon(item.icon),
                          selectedIcon: Icon(item.icon, color: _blue),
                          label: Text(item.title),
                        ))
                    .toList(),
              ),
            Expanded(
              child: Column(
                children: [
                  _topBar(selected, showMenu: width < 760),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1500),
                        child: page,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: width < 760
          ? NavigationBar(
              selectedIndex: _mobileIndex(_selected),
              onDestinationSelected: (index) {
                if (index == 3) {
                  _scaffoldKey.currentState?.openDrawer();
                } else {
                  setState(() => _selected = [0, 1, 2][index]);
                }
              },
              destinations: const [
                NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.inventory_2_rounded), label: 'Products'),
                NavigationDestination(icon: Icon(Icons.point_of_sale_rounded), label: 'Sales'),
                NavigationDestination(icon: Icon(Icons.menu_rounded), label: 'More'),
              ],
            )
          : null,
    );
  }

  int _mobileIndex(int index) {
    if (index == 0) return 0;
    if (index == 1) return 1;
    if (index == 2) return 2;
    return 3;
  }

  Widget _topBar(_Section section, {required bool showMenu}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        decoration: const BoxDecoration(
          color: _canvas,
          border: Border(bottom: BorderSide(color: Color(0xFFECEEF4))),
        ),
        child: Row(
          children: [
            if (showMenu)
              Builder(builder: (context) => IconButton(
                    onPressed: () => Scaffold.of(context).openDrawer(),
                    icon: const Icon(Icons.menu_rounded),
                  )),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section.title,
                      style: const TextStyle(fontSize: 22, color: _ink, fontWeight: FontWeight.w800)),
                  Text(_greeting(), style: const TextStyle(color: _muted, fontSize: 12)),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Notifications',
              onPressed: () => setState(() => _selected = 7),
              icon: Badge(
                isLabelVisible: data.unreadCount > 0,
                label: Text('${data.unreadCount}'),
                child: const Icon(Icons.notifications_none_rounded, color: _ink),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 19,
              backgroundColor: const Color(0xFFE9E7FF),
              child: const Text('BB', style: TextStyle(color: _blue, fontWeight: FontWeight.w800, fontSize: 12)),
            ),
            if (MediaQuery.sizeOf(context).width >= 900) ...[
              const SizedBox(width: 10),
              const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('My business', style: TextStyle(color: _ink, fontWeight: FontWeight.w700, fontSize: 12)),
                Text('Owner account', style: TextStyle(color: _muted, fontSize: 11)),
              ]),
            ],
          ],
        ),
      );

  String _greeting() {
    final hour = DateTime.now().hour;
    return hour < 12 ? 'Good morning — here’s your business at a glance.' : hour < 17
        ? 'Good afternoon — here’s your business at a glance.'
        : 'Good evening — here’s your business at a glance.';
  }

  Widget _sidebar() => Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(18, 22, 14, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(padding: EdgeInsets.only(left: 5, bottom: 30), child: _Brand(dark: true)),
            const Padding(
              padding: EdgeInsets.only(left: 12, bottom: 12),
              child: Text('WORKSPACE', style: TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
            ),
            ..._sections.asMap().entries.map((entry) => _navItem(entry.key, entry.value)),
            const Spacer(),
            _logoutButton(),
          ],
        ),
      );

  Widget _drawerContents() => SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 26), child: _Brand(dark: true)),
            ..._sections.asMap().entries.map((entry) => _navItem(entry.key, entry.value, inDrawer: true)),
            const Spacer(),
            Padding(padding: const EdgeInsets.all(16), child: _logoutButton()),
          ],
        ),
      );

  Widget _navItem(int index, _Section section, {bool inDrawer = false}) {
    final active = _selected == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        selected: active,
        selectedTileColor: const Color(0xFFF0F1FF),
        leading: Icon(section.icon, size: 20, color: active ? _blue : _muted),
        title: Text(section.title,
            style: TextStyle(color: active ? _blue : _ink, fontWeight: active ? FontWeight.w700 : FontWeight.w500, fontSize: 13)),
        trailing: section.title == 'Notifications' && data.unreadCount > 0
            ? CircleAvatar(
                radius: 11,
                backgroundColor: _blue,
                child: Text('${data.unreadCount}', style: const TextStyle(color: Colors.white, fontSize: 10)),
              )
            : null,
        onTap: () {
          setState(() => _selected = index);
          if (inDrawer) _scaffoldKey.currentState?.closeDrawer();
        },
      ),
    );
  }

  Widget _logoutButton() => ListTile(
        dense: true,
        leading: const Icon(Icons.logout_rounded, color: _muted, size: 19),
        title: const Text('Sign out', style: TextStyle(color: _muted, fontSize: 13)),
        onTap: _logout,
      );

  Widget _buildPage() {
    switch (_selected) {
      case 0:
        return DashboardPage(data: data, onNavigate: (index) => setState(() => _selected = index));
      case 1:
        return RecordsPage(
          title: 'Products',
          subtitle: 'Keep an eye on what you have in stock.',
          records: data.products,
          columns: const ['Product', 'Category', 'Price', 'In stock'],
          values: (item) => [item['name'], item['category'], _money(item['price']), '${item['stock']} units'],
          onAdd: _addProduct,
          onEdit: _editProduct,
          onDelete: (item) => _delete(data.products, item, 'product'),
          emptyText: 'No products yet. Add your first product.',
        );
      case 2:
        return RecordsPage(
          title: 'Sales',
          subtitle: 'Every sale, all in one place.',
          records: data.sales,
          columns: const ['Item', 'Customer', 'Date', 'Amount', 'Status'],
          values: (item) => [item['product'], item['customer'], _date(item['date']), _money(item['total']), item['status']],
          onAdd: _addSale,
          onEdit: null,
          onDelete: _deleteSale,
          emptyText: 'No sales recorded yet.',
        );
      case 3:
        return RecordsPage(
          title: 'Expenses',
          subtitle: 'Track what it costs to keep things moving.',
          records: data.expenses,
          columns: const ['Expense', 'Category', 'Date', 'Amount'],
          values: (item) => [item['title'], item['category'], _date(item['date']), _money(item['amount'])],
          onAdd: _addExpense,
          onEdit: _editExpense,
          onDelete: (item) => _delete(data.expenses, item, 'expense'),
          emptyText: 'No expenses recorded yet.',
        );
      case 4:
        return RecordsPage(
          title: 'Customers',
          subtitle: 'Get to know the people behind every order.',
          records: data.customers,
          columns: const ['Customer', 'Phone', 'Email'],
          values: (item) => [item['name'], item['phone'], item['email']],
          onAdd: _addCustomer,
          onEdit: _editCustomer,
          onDelete: (item) => _delete(data.customers, item, 'customer'),
          emptyText: 'No customers yet. Add your first customer.',
        );
      case 5:
        return _debtsPage();
      case 6:
        return ReportsPage(data: data);
      default:
        return _notificationsPage();
    }
  }

  Future<void> _addProduct() async {
    final result = await _productDialog();
    if (result == null) return;
    data.products.insert(0, {'id': _id(), ...result});
    await _refresh();
    _toast('Product added.');
  }

  Future<void> _editProduct(Map<String, dynamic> item) async {
    final result = await _productDialog(item);
    if (result == null) return;
    item.addAll(result);
    await _refresh();
    _toast('Product updated.');
  }

  Future<Map<String, dynamic>?> _productDialog([Map<String, dynamic>? item]) =>
      _showFormDialog('Product details', [
        _InputSpec('name', 'Product name', initial: item?['name'] ?? ''),
        _InputSpec('category', 'Category', initial: item?['category'] ?? ''),
        _InputSpec('price', 'Price', initial: '${item?['price'] ?? ''}', numeric: true),
        _InputSpec('stock', 'Quantity in stock', initial: '${item?['stock'] ?? ''}', numeric: true, integer: true),
      ], (values) => {
            'name': values['name']!.trim(),
            'category': values['category']!.trim(),
            'price': double.parse(values['price']!),
            'stock': int.parse(values['stock']!),
          });

  Future<void> _addCustomer() async {
    final result = await _customerDialog();
    if (result == null) return;
    data.customers.insert(0, {'id': _id(), ...result});
    await _refresh();
    _toast('Customer added.');
  }

  Future<void> _editCustomer(Map<String, dynamic> item) async {
    final result = await _customerDialog(item);
    if (result == null) return;
    item.addAll(result);
    for (final sale in data.sales.where((sale) => sale['customerId'] == item['id'])) {
      sale['customer'] = item['name'];
    }
    await _refresh();
    _toast('Customer updated.');
  }

  Future<Map<String, dynamic>?> _customerDialog([Map<String, dynamic>? item]) =>
      _showFormDialog('Customer details', [
        _InputSpec('name', 'Full name', initial: item?['name'] ?? ''),
        _InputSpec('phone', 'Phone number', initial: item?['phone'] ?? ''),
        _InputSpec('email', 'Email address', initial: item?['email'] ?? ''),
      ], (values) => {
            'name': values['name']!.trim(),
            'phone': values['phone']!.trim(),
            'email': values['email']!.trim(),
          });

  Future<void> _addExpense() async {
    final result = await _expenseDialog();
    if (result == null) return;
    data.expenses.insert(0, {'id': _id(), 'date': DateTime.now().toIso8601String(), ...result});
    await _refresh();
    _toast('Expense recorded.');
  }

  Future<void> _editExpense(Map<String, dynamic> item) async {
    final result = await _expenseDialog(item);
    if (result == null) return;
    item.addAll(result);
    await _refresh();
    _toast('Expense updated.');
  }

  Future<Map<String, dynamic>?> _expenseDialog([Map<String, dynamic>? item]) =>
      _showFormDialog('Expense details', [
        _InputSpec('title', 'Expense name', initial: item?['title'] ?? ''),
        _InputSpec('category', 'Category', initial: item?['category'] ?? ''),
        _InputSpec('amount', 'Amount', initial: '${item?['amount'] ?? ''}', numeric: true),
      ], (values) => {
            'title': values['title']!.trim(),
            'category': values['category']!.trim(),
            'amount': double.parse(values['amount']!),
          });

  Future<void> _addSale() async {
    if (data.products.isEmpty) {
      _toast('Add a product before recording a sale.');
      return;
    }
    final result = await _saleDialog();
    if (result == null) return;
    final product = data.products.firstWhere((item) => item['id'] == result['productId']);
    final quantity = result['quantity'] as int;
    if ((_number(product['stock']).toInt()) < quantity) {
      _toast('There is not enough stock to complete this sale.');
      return;
    }
    product['stock'] = _number(product['stock']).toInt() - quantity;
    final customer = data.customers.where((item) => item['id'] == result['customerId']).firstOrNull;
    final customerName = customer?['name'] ?? 'Walk-in customer';
    final total = _number(product['price']) * quantity;
    data.sales.insert(0, {
      'id': _id(),
      'customerId': result['customerId'] ?? '',
      'customer': customerName,
      'productId': product['id'],
      'product': product['name'],
      'quantity': quantity,
      'total': total,
      'date': DateTime.now().toIso8601String(),
      'status': result['status'],
    });
    if (_number(product['stock']) <= 3) {
      data.notifications.insert(0, {
        'id': _id(),
        'title': 'Stock running low',
        'body': '${product['name']} has ${product['stock']} units left.',
        'date': DateTime.now().toIso8601String(),
        'read': false,
      });
    }
    await _refresh();
    _toast('Sale recorded for ${_money(total)}.');
  }

  Future<Map<String, dynamic>?> _saleDialog() async {
    String productId = data.products.first['id'] as String;
    String? customerId;
    String status = 'Paid';
    final quantityController = TextEditingController(text: '1');
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
        scrollable: true,
          title: const Text('Record a sale'),
          content: SizedBox(
            width: 420,
            child: Form(
              key: formKey,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                DropdownButtonFormField<String>(
                  value: productId,
                  decoration: const InputDecoration(labelText: 'Product'),
                  items: data.products.map((item) => DropdownMenuItem(
                        value: item['id'] as String,
                        child: Text('${item['name']} · ${_money(item['price'])}'),
                      )).toList(),
                  onChanged: (value) => setDialogState(() => productId = value!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  value: customerId,
                  decoration: const InputDecoration(labelText: 'Customer (optional)'),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('Walk-in customer')),
                    ...data.customers.map((item) => DropdownMenuItem<String?>(
                          value: item['id'] as String,
                          child: Text(item['name'] as String),
                        )),
                  ],
                  onChanged: (value) => setDialogState(() => customerId = value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                  validator: (value) {
                    final quantity = int.tryParse(value ?? '');
                    if (quantity == null || quantity < 1) return 'Enter a quantity of at least 1.';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'Payment status'),
                  items: const [
                    DropdownMenuItem(value: 'Paid', child: Text('Paid')),
                    DropdownMenuItem(value: 'Due', child: Text('Unpaid / add to debt')),
                  ],
                  onChanged: (value) => setDialogState(() => status = value!),
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(context, {
                    'productId': productId,
                    'customerId': customerId,
                    'quantity': int.parse(quantityController.text),
                    'status': status,
                  });
                }
              },
              child: const Text('Save sale'),
            ),
          ],
        ),
      ),
    );
    quantityController.dispose();
    return result;
  }

  Future<Map<String, dynamic>?> _showFormDialog(
    String title,
    List<_InputSpec> inputs,
    Map<String, dynamic> Function(Map<String, String> values) convert,
  ) async {
    final controllers = {
      for (final input in inputs) input.key: TextEditingController(text: input.initial),
    };
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: inputs.map((input) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: controllers[input.key],
                      keyboardType: input.numeric
                          ? const TextInputType.numberWithOptions(decimal: true)
                          : TextInputType.text,
                      decoration: InputDecoration(labelText: input.label),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'This field is required.';
                        if (input.numeric) {
                          final parsed = input.integer ? int.tryParse(value) : double.tryParse(value);
                          if (parsed == null || (parsed is num && parsed < 0)) return 'Enter a valid non-negative number.';
                        }
                        return null;
                      },
                    ),
                  )).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                try {
                  Navigator.pop(
                    context,
                    convert({for (final entry in controllers.entries) entry.key: entry.value.text}),
                  );
                } on FormatException {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter a valid number.')),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    for (final controller in controllers.values) {
      controller.dispose();
    }
    return result;
  }

  Future<void> _delete(List<Map<String, dynamic>> records, Map<String, dynamic> item, String label) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $label?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFCE4560)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    records.remove(item);
    await _refresh();
    _toast('${label[0].toUpperCase()}${label.substring(1)} deleted.');
  }

  Future<void> _deleteSale(Map<String, dynamic> sale) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete sale?'),
        content: const Text('The sold quantity will be returned to product stock.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFCE4560)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    for (final product in data.products.where((item) => item['id'] == sale['productId'])) {
      product['stock'] = _number(product['stock']).toInt() +
          _number(sale['quantity']).toInt();
    }
    data.sales.remove(sale);
    await _refresh();
    _toast('Sale deleted and stock restored.');
  }

  Widget _debtsPage() {
    final dueSales = data.sales.where((sale) => sale['status'] == 'Due').toList();
    return RecordsPage(
      title: 'Debts',
      subtitle: 'Follow up on unpaid sales and record payments.',
      records: dueSales,
      columns: const ['Customer', 'Item', 'Date', 'Balance', 'Action'],
      values: (item) => [item['customer'], item['product'], _date(item['date']), _money(item['total']), 'Mark paid'],
      onAdd: null,
      onEdit: (item) async {
        item['status'] = 'Paid';
        await _refresh();
        _toast('Payment marked as received.');
      },
      editLabel: 'Mark paid',
      onDelete: null,
      emptyText: 'You’re all caught up — no outstanding debts.',
    );
  }

  Widget _notificationsPage() {
    return NotificationsPage(
      notifications: data.notifications,
      onRead: (item) async {
        item['read'] = true;
        await _refresh();
      },
      onReadAll: () async {
        for (final item in data.notifications) {
          item['read'] = true;
        }
        await _refresh();
      },
      onClear: () async {
        data.notifications.clear();
        await _refresh();
        _toast('Notifications cleared.');
      },
    );
  }

  String _id() => DateTime.now().microsecondsSinceEpoch.toString();
}

class _InputSpec {
  const _InputSpec(this.key, this.label, {this.initial = '', this.numeric = false, this.integer = false});
  final String key;
  final String label;
  final String initial;
  final bool numeric;
  final bool integer;
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.data, required this.onNavigate});
  final BusinessData data;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final recent = [...data.sales]..sort((a, b) => '${b['date']}'.compareTo('${a['date']}'));
    final profit = data.revenue - data.costs;
    final lowStock = data.products.where((item) => _number(item['stock']) <= 5).length;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(colors: [_blue, _purple], begin: Alignment.centerLeft, end: Alignment.centerRight),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 18,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('A good day to grow ✨', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                    SizedBox(height: 7),
                    Text('Your business is moving forward. Keep it up!', style: TextStyle(color: Colors.white70)),
                  ],
                ),
                FilledButton.tonalIcon(
                  onPressed: () => onNavigate(2),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Record a sale'),
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: _blue),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          LayoutBuilder(builder: (context, constraints) {
            final count = constraints.maxWidth > 900 ? 4 : constraints.maxWidth > 560 ? 2 : 1;
            final items = [
              _Metric('Total sales', _money(data.revenue), Icons.trending_up_rounded, const Color(0xFF5D6FF2), '${data.sales.length} recorded'),
              _Metric('Expenses', _money(data.costs), Icons.receipt_long_rounded, const Color(0xFFB36AEA), 'Across ${data.expenses.length} entries'),
              _Metric('Net balance', _money(profit), Icons.account_balance_wallet_rounded, const Color(0xFF2ABF9D), 'Sales less expenses'),
              _Metric('Outstanding', _money(data.outstanding), Icons.hourglass_bottom_rounded, const Color(0xFFF1A846), '${data.sales.where((s) => s['status'] == 'Due').length} unpaid sales'),
            ];
            return GridView.count(
              crossAxisCount: count,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: count == 1 ? 2.8 : 1.85,
              children: items.map((item) => _MetricCard(metric: item)).toList(),
            );
          }),
          const SizedBox(height: 24),
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth >= 850;
            final chart = _Panel(
              title: 'Sales overview',
              subtitle: 'Your last 7 days',
              trailing: TextButton(onPressed: () => onNavigate(6), child: const Text('View reports')),
              child: _SalesChart(sales: data.sales),
            );
            final stock = _Panel(
              title: 'Stock check',
              subtitle: '$lowStock product${lowStock == 1 ? '' : 's'} running low',
              trailing: IconButton(
                onPressed: () => onNavigate(1),
                icon: const Icon(Icons.arrow_forward_rounded, color: _blue),
                tooltip: 'View products',
              ),
              child: data.products.isEmpty
                  ? const _EmptyNote('Add a product to start tracking stock.')
                  : Column(
                      children: data.products.take(4).map((product) {
                        final stockCount = _number(product['stock']).toInt();
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(children: [
                            _AvatarIcon(icon: Icons.inventory_2_outlined, tint: stockCount <= 5 ? const Color(0xFFF1A846) : _blue),
                            const SizedBox(width: 11),
                            Expanded(child: Text('${product['name']}', style: const TextStyle(color: _ink, fontWeight: FontWeight.w600))),
                            Text('$stockCount left', style: TextStyle(color: stockCount <= 5 ? const Color(0xFFCE8B2D) : _muted, fontSize: 12, fontWeight: FontWeight.w700)),
                          ]),
                        );
                      }).toList(),
                    ),
            );
            return wide
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 3, child: chart),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: stock),
                  ])
                : Column(children: [chart, const SizedBox(height: 16), stock]);
          }),
          const SizedBox(height: 22),
          _Panel(
            title: 'Recent sales',
            subtitle: 'The latest activity in your business',
            trailing: TextButton(onPressed: () => onNavigate(2), child: const Text('All sales')),
            child: recent.isEmpty
                ? const _EmptyNote('Your sales will show up here.')
                : Column(
                    children: recent.take(5).map((sale) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Row(children: [
                            _AvatarIcon(icon: Icons.shopping_bag_outlined, tint: _blue),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('${sale['product']}', style: const TextStyle(fontWeight: FontWeight.w700, color: _ink)),
                                const SizedBox(height: 3),
                                Text('${sale['customer']} · ${_date(sale['date'])}', style: const TextStyle(fontSize: 11, color: _muted)),
                              ]),
                            ),
                            Text(_money(sale['total']), style: const TextStyle(fontWeight: FontWeight.w800, color: _ink)),
                            const SizedBox(width: 8),
                            _StatusPill(status: '${sale['status']}'),
                          ]),
                        )).toList(),
                  ),
          ),
          const SizedBox(height: 24),
          Center(child: Text('All your data stays right here on this device.', style: TextStyle(color: _muted.withValues(alpha: .9), fontSize: 11))),
        ],
      ),
    );
  }
}

class _Metric {
  const _Metric(this.title, this.value, this.icon, this.color, this.detail);
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String detail;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});
  final _Metric metric;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFECEEF4))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(metric.title, style: const TextStyle(color: _muted, fontSize: 12, fontWeight: FontWeight.w600)),
            _AvatarIcon(icon: metric.icon, tint: metric.color, size: 35),
          ]),
          Text(metric.value, style: const TextStyle(color: _ink, fontSize: 24, fontWeight: FontWeight.w800)),
          Text(metric.detail, style: const TextStyle(color: _muted, fontSize: 11)),
        ]),
      );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.subtitle, required this.child, this.trailing});
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFECEEF4))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: _ink, fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: _muted, fontSize: 11)),
            ])),
            if (trailing != null) trailing!,
          ]),
          const SizedBox(height: 18),
          child,
        ]),
      );
}

class _SalesChart extends StatelessWidget {
  const _SalesChart({required this.sales});
  final List<Map<String, dynamic>> sales;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(7, (index) => DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - index)));
    final amounts = days.map((day) {
      return sales.where((sale) {
        final date = DateTime.tryParse('${sale['date']}')?.toLocal();
        return date != null && date.year == day.year && date.month == day.month && date.day == day.day;
      }).fold<double>(0, (sum, sale) => sum + _number(sale['total']));
    }).toList();
    final maxValue = amounts.fold<double>(0, (max, value) => value > max ? value : max);
    return SizedBox(
      height: 178,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (index) {
          final ratio = maxValue == 0 ? 0.06 : (amounts[index] / maxValue).clamp(0.06, 1.0);
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (amounts[index] > 0)
                    FittedBox(child: Text('\$${amounts[index].toStringAsFixed(0)}', style: const TextStyle(color: _muted, fontSize: 9))),
                  const SizedBox(height: 5),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: ratio,
                        child: Container(
                          width: 25,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [_blue, _purple], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(['M', 'T', 'W', 'T', 'F', 'S', 'S'][days[index].weekday - 1],
                      style: const TextStyle(color: _muted, fontSize: 10)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class RecordsPage extends StatefulWidget {
  const RecordsPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.records,
    required this.columns,
    required this.values,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.emptyText,
    this.editLabel = 'Edit',
  });
  final String title;
  final String subtitle;
  final List<Map<String, dynamic>> records;
  final List<String> columns;
  final List<String> Function(Map<String, dynamic>) values;
  final Future<void> Function()? onAdd;
  final Future<void> Function(Map<String, dynamic>)? onEdit;
  final Future<void> Function(Map<String, dynamic>)? onDelete;
  final String emptyText;
  final String editLabel;

  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.records.where((item) {
      final value = widget.values(item).join(' ').toLowerCase();
      return value.contains(_query.toLowerCase());
    }).toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.title, style: const TextStyle(color: _ink, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text(widget.subtitle, style: const TextStyle(color: _muted, fontSize: 13)),
          ])),
          if (widget.onAdd != null)
            FilledButton.icon(
              onPressed: widget.onAdd,
              icon: const Icon(Icons.add_rounded, size: 19),
              label: Text(widget.title == 'Sales' ? 'New sale' : 'Add ${widget.title == 'Products' ? 'product' : widget.title == 'Expenses' ? 'expense' : 'customer'}'),
            ),
        ]),
        const SizedBox(height: 20),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            hintText: 'Search records…',
            prefixIcon: Icon(Icons.search_rounded),
            isDense: true,
          ),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 52, horizontal: 18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFECEEF4))),
            child: Column(children: [
              const Icon(Icons.inbox_rounded, color: Color(0xFFB8BDD0), size: 40),
              const SizedBox(height: 12),
              Text(_query.isEmpty ? widget.emptyText : 'No records match that search.', style: const TextStyle(color: _muted)),
            ]),
          )
        else
          LayoutBuilder(builder: (context, constraints) {
            if (constraints.maxWidth < 650) {
              return Column(
                children: filtered.map((record) {
                  final cells = widget.values(record);
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFECEEF4))),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(cells.first, style: const TextStyle(color: _ink, fontWeight: FontWeight.w800))),
                        _actions(record),
                      ]),
                      const SizedBox(height: 8),
                      ...List.generate(cells.length > 1 ? cells.length - 1 : 0, (index) => Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Row(children: [
                              SizedBox(width: 84, child: Text(widget.columns[index + 1], style: const TextStyle(color: _muted, fontSize: 11))),
                              Expanded(child: Text(cells[index + 1], style: const TextStyle(color: _ink, fontSize: 12))),
                            ]),
                          )),
                    ]),
                  );
                }).toList(),
              );
            }
            return Container(
              width: double.infinity,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFECEEF4))),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFD)),
                  columns: [
                    ...widget.columns.map((column) => DataColumn(label: Text(column, style: const TextStyle(color: _muted, fontSize: 11, fontWeight: FontWeight.w700)))),
                    if (widget.onEdit != null || widget.onDelete != null)
                      const DataColumn(label: Text('Actions', style: TextStyle(color: _muted, fontSize: 11))),
                  ],
                  rows: filtered.map((record) {
                    final cells = widget.values(record);
                    return DataRow(cells: [
                      ...cells.asMap().entries.map((entry) {
                        final isStatus = widget.columns[entry.key] == 'Status';
                        return DataCell(isStatus ? _StatusPill(status: entry.value) : Text(entry.value, style: const TextStyle(color: _ink, fontSize: 12)));
                      }),
                      if (widget.onEdit != null || widget.onDelete != null)
                        DataCell(_actions(record)),
                    ]);
                  }).toList(),
                ),
              ),
            );
          }),
      ]),
    );
  }

  Widget _actions(Map<String, dynamic> item) {
    if (widget.onEdit == null && widget.onDelete == null) return const SizedBox.shrink();
    return Row(mainAxisSize: MainAxisSize.min, children: [
      if (widget.onEdit != null)
        IconButton(
          tooltip: widget.editLabel,
          onPressed: () => widget.onEdit!(item),
          icon: Icon(widget.editLabel == 'Mark paid' ? Icons.check_circle_outline_rounded : Icons.edit_outlined, size: 18, color: _blue),
        ),
      if (widget.onDelete != null)
        IconButton(
          tooltip: 'Delete',
          onPressed: () => widget.onDelete!(item),
          icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFCE4560)),
        ),
    ]);
  }
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key, required this.data});
  final BusinessData data;

  @override
  Widget build(BuildContext context) {
    final net = data.revenue - data.costs;
    final max = [data.revenue, data.costs, net.abs()].fold<double>(1, (a, b) => a > b ? a : b);
    final bestSellers = <String, int>{};
    for (final sale in data.sales) {
      final name = '${sale['product']}';
      bestSellers[name] = (bestSellers[name] ?? 0) + _number(sale['quantity']).toInt();
    }
    final leaders = bestSellers.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Reports', style: TextStyle(color: _ink, fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        const Text('A clear picture of how your business is doing.', style: TextStyle(color: _muted, fontSize: 13)),
        const SizedBox(height: 20),
        LayoutBuilder(builder: (context, constraints) {
          final cols = constraints.maxWidth > 700 ? 3 : 1;
          final metrics = [
            _Metric('Total revenue', _money(data.revenue), Icons.trending_up_rounded, _blue, '${data.sales.length} sales'),
            _Metric('Total expenses', _money(data.costs), Icons.receipt_long_rounded, _purple, '${data.expenses.length} expenses'),
            _Metric('Net balance', _money(net), Icons.account_balance_wallet_rounded, const Color(0xFF2ABF9D), 'Revenue minus expenses'),
          ];
          return GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: cols,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: cols == 1 ? 3.2 : 1.75,
            children: metrics.map((item) => _MetricCard(metric: item)).toList(),
          );
        }),
        const SizedBox(height: 18),
        LayoutBuilder(builder: (context, constraints) {
          final chart = _Panel(
            title: 'Revenue & expenses',
            subtitle: 'All recorded activity',
            child: Column(children: [
              _ReportBar(label: 'Revenue', value: data.revenue, max: max, color: _blue),
              const SizedBox(height: 18),
              _ReportBar(label: 'Expenses', value: data.costs, max: max, color: _purple),
              const SizedBox(height: 18),
              _ReportBar(label: 'Net balance', value: net.abs(), max: max, color: const Color(0xFF2ABF9D)),
            ]),
          );
          final sellers = _Panel(
            title: 'Best sellers',
            subtitle: 'Units sold by product',
            child: leaders.isEmpty
                ? const _EmptyNote('Record sales to see your best sellers.')
                : Column(
                    children: leaders.take(5).map((entry) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Row(children: [
                            Expanded(child: Text(entry.key, style: const TextStyle(color: _ink, fontSize: 12, fontWeight: FontWeight.w600))),
                            Text('${entry.value} sold', style: const TextStyle(color: _muted, fontSize: 11)),
                          ]),
                        )).toList(),
                  ),
          );
          return constraints.maxWidth > 850
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: chart), const SizedBox(width: 16), Expanded(child: sellers)])
              : Column(children: [chart, const SizedBox(height: 16), sellers]);
        }),
        const SizedBox(height: 18),
        _Panel(
          title: 'Business snapshot',
          subtitle: 'Current workspace totals',
          child: Wrap(
            spacing: 30,
            runSpacing: 12,
            children: [
              _SnapshotItem('Products', '${data.products.length}'),
              _SnapshotItem('Customers', '${data.customers.length}'),
              _SnapshotItem('Units in stock', '${data.products.fold<int>(0, (sum, item) => sum + _number(item['stock']).toInt())}'),
              _SnapshotItem('Outstanding', _money(data.outstanding)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Center(child: Text('Report totals include all records saved on this device.', style: TextStyle(color: _muted, fontSize: 11))),
      ]),
    );
  }
}

class _ReportBar extends StatelessWidget {
  const _ReportBar({required this.label, required this.value, required this.max, required this.color});
  final String label;
  final double value;
  final double max;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(children: [
        SizedBox(width: 90, child: Text(label, style: const TextStyle(color: _muted, fontSize: 12))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (value / max).clamp(0, 1),
              minHeight: 12,
              backgroundColor: const Color(0xFFF0F1F7),
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(width: 76, child: Text(_money(value), textAlign: TextAlign.right, style: const TextStyle(color: _ink, fontSize: 12, fontWeight: FontWeight.w700))),
      ]);
}

class _SnapshotItem extends StatelessWidget {
  const _SnapshotItem(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(color: _ink, fontSize: 17, fontWeight: FontWeight.w800)),
      ]);
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({
    super.key,
    required this.notifications,
    required this.onRead,
    required this.onReadAll,
    required this.onClear,
  });
  final List<Map<String, dynamic>> notifications;
  final Future<void> Function(Map<String, dynamic>) onRead;
  final Future<void> Function() onReadAll;
  final Future<void> Function() onClear;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Notifications', style: TextStyle(color: _ink, fontSize: 22, fontWeight: FontWeight.w800)),
                SizedBox(height: 5),
                Text('Helpful updates about your workspace.', style: TextStyle(color: _muted, fontSize: 13)),
              ]),
            ),
            if (notifications.isNotEmpty)
              PopupMenuButton<String>(
                onSelected: (value) => value == 'read' ? onReadAll() : onClear(),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'read', child: Text('Mark all as read')),
                  PopupMenuItem(value: 'clear', child: Text('Clear notifications')),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(Icons.more_horiz_rounded, color: _ink),
                ),
              ),
          ]),
          const SizedBox(height: 20),
          if (notifications.isEmpty)
            const _Panel(
              title: 'All quiet here',
              subtitle: 'You’re up to date.',
              child: _EmptyNote('New updates will appear here.'),
            )
          else
            ...notifications.map((item) => InkWell(
                  onTap: () => onRead(item),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: item['read'] == true ? Colors.white : const Color(0xFFF2F3FF),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFECEEF4)),
                    ),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _AvatarIcon(icon: Icons.notifications_active_outlined, tint: _blue),
                      const SizedBox(width: 13),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text('${item['title']}', style: const TextStyle(color: _ink, fontWeight: FontWeight.w800))),
                          if (item['read'] != true) const CircleAvatar(radius: 4, backgroundColor: _blue),
                        ]),
                        const SizedBox(height: 5),
                        Text('${item['body']}', style: const TextStyle(color: _muted, fontSize: 12, height: 1.5)),
                        const SizedBox(height: 7),
                        Text(_date(item['date']), style: const TextStyle(color: _muted, fontSize: 10)),
                      ])),
                    ]),
                  ),
                )),
        ]),
      );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    final paid = status == 'Paid';
    final color = paid ? const Color(0xFF199A78) : const Color(0xFFCE8B2D);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(20)),
      child: Text(status, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }
}

class _AvatarIcon extends StatelessWidget {
  const _AvatarIcon({required this.icon, required this.tint, this.size = 38});
  final IconData icon;
  final Color tint;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: tint.withValues(alpha: .1), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: size * .5, color: tint),
      );
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: _muted, fontSize: 12))),
      );
}
