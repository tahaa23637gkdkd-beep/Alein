
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://dcwbogbpdbronpqxqgwc.supabase.co';
const supabasePublishableKey =
    'sb_publishable_Iu8D1i00GTfHFzc2r-hEpA_lIsgYOzC';

const purple = Color(0xFF9B5CFF);
const bg = Color(0xFF090810);
const panel = Color(0xFF171421);
const muted = Color(0xFFAAA4B8);

final db = Supabase.instance.client;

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
      title: 'ALEIN',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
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

void showMessage(BuildContext context, String value) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(value)),
  );
}

String errorText(Object error) {
  return error.toString().replaceFirst('Exception: ', '');
}

// --------------------------------------------------
// AUTH
// --------------------------------------------------

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: db.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (db.auth.currentSession != null) {
          return const MainPage();
        }
        return const LoginPage();
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phone = TextEditingController();
  final code = TextEditingController();

  bool codeSent = false;
  bool loading = false;

  Future<void> sendCode() async {
    final number = phone.text.trim();

    if (number.isEmpty) {
      showMessage(context, 'شماره تلفن را وارد کن');
      return;
    }

    setState(() => loading = true);

    try {
      await db.auth.signInWithOtp(phone: number);
      setState(() => codeSent = true);
      showMessage(context, 'درخواست کد ثبت شد');
    } catch (e) {
      showMessage(context, 'خطا: ${errorText(e)}');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> verifyCode() async {
    if (code.text.trim().isEmpty) {
      showMessage(context, 'کد تأیید را وارد کن');
      return;
    }

    setState(() => loading = true);

    try {
      await db.auth.verifyOTP(
        phone: phone.text.trim(),
        token: code.text.trim(),
        type: OtpType.sms,
      );
    } catch (e) {
      showMessage(context, 'ورود ناموفق: ${errorText(e)}');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    phone.dispose();
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Icon(Icons.diamond, color: purple, size: 75),
              const SizedBox(height: 12),
              const Text(
                'ALEIN',
                style: TextStyle(
                  color: purple,
                  fontSize: 35,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'نسل جدید پیام‌رسانی',
                style: TextStyle(color: muted),
              ),
              const SizedBox(height: 35),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'شماره تلفن با کد کشور',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
              ),
              if (codeSent) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: code,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'کد تأیید',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: purple,
                    padding: const EdgeInsets.all(16),
                  ),
                  onPressed: loading
                      ? null
                      : codeSent
                          ? verifyCode
                          : sendCode,
                  child: Text(
                    loading
                        ? 'لطفاً صبر کن...'
                        : codeSent
                            ? 'تأیید و ورود'
                            : 'دریافت کد ورود',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// MAIN NAVIGATION
// --------------------------------------------------

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int index = 0;
  late Future<bool> ownerCheck;

  @override
  void initState() {
    super.initState();
    ownerCheck = checkOwner();
  }

  Future<bool> checkOwner() async {
    try {
      final result = await db.rpc('is_nova_owner');
      return result == true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: ownerCheck,
      builder: (context, snapshot) {
        final isOwner = snapshot.data == true;

        final pages = <Widget>[
          const ChatsPage(),
          const GroupsPage(),
          const ProfilePage(),
          if (isOwner) const OwnerPage(),
        ];

        final destinations = <NavigationDestination>[
          const NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'چت',
          ),
          const NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            label: 'گروه‌ها',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'پروفایل',
          ),
          if (isOwner)
            const NavigationDestination(
              icon: Icon(Icons.admin_panel_settings),
              label: 'مالک',
            ),
        ];

        final safeIndex = index >= pages.length ? 0 : index;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: bg,
            title: const Text(
              'ALEIN',
              style: TextStyle(
                color: purple,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
              ),
            ),
          ),
          body: pages[safeIndex],
          bottomNavigationBar: NavigationBar(
            backgroundColor: panel,
            selectedIndex: safeIndex,
            indicatorColor: purple.withOpacity(.2),
            onDestinationSelected: (value) {
              setState(() => index = value);
            },
            destinations: destinations,
          ),
        );
      },
    );
  }
}

