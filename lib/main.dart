import 'package:flutter/material.dart';

void main() {
  runApp(const FullBankingApp());
}

class FullBankingApp extends StatelessWidget {
  const FullBankingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Payme 1:1 Clone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFFE65100),
        scaffoldBackgroundColor: const Color(0xFFF5F5F7),
        // fontFamily: 'Inter', // O'chirib turamiz, chunki pubspec.yaml da mavjud emas
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE65100),
          primary: const Color(0xFFE65100),
        ),
      ),
      home: const AppController(),
    );
  }
}

enum AppView { login, pin, registration, resetPassword, main }
enum AppTab { home, payments, history, profile }

class AppController extends StatefulWidget {
  const AppController({super.key});

  @override
  State<AppController> createState() => _AppControllerState();
}

class _AppControllerState extends State<AppController> {
  AppView _currentView = AppView.login;
  AppTab _currentTab = AppTab.home;

  void _switchView(AppView view) => setState(() => _currentView = view);
  void _switchTab(AppTab tab) => setState(() => _currentTab = tab);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: _buildCurrentView(),
    );
  }

  Widget _buildCurrentView() {
    switch (_currentView) {
      case AppView.login:
        return LoginScreen(
          key: const ValueKey('login'),
          onLogin: () => _switchView(AppView.pin),
          onRegister: () => _switchView(AppView.registration),
          onReset: () => _switchView(AppView.resetPassword),
        );
      case AppView.pin:
        return PINScreen(key: const ValueKey('pin'), onSuccess: () => _switchView(AppView.main));
      case AppView.main:
        return MainHost(
          key: const ValueKey('main'),
          currentTab: _currentTab,
          onTabChanged: _switchTab,
          onLogout: () => _switchView(AppView.login),
        );
      case AppView.registration:
        return RegistrationScreen(
          key: const ValueKey('registration'),
          onBack: () => _switchView(AppView.login),
          onRegister: () => _switchView(AppView.pin),
        );
      case AppView.resetPassword:
        return ResetPasswordScreen(
          key: const ValueKey('resetPassword'),
          onBack: () => _switchView(AppView.login),
        );
      default:
        return const Scaffold();
    }
  }
}

// --- SHARED COMPONENTS ---
class AppColors {
  static const primary = Color(0xFFE65100);
  static const primaryGradient = [Color(0xFFE65100), Color(0xFFFF8F00)];
  static const success = Color(0xFF4CAF50);
  static const background = Color(0xFFF5F5F7);
}

// --- AUTH SCREENS ---

