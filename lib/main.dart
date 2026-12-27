
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://dcwbogbpdbronpqxqgwc.supabase.co/rest/v1/';
const supabasePublishableKey = 'sb_publishable_Iu8D1i00GTfHFzc2r-hEpA_lIsgYOzC';

const purple = Color(0xFF9B5CFF);
const background = Color(0xFF090810);
const panel = Color(0xFF171421);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabasePublishableKey,
  );

  runApp(const AleinApp());
}

class AleinApp extends StatelessWidget {
  const AleinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ALEIN',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  User? user;
  StreamSubscription<AuthState>? subscription;

  @override
  void initState() {
    super.initState();

    final client = Supabase.instance.client;
    user = client.auth.currentUser;

    subscription = client.auth.onAuthStateChange.listen((data) {
      if (!mounted) return;
      setState(() {
        user = data.session?.user;
      });
    });
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const LoginPage();
    }
    return const HomePage();
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phoneController =
      TextEditingController(text: '+15555550123');
  final codeController = TextEditingController();

  bool codeSent = false;
  bool loading = false;

  String get phone {
    return phoneController.text.trim().replaceAll(' ', '');
  }

  Future<void> sendCode() async {
    if (phone.isEmpty || !phone.startsWith('+')) {
      showMessage('شماره را با کد کشور وارد کن؛ مثل +15555550123');
      return;
    }

    setState(() => loading = true);

    try {
      await Supabase.instance.client.auth.signInWithOtp(
        phone: phone,
      );

      if (!mounted) return;
      setState(() => codeSent = true);
      showMessage('درخواست کد ثبت شد. کد تستی را وارد کن.');
    } on AuthException catch (e) {
      showMessage(e.message);
    } catch (e) {
      showMessage('خطا در اتصال: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> verifyCode() async {
    final code = codeController.text.trim();

    if (code.length != 6) {
      showMessage('کد باید ۶ رقم باشد.');
      return;
    }

    setState(() => loading = true);

    try {
      await Supabase.instance.client.auth.verifyOTP(
        phone: phone,
        token: code,
        type: OtpType.sms,
      );

      showMessage('ورود موفقیت‌آمیز بود.');
    } on AuthException catch (e) {
      showMessage(e.message);
    } catch (e) {
      showMessage('خطا در تأیید کد: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: purple.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: purple),
                  ),
                  child: const Icon(
                    Icons.forum_rounded,
                    color: purple,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'ALEIN',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 5,
                    color: purple,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'ارتباطی فراتر از همیشه',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'شماره موبایل',
                    hintText: '+15555550123',
                    prefixIcon: Icon(Icons.phone_android),
                    filled: true,
                    fillColor: panel,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                if (codeSent)
                  TextField(
                    controller: codeController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      labelText: 'کد تأیید',
                      hintText: '123456',
                      prefixIcon: Icon(Icons.lock_outline),
                      filled: true,
                      fillColor: panel,
                      border: OutlineInputBorder(),
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: loading
                        ? null
                        : (codeSent ? verifyCode : sendCode),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                    ),
                    child: loading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : Text(
                            codeSent ? 'تأیید و ورود' : 'دریافت کد ورود',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                if (codeSent)
                  TextButton(
                    onPressed: loading
                        ? null
                        : () {
                            setState(() {
                              codeSent = false;
                              codeController.clear();
                            });
                          },
                    child: const Text('تغییر شماره موبایل'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ALEIN',
          style: TextStyle(
            color: purple,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
            },
            icon: const Icon(Icons.logout),
            tooltip: 'خروج',
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: purple,
              size: 75,
            ),
            const SizedBox(height: 20),
            const Text(
              'به ALEIN خوش آمدی',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'اتصال به Supabase برقرار شد.',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