// --------------------------------------------------
// CHATS
// --------------------------------------------------

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> conversations = [];

  @override
  void initState() {
    super.initState();
    loadChats();
  }

  Future<void> loadChats() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final userId = db.auth.currentUser!.id;

      final memberships = await db
          .from('conversation_members')
          .select('conversation_id')
          .eq('user_id', userId);

      final ids = memberships
          .map((item) => item['conversation_id'].toString())
          .toList();

      if (ids.isEmpty) {
        conversations = [];
      } else {
        final result = await db
            .from('conversations')
            .select()
            .inFilter('id', ids)
            .order('created_at', ascending: false);

        conversations = List<Map<String, dynamic>>.from(result);
      }
    } catch (e) {
      error = errorText(e);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: loadChats,
              child: const Text('تلاش دوباره'),
            ),
          ],
        ),
      );
    }

    if (conversations.isEmpty) {
      return RefreshIndicator(
        onRefresh: loadChats,
        child: ListView(
          children: const [
            SizedBox(height: 140),
            Icon(Icons.forum_outlined, size: 60, color: purple),
            SizedBox(height: 15),
            Center(child: Text('هنوز گفت‌وگویی نداری')),
            SizedBox(height: 8),
            Center(
              child: Text(
                'پس از عضویت در گفتگوها، اینجا نمایش داده می‌شوند.',
                style: TextStyle(color: muted),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadChats,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: conversations.length,
        itemBuilder: (context, index) {
          final item = conversations[index];
          final title = item['title']?.toString() ??
              (item['type'] == 'private' ? 'گفت‌وگوی خصوصی' : 'گفت‌وگو');

          return Card(
            color: panel,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: purple.withOpacity(.2),
                child: Icon(
                  item['type'] == 'channel'
                      ? Icons.campaign
                      : item['type'] == 'group'
                          ? Icons.groups
                          : Icons.person,
                  color: purple,
                ),
              ),
              title: Text(title),
              subtitle: Text(item['description']?.toString() ?? 'ALEIN'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatPage(
                      conversation: item,
                    ),
                  ),
                );
                loadChats();
              },
            ),
          );
        },
      ),
    );
  }
}

// --------------------------------------------------
// CHAT PAGE
// --------------------------------------------------

class ChatPage extends StatefulWidget {
  final Map<String, dynamic> conversation;

  const ChatPage({super.key, required this.conversation});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final controller = TextEditingController();
  final scrollController = ScrollController();

  bool sending = false;
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> messages = [];

  String get conversationId =>
      widget.conversation['id'].toString();

  @override
  void initState() {
    super.initState();
    loadMessages();
  }