class LoginScreen extends StatelessWidget {
  final VoidCallback onLogin;
  final VoidCallback onRegister;
  final VoidCallback onReset;
  const LoginScreen({super.key, required this.onLogin, required this.onRegister, required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
        child: Column(
          children: [
            const SizedBox(height: 60),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: const Icon(Icons.account_balance_rounded, size: 60, color: AppColors.primary),
            ),
            const SizedBox(height: 32),
            const Text('Tizimga kirish', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
            const SizedBox(height: 8),
            const Text('Xush kelibsiz! Ma\'lumotlarni kiriting', style: TextStyle(color: Colors.black45, fontSize: 16)),
            const SizedBox(height: 48),
            _buildTextField(label: 'Telefon raqam', hint: '+998 90 123 45 67', icon: Icons.phone_iphone_rounded),
            const SizedBox(height: 20),
            _buildTextField(label: 'Parol', hint: '••••••••', icon: Icons.lock_outline_rounded, isObscure: true),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: onReset, child: const Text('Parolni unutdingizmi?', style: TextStyle(color: AppColors.primary))),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: onLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shadowColor: AppColors.primary.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('Kirish', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Hisobingiz yo\'qmi? ', style: TextStyle(color: Colors.black54)),
                InkWell(
                  onTap: onRegister,
                  child: const Text('Ro\'yxatdan o\'ting', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({required String label, required String hint, required IconData icon, bool isObscure = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ),
        TextField(
          obscureText: isObscure,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 22, color: Colors.grey),
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}

class RegistrationScreen extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onRegister;
  const RegistrationScreen({super.key, required this.onBack, required this.onRegister});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBack),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: const Icon(Icons.person_add_rounded, size: 60, color: AppColors.primary),
            ),
            const SizedBox(height: 32),
            const Text('Ro\'yxatdan o\'tish', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
            const SizedBox(height: 8),
            const Text('Yangi hisob yaratish uchun ma\'lumotlarni kiriting', textAlign: TextAlign.center, style: TextStyle(color: Colors.black45, fontSize: 16)),
            const SizedBox(height: 40),
            _buildTextField(label: 'Ismingiz', hint: 'Masalan: Maqsadjon', icon: Icons.person_outline_rounded),
            const SizedBox(height: 20),
            _buildTextField(label: 'Telefon raqam', hint: '+998 90 123 45 67', icon: Icons.phone_iphone_rounded),
            const SizedBox(height: 20),
            _buildTextField(label: 'Parol', hint: '••••••••', icon: Icons.lock_outline_rounded, isObscure: true),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: onRegister,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shadowColor: AppColors.primary.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('Davom etish', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({required String label, required String hint, required IconData icon, bool isObscure = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ),
        TextField(
          obscureText: isObscure,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 22, color: Colors.grey),
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}

class ResetPasswordScreen extends StatelessWidget {
  final VoidCallback onBack;
  const ResetPasswordScreen({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBack),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: const Icon(Icons.lock_reset_rounded, size: 60, color: AppColors.primary),
            ),
            const SizedBox(height: 32),
            const Text('Parolni tiklash', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
            const SizedBox(height: 8),
            const Text('Telefon raqamingizni kiriting. Biz sizga tasdiqlash kodini yuboramiz.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black45, fontSize: 16)),
            const SizedBox(height: 40),
            _buildTextField(label: 'Telefon raqam', hint: '+998 90 123 45 67', icon: Icons.phone_iphone_rounded),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: onBack,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shadowColor: AppColors.primary.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('Kodni yuborish', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({required String label, required String hint, required IconData icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ),
        TextField(
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 22, color: Colors.grey),
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}

class PINScreen extends StatefulWidget {
  final VoidCallback onSuccess;
  const PINScreen({super.key, required this.onSuccess});

  @override
  State<PINScreen> createState() => _PINScreenState();
}

class _PINScreenState extends State<PINScreen> {
  String _pin = '';

  void _onKeyTap(String key) {
    if (_pin.length < 4) {
      setState(() => _pin += key);
    }
    if (_pin.length == 4) {
      Future.delayed(const Duration(milliseconds: 200), widget.onSuccess);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 80),
            const Text('Xavfsizlik kodi', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            const Text('PIN-kodni kiriting', style: TextStyle(color: Colors.grey, fontSize: 16)),
            const SizedBox(height: 60),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) => _pinDot(index < _pin.length)),
            ),
            const Spacer(),
            // Numeric Keypad
            Container(
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  _numRow(['1', '2', '3']),
                  _numRow(['4', '5', '6']),
                  _numRow(['7', '8', '9']),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 80),
                      _keyText('0'),
                      _KeyItem(
                        onTap: () => setState(() => _pin = _pin.isNotEmpty ? _pin.substring(0, _pin.length - 1) : ''),
                        child: const Icon(Icons.backspace_outlined, size: 24),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _pinDot(bool isFilled) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 12),
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: isFilled ? AppColors.primary : Colors.grey[200],
        shape: BoxShape.circle,
        boxShadow: isFilled ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 8, spreadRadius: 2)] : [],
      ),
    );
  }

  Widget _numRow(List<String> keys) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: keys.map((k) => _keyText(k)).toList(),
      ),
    );
  }

  Widget _keyText(String k) {
    return _KeyItem(
      onTap: () => _onKeyTap(k),
      child: Text(k, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
    );
  }
}

class _KeyItem extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _KeyItem({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        width: 80,
        height: 80,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

// --- MAIN HOST & TABS ---

class MainHost extends StatelessWidget {
  final AppTab currentTab;
  final Function(AppTab) onTabChanged;
  final VoidCallback onLogout;

  const MainHost({super.key, required this.currentTab, required this.onTabChanged, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // QR skaner logikasi
        },
        backgroundColor: AppColors.primary,
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        elevation: 10,
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_filled, 'Asosiy', AppTab.home, currentTab == AppTab.home, () => onTabChanged(AppTab.home)),
              _buildNavItem(Icons.pie_chart_outline_rounded, 'Monitoring', AppTab.history, currentTab == AppTab.history, () => onTabChanged(AppTab.history)),
              const SizedBox(width: 40), // Space for FAB
              _buildNavItem(Icons.payment_rounded, 'To\'lovlar', AppTab.payments, currentTab == AppTab.payments, () => onTabChanged(AppTab.payments)),
              _buildNavItem(Icons.person_2_outlined, 'Profil', AppTab.profile, currentTab == AppTab.profile, () => onTabChanged(AppTab.profile)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, AppTab tab, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? AppColors.primary : Colors.grey[400]),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? AppColors.primary : Colors.grey[400])),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (currentTab) {
      case AppTab.home: return const HomePage();
      case AppTab.payments: return const PaymentsPage();
      case AppTab.history: return const HistoryPage();
      case AppTab.profile: return ProfilePage(onLogout: onLogout);
    }
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F7),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.blue),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Mening Hisobim', style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
                Text('Xush kelibsiz, Maqsadjon', style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ],
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(icon: const Icon(Icons.notifications_none_rounded, color: Colors.black), onPressed: () {}),
              Positioned(
                right: 12, top: 12,
                child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: [
          // Scrolling Text
          const Text('Real-time tranzaksiyalar • Valyuta konvertatsiyasi • Inves', style: TextStyle(color: Colors.blue, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),

          // Bank Kartalari Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Bank kartalari', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Row(
                children: const [
                  Text('Qo\'shish', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                  SizedBox(width: 4),
                  Icon(Icons.add_circle, color: Colors.blue, size: 20),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Cards
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: [
                _buildBankCard(
                  balance: '12,450,000 UZS',
                  number: '**** **** **** 4582',
                  owner: 'MAQSADJON HAMZAALIYEV',
                  colors: const [Color(0xFF3F51B5), Color(0xFF5C6BC0)],
                  icon: Icons.contactless_outlined,
                ),
                const SizedBox(width: 16),
                _buildBankCard(
                  balance: '850,000 UZS',
                  number: '**** **** **** 1234',
                  owner: 'MAQSADJON HAMZAALIYEV',
                  colors: const [Color(0xFF00BFA5), Color(0xFF1DE9B6)],
                  icon: Icons.contactless_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Action Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _actionBtn(Icons.swap_horiz_rounded, 'O\'tkazmalar', Colors.blue),
              _actionBtn(Icons.qr_code_2_rounded, 'To\'lov', Colors.green),
              _actionBtn(Icons.history_rounded, 'Tarix', Colors.purple),
              _actionBtn(Icons.more_horiz_rounded, 'Ko\'proq', Colors.orange),
            ],
          ),
          const SizedBox(height: 32),

          // Investitsiya portfeli
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('Investitsiya portfeli', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('Tahlil', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Umumiy aktivlar', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        const Text('\$4,250.80', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                          child: const Text('~ +12.5% o\'tgan oyga nisbatan', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const Icon(Icons.bar_chart_rounded, color: Colors.blue, size: 40),
                  ],
                ),
                const SizedBox(height: 24),
                _assetItem(Icons.currency_bitcoin_rounded, Colors.orange, 'Kriptovalyuta', 'BTC, ETH', '\$1,240.00', '+5.2%', Colors.green),
                _assetItem(Icons.show_chart_rounded, Colors.blue, 'Aksiyalar', 'Apple, Tesla', '\$2,450.50', '+8.4%', Colors.green),
                _assetItem(Icons.savings_rounded, Colors.yellow[700]!, 'Oltin', 'MyGold xizmati', '\$560.30', '-1.2%', Colors.red),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey[200]!), borderRadius: BorderRadius.circular(12)),
                  child: const Center(child: Text('To\'liq portfelni ko\'rish', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Kredit va qarzlar
          const Text('Kredit va qarzlar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _kreditCard('Mikroqarz', '2.5 mln UZS', 'To\'lov muddati: 15-Okt', Icons.account_balance_rounded, Colors.red, isAktiv: true)),
              const SizedBox(width: 16),
              Expanded(child: _kreditCard('Kredit limiti', '10 mln UZS', '', Icons.credit_card, Colors.blue, isAktiv: false)),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildBankCard({required String balance, required String number, required String owner, required List<Color> colors, required IconData icon}) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Joriy balans', style: TextStyle(color: Colors.white70, fontSize: 12)),
              Icon(icon, color: Colors.white, size: 20),
            ],
          ),
          const SizedBox(height: 4),
          Text(balance, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 24),
          Text(number, style: const TextStyle(color: Colors.white, fontSize: 16, letterSpacing: 2)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('EGASI', style: TextStyle(color: Colors.white70, fontSize: 10)),
                  Text(owner, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
              const Icon(Icons.credit_card, color: Colors.white70),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
      ],
    );
  }

  Widget _assetItem(IconData icon, Color iconColor, String title, String subtitle, String amount, String percent, Color percentColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              Text(percent, style: TextStyle(color: percentColor, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kreditCard(String title, String amount, String subtitle, IconData icon, Color iconColor, {required bool isAktiv}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              if (isAktiv)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                  child: const Text('AKTIV', style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          if (subtitle.isNotEmpty) Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 10)),
          if (subtitle.isEmpty)
            Container(margin: const EdgeInsets.only(top: 8), height: 4, width: 60, decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(2))),
        ],
      ),
    );
  }
}

