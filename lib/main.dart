
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://dcwbogbpdbronpqxqgwc.supabase.co';
const supabasePublishableKey = 'sb_publishable_Iu8D1i00GTfHFzc2r-hEpA_lIsgYOzC';

const purple = Color(0xFF9B5CFF);
const bg = Color(0xFF090810);
const panel = Color(0xFF171421);
const muted = Color(0xFFAAA4B8);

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
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;

  final pages = const [
    ChatsPage(),
    GroupsPage(),
    GiftsPage(),
    ProfilePage(),
  ];

  final titles = [
    'گفت‌وگوها',
    'گروه‌ها و کانال‌ها',
    'هدایا',
    'پروفایل من',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bg,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ALEIN',
              style: TextStyle(
                color: purple,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
                fontSize: 23,
              ),
            ),
            Text(
              titles[selectedIndex],
              style: const TextStyle(
                color: muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('جستجو به‌زودی فعال می‌شود')),
              );
            },
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('اعلان‌ها به‌زودی فعال می‌شوند')),
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          if (selectedIndex == 0) const PremiumBanner(),
          Expanded(child: pages[selectedIndex]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: purple.withOpacity(0.20),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble, color: purple),
            label: 'چت',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups, color: purple),
            label: 'گروه‌ها',
          ),
          NavigationDestination(
            icon: Icon(Icons.card_giftcard),
            selectedIcon: Icon(Icons.card_giftcard, color: purple),
            label: 'هدایا',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: purple),
            label: 'پروفایل',
          ),
        ],
      ),
    );
  }
}

class PremiumBanner extends StatelessWidget {
  const PremiumBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF392052), Color(0xFF171421)],
        ),
        border: Border.all(color: purple.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.diamond, color: Color(0xFFD8B6FF), size: 38),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ALEIN PREMIUM',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'تجربه ویژه پیام‌رسانی',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: purple,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PremiumPage(),
                ),
              );
            },
            child: const Text('مشاهده'),
          ),
        ],
      ),
    );
  }
}

class ChatsPage extends StatelessWidget {
  const ChatsPage({super.key});

  static const chats = [
    {
      'name': 'گفت‌وگوی آزمایشی',
      'message': 'به ALEIN خوش آمدی!',
      'time': 'اکنون',
      'icon': Icons.person,
      'color': Color(0xFF57377C),
    },
    {
      'name': 'تیم ALEIN',
      'message': 'نسخه جدید در راه است',
      'time': '۱۲:۳۰',
      'icon': Icons.groups,
      'color': Color(0xFF315C76),
    },
    {
      'name': 'کانال رسمی',
      'message': 'اخبار و اطلاعیه‌ها',
      'time': 'دیروز',
      'icon': Icons.campaign,
      'color': Color(0xFF73502C),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'پیام‌های اخیر',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...chats.map((chat) {
          return Card(
            color: panel,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              contentPadding: const EdgeInsets.all(10),
              leading: CircleAvatar(
                radius: 27,
                backgroundColor: chat['color'] as Color,
                child: Icon(
                  chat['icon'] as IconData,
                  color: Colors.white,
                ),
              ),
              title: Text(
                chat['name'] as String,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                chat['message'] as String,
                style: const TextStyle(color: muted),
              ),
              trailing: Text(
                chat['time'] as String,
                style: const TextStyle(color: muted, fontSize: 11),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatPage(
                      name: chat['name'] as String,
                    ),
                  ),
                );
              },
            ),
          );
        }),
        const SizedBox(height: 16),
        const Text(
          'شروع گفت‌وگوی جدید',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ChatPage(name: 'گفت‌وگوی جدید'),
              ),
            );
          },
          icon: const Icon(Icons.add, color: purple),
          label: const Text('پیام جدید'),
        ),
      ],
    );
  }
}

class ChatPage extends StatefulWidget {
  final String name;

  const ChatPage({super.key, required this.name});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final controller = TextEditingController();
  final messages = <String>[];