  Future<void> loadMessages() async {
    try {
      final result = await db
          .from('messages')
          .select()
          .eq('conversation_id', conversationId)
          .eq('is_deleted', false)
          .order('created_at');

      messages = List<Map<String, dynamic>>.from(result);
      error = null;
    } catch (e) {
      error = errorText(e);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> sendMessage() async {
    final value = controller.text.trim();
    if (value.isEmpty || sending) return;

    setState(() => sending = true);

    try {
      await db.from('messages').insert({
        'conversation_id': conversationId,
        'sender_id': db.auth.currentUser!.id,
        'content': value,
        'message_type': 'text',
      });

      controller.clear();
      await loadMessages();
    } catch (e) {
      if (mounted) {
        showMessage(context, 'ارسال ناموفق: ${errorText(e)}');
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.conversation['title']?.toString() ??
        'گفت‌وگو';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: panel,
        title: Text(title),
        actions: [
          IconButton(
            onPressed: loadMessages,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                    ? Center(
                        child: Text(
                          error!,
                          textAlign: TextAlign.center,
                        ),
                      )
                    : messages.isEmpty
                        ? const Center(
                            child: Text(
                              'هنوز پیامی ارسال نشده است',
                              style: TextStyle(color: muted),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              final message = messages[index];
                              final mine = message['sender_id'] ==
                                  db.auth.currentUser!.id;

                              return Align(
                                alignment: mine
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  constraints: const BoxConstraints(
                                    maxWidth: 290,
                                  ),
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 5,
                                  ),
                                  padding: const EdgeInsets.all(13),
                                  decoration: BoxDecoration(
                                    color: mine
                                        ? const Color(0xFF392052)
                                        : panel,
                                    borderRadius:
                                        BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    message['content']?.toString() ??
                                        'پیام',
                                  ),
                                ),
                              );
                            },
                          ),
          ),
          Container(
            color: panel,
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'پیام بنویس...',
                      filled: true,
                      fillColor: bg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => sendMessage(),
                  ),
                ),
                IconButton(
                  onPressed: sending ? null : sendMessage,
                  icon: sending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.send, color: purple),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// GROUPS AND CHANNELS
// --------------------------------------------------

class GroupsPage extends StatefulWidget {
  const GroupsPage({super.key});

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  bool loading = true;
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    loadGroups();
  }

  Future<void> loadGroups() async {
    setState(() => loading = true);

    try {
      final result = await db
          .from('conversations')
          .select()
          .inFilter('type', ['group', 'channel'])
          .eq('is_public', true)
          .order('created_at', ascending: false);

      items = List<Map<String, dynamic>>.from(result);
    } catch (e) {
      if (mounted) showMessage(context, errorText(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: loadGroups,
      child: items.isEmpty
          ? ListView(
              children: const [
                SizedBox(height: 130),
                Icon(Icons.groups, color: purple, size: 60),
                SizedBox(height: 12),
                Center(child: Text('گروه یا کانال عمومی وجود ندارد')),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];

                return Card(
                  color: panel,
                  child: ListTile(
                    leading: Icon(
                      item['type'] == 'channel'
                          ? Icons.campaign
                          : Icons.groups,
                      color: purple,
                    ),
                    title: Text(item['title'] ?? 'بدون نام'),
                    subtitle: Text(
                      item['description'] ?? 'گفت‌وگوی عمومی',
                    ),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () {
                      showMessage(
                        context,
                        'برای ورود، عضویت این گفتگو باید توسط سرور انجام شود.',
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

// --------------------------------------------------
// PROFILE
// --------------------------------------------------

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? profile;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final id = db.auth.currentUser!.id;

      final result = await db
          .from('profiles')
          .select()
          .eq('id', id)
          .maybeSingle();

      profile = result;
    } catch (e) {
      if (mounted) showMessage(context, errorText(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = db.auth.currentUser;

    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final name = profile?['display_name']?.toString() ??
        'کاربر ALEIN';
    final username = profile?['username']?.toString() ?? '';
    final avatar = profile?['avatar_url']?.toString() ?? '';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: purple.withOpacity(.2),
            backgroundImage:
                avatar.startsWith('http') ? NetworkImage(avatar) : null,
            child: avatar.startsWith('http')
                ? null
                : const Icon(Icons.person, size: 50, color: purple),
          ),
        ),
        const SizedBox(height: 15),
        Center(
          child: Text(
            name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Center(
          child: Text(
            username.isNotEmpty
                ? '@$username'
                : user?.phone ?? '',
            style: const TextStyle(color: muted),
          ),
        ),
        const SizedBox(height: 25),
        if (profile?['is_verified'] == true)
          const ListTile(
            leading: Icon(Icons.verified, color: purple),
            title: Text('حساب تأییدشده'),
          ),
        if (profile?['is_premium'] == true)
          const ListTile(
            leading: Icon(Icons.diamond, color: purple),
            title: Text('ALEIN Premium'),
          ),
        Card(
          color: panel,
          child: ListTile(
            leading: const Icon(Icons.refresh, color: purple),
            title: const Text('به‌روزرسانی پروفایل'),
            onTap: loadProfile,
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () async {
            await db.auth.signOut();
          },
          icon: const Icon(Icons.logout),
          label: const Text('خروج از حساب'),
        ),
      ],
    );
  }
}

// --------------------------------------------------
// OWNER PANEL
// --------------------------------------------------

class OwnerPage extends StatefulWidget {
  const OwnerPage({super.key});

  @override
  State<OwnerPage> createState() => _OwnerPageState();
}

class _OwnerPageState extends State<OwnerPage> {
  bool loading = true;
  bool isOwner = false;
  String? error;
  List<Map<String, dynamic>> reports = [];
  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    super.initState();
    loadOwnerPanel();
  }

  Future<void> loadOwnerPanel() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await db.rpc('is_nova_owner');

      if (result != true) {
        isOwner = false;
        return;
      }

      isOwner = true;

      final reportResult = await db
          .from('reports')
          .select()
          .order('created_at', ascending: false)
          .limit(100);

      reports = List<Map<String, dynamic>>.from(reportResult);

      final userResult = await db
          .from('profiles')
          .select('id,phone,username,display_name,is_verified,is_premium,created_at')
          .order('created_at', ascending: false)
          .limit(100);

      users = List<Map<String, dynamic>>.from(userResult);
    } catch (e) {
      error = errorText(e);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!isOwner) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock, color: purple, size: 55),
            SizedBox(height: 12),
            Text('دسترسی به پنل مالک مجاز نیست'),
          ],
        ),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!),
            FilledButton(
              onPressed: loadOwnerPanel,
              child: const Text('تلاش دوباره'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadOwnerPanel,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF392052), panel],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.admin_panel_settings,
                  color: purple,
                  size: 40,
                ),
                SizedBox(height: 10),
                Text(
                  'پنل مدیریت ALEIN',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'مدیریت و نظارت بر برنامه',
                  style: TextStyle(color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  'کاربران',
                  users.length.toString(),
                  Icons.people,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statCard(
                  'گزارش‌ها',
                  reports.length.toString(),
                  Icons.flag,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'کاربران اخیر',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ...users.map((user) {
            return Card(
              color: panel,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF392052),
                  child: Icon(Icons.person, color: purple),
                ),
                title: Text(
                  user['display_name']?.toString() ?? 'کاربر',
                ),
                subtitle: Text(
                  '@${user['username'] ?? 'بدون نام کاربری'}',
                ),
                trailing: Icon(
                  user['is_verified'] == true
                      ? Icons.verified
                      : Icons.person_outline,
                  color: purple,
                ),
              ),
            );
          }),
          const SizedBox(height: 22),
          const Text(
            'گزارش‌های کاربران',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (reports.isEmpty)
            const Text(
              'گزارشی ثبت نشده است.',
              style: TextStyle(color: muted),
            ),
          ...reports.map((report) {
            return Card(
              color: panel,
              child: ListTile(
                leading: const Icon(Icons.flag, color: Colors.orange),
                title: Text(
                  report['reason']?.toString() ?? 'بدون توضیح',
                ),
                subtitle: Text(
                  'وضعیت: ${report['status'] ?? 'نامشخص'}',
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: purple, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(title, style: const TextStyle(color: muted)),
        ],
      ),
    );
  }
}