// --- PAYMENTS & PROFILE (Simplified for demo) ---

class PaymentsPage extends StatelessWidget {
  const PaymentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F7),
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: Colors.black),
        title: const Text('To\'lovlar', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(icon: const Icon(Icons.notifications_none_rounded, color: Colors.black), onPressed: () {}),
              Positioned(
                right: 12, top: 12,
                child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle)),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: const TextField(
                decoration: InputDecoration(
                  icon: Icon(Icons.search, color: Colors.grey),
                  hintText: 'Xizmatlarni qidirish',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Saqlangan to'lovlar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Saqlangan to\'lovlar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Hammasi', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _savedPayment('Mening\nraqamim', Icons.phone_android_rounded),
                  _savedPayment('Internet uy', Icons.router_rounded),
                  _savedPayment('Elektr\nenergiya', Icons.flash_on_rounded),
                  _savedPayment('Suv to\'lovi', Icons.water_drop_rounded),
                  _savedPayment('Qo\'shish', Icons.add),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Barcha xizmatlar
            const Text('Barcha xizmatlar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.4,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                _serviceCard('Mobil aloqa', Icons.cell_tower_rounded),
                _serviceCard('Kommunal to\'lovlar', Icons.home_rounded),
                _serviceCard('Internet xizmatlari', Icons.language_rounded),
                _serviceCard('Televideniye', Icons.tv_rounded),
                _serviceCard('Davlat xizmatlari', Icons.account_balance_rounded),
                _serviceCard('Xayriya', Icons.volunteer_activism_rounded),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _savedPayment(String title, IconData icon) {
    bool isAdd = title == 'Qo\'shish';
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          Container(
            width: 70, height: 70,
            decoration: BoxDecoration(
              color: isAdd ? Colors.white : const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(20),
              border: isAdd ? Border.all(color: Colors.grey[300]!, style: BorderStyle.solid) : null,
            ),
            child: Icon(icon, color: isAdd ? Colors.grey : const Color(0xFFE65100), size: 28),
          ),
          const SizedBox(height: 8),
          Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isAdd ? Colors.grey : Colors.black87)),
        ],
      ),
    );
  }

  Widget _serviceCard(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Color(0xFFFFF3E0), shape: BoxShape.circle),
            child: Icon(icon, color: const Color(0xFFE65100), size: 24),
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Tranzaksiyalar tarixi'));
  }
}

class ProfilePage extends StatelessWidget {
  final VoidCallback onLogout;
  const ProfilePage({super.key, required this.onLogout});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 5))],
              ),
              child: const CircleAvatar(radius: 50, backgroundColor: AppColors.primary, child: Icon(Icons.person, size: 50, color: Colors.white)),
            ),
            const SizedBox(height: 16),
            const Text('Maqsadjon Hamzaaliyev', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text('+998 90 123 45 67', style: TextStyle(color: Colors.grey, fontSize: 16)),
            const SizedBox(height: 32),
            _buildProfileOption(Icons.settings_outlined, 'Profil sozlamalari', Colors.blue),
            _buildProfileOption(Icons.security_outlined, 'Xavfsizlik', Colors.green),
            _buildProfileOption(Icons.notifications_none_outlined, 'Bildirishnomalar', Colors.orange),
            _buildProfileOption(Icons.language_outlined, 'Tilni o\'zgartirish', Colors.purple),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: onLogout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[50],
                    foregroundColor: Colors.red,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Tizimdan chiqish', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption(IconData icon, String title, Color iconColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
        onTap: () {},
      ),
    );
  }
}