  void sendMessage() {
    final value = controller.text.trim();
    if (value.isEmpty) return;

    setState(() {
      messages.add(value);
      controller.clear();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
        backgroundColor: panel,
        actions: const [
          Icon(Icons.call_outlined),
          SizedBox(width: 18),
          Icon(Icons.more_vert),
          SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.forum_outlined, size: 55, color: purple),
                        SizedBox(height: 12),
                        Text('گفت‌وگو را شروع کن'),
                        SizedBox(height: 5),
                        Text(
                          'پیام‌های این صفحه فعلاً آزمایشی هستند.',
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: const Color(0xFF392052),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(messages[index]),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            color: panel,
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('ارسال فایل به‌زودی فعال می‌شود')),
                    );
                  },
                  icon: const Icon(Icons.attach_file, color: purple),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: 'پیام بنویس...',
                      filled: true,
                      fillColor: bg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    onSubmitted: (_) => sendMessage(),
                  ),
                ),
                IconButton(
                  onPressed: sendMessage,
                  icon: const Icon(Icons.send, color: purple),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GroupsPage extends StatelessWidget {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'اجتماع‌های ALEIN',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 15),
        const FeatureTile(
          icon: Icons.groups,
          title: 'گروه‌های من',
          subtitle: 'گفت‌وگو با چند نفر در یک مکان',
        ),
        const FeatureTile(
          icon: Icons.campaign,
          title: 'کانال‌ها',
          subtitle: 'دنبال‌کردن خبرها و مطالب',
        ),
        const FeatureTile(
          icon: Icons.add_circle_outline,
          title: 'ساخت گروه یا کانال',
          subtitle: 'این قابلیت در مرحله اتصال به سرور فعال می‌شود',
        ),
      ],
    );
  }
}

class GiftsPage extends StatelessWidget {
  const GiftsPage({super.key});

  static const gifts = [
    ['🌹', 'گل', '۱۰ الماس'],
    ['💎', 'الماس', '۵۰ الماس'],
    ['🎁', 'جعبه هدیه', '۱۰۰ الماس'],
    ['👑', 'تاج', '۲۵۰ الماس'],
    ['⭐', 'ستاره', '۳۰ الماس'],
    ['🦋', 'پروانه', '۷۰ الماس'],
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Row(
            children: [
              Icon(Icons.diamond, color: purple, size: 38),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('موجودی آزمایشی', style: TextStyle(color: muted)),
                  Text(
                    '۱۰۰ الماس',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'فروشگاه هدایا',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: gifts.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.15,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final gift = gifts[index];
            return Container(
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: purple.withOpacity(0.2)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(gift[0], style: const TextStyle(fontSize: 35)),
                  const SizedBox(height: 7),
                  Text(
                    gift[1],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(gift[2], style: const TextStyle(color: muted)),
                  const SizedBox(height: 5),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('خرید هدیه هنوز آزمایشی است.'),
                        ),
                      );
                    },
                    child: const Text('انتخاب هدیه'),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 48,
          backgroundColor: Color(0xFF392052),
          child: Icon(Icons.person, size: 55, color: Colors.white),
        ),
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'کاربر ALEIN',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
        ),
        Center(
          child: Text(
            user?.phone ?? 'حساب آزمایشی',
            style: const TextStyle(color: muted),
          ),
        ),
        const SizedBox(height: 25),
        const FeatureTile(
          icon: Icons.diamond,
          title: 'اشتراک Premium',
          subtitle: 'مشاهده امکانات ویژه',
        ),
        const FeatureTile(
          icon: Icons.account_balance_wallet_outlined,
          title: 'کیف پول',
          subtitle: 'موجودی و تراکنش‌ها',
        ),
        const FeatureTile(
          icon: Icons.settings_outlined,
          title: 'تنظیمات',
          subtitle: 'مدیریت حساب کاربری',
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () async {
            await Supabase.instance.client.auth.signOut();
          },
          icon: const Icon(Icons.logout),
          label: const Text('خروج از حساب'),
        ),
      ],
    );
  }
}

class PremiumPage extends StatelessWidget {
  const PremiumPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ALEIN PREMIUM')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const SizedBox(height: 25),
          const Icon(Icons.diamond, size: 90, color: purple),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'تجربه ویژه ALEIN',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'امکانات ویژه برای حساب Premium',
              style: TextStyle(color: muted),
            ),
          ),
          const SizedBox(height: 30),
          const FeatureTile(
            icon: Icons.verified,
            title: 'نشان Premium',
            subtitle: 'نمایش نشان ویژه کنار پروفایل',
          ),
          const FeatureTile(
            icon: Icons.palette,
            title: 'شخصی‌سازی بیشتر',
            subtitle: 'انتخاب ظاهر و رنگ‌های بیشتر',
          ),
          const FeatureTile(
            icon: Icons.card_giftcard,
            title: 'هدایای ویژه',
            subtitle: 'دسترسی به طرح‌های اختصاصی',
          ),
          const SizedBox(height: 25),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: purple,
              padding: const EdgeInsets.all(16),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('اشتراک Premium هنوز آزمایشی است.'),
                ),
              );
            },
            child: const Text('به‌زودی فعال می‌شود'),
          ),
        ],
      ),
    );
  }
}

class FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const FeatureTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: panel,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: purple.withOpacity(0.15),
          child: Icon(icon, color: purple),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: muted, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_left, color: muted),
      ),
    );
  }
}
