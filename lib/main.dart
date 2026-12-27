
import 'package:flutter/material.dart';

const Color purple = Color(0xFF9B5CFF);
const Color background = Color(0xFF090810);
const Color panel = Color(0xFF171421);
const Color muted = Color(0xFFAAA4B8);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
        colorScheme: const ColorScheme.dark(
          primary: purple,
          surface: panel,
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;
  final TextEditingController searchController =
      TextEditingController();

  final List<Map<String, dynamic>> chats = [
    {
      'name': 'ALEIN Support',
      'message': 'به ALEIN خوش آمدید!',
      'time': '12:30',
      'unread': 2,
      'icon': Icons.support_agent,
      'online': true,
    },
    {
      'name': 'دوستان',
      'message': 'سلام، خوبی؟',
      'time': '11:45',
      'unread': 4,
      'icon': Icons.groups,
      'online': false,
    },
    {
      'name': 'علی',
      'message': 'بعداً صحبت می‌کنیم',
      'time': '10:20',
      'unread': 0,
      'icon': Icons.person,
      'online': true,
    },
    {
      'name': 'کانال تکنولوژی',
      'message': 'خبرهای جدید تکنولوژی',
      'time': '09:15',
      'unread': 0,
      'icon': Icons.campaign,
      'online': false,
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildChats(),
      buildContacts(),
      buildCalls(),
      buildSettings(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              buildHeader(),
              Expanded(child: pages[selectedIndex]),
            ],
          ),
        ),
        bottomNavigationBar: buildNavigation(),
      ),
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 12),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [purple, Color(0xFF5725B5)],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.bolt,
              color: Colors.white,
              size: 29,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ALEIN',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  'NEXT GENERATION MESSENGER',
                  style: TextStyle(
                    fontSize: 9,
                    color: muted,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('اعلان‌ها در مراحل بعد فعال می‌شوند'),
                ),
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('جستجو در حال توسعه است'),
                ),
              );
            },
            icon: const Icon(Icons.search),
          ),
        ],
      ),
    );
  }

  Widget buildChats() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 8,
          ),
          child: TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'جستجوی گفتگوها...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
          child: Row(
            children: [
              const Text(
                'گفتگوها',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${chats.length} گفتگو',
                style: const TextStyle(color: muted),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            children: chats.where((chat) {
              return chat['name']
                  .toString()
                  .toLowerCase()
                  .contains(searchController.text.toLowerCase());
            }).map((chat) {
              return buildChatTile(chat);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget buildChatTile(Map<String, dynamic> chat) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              name: chat['name'],
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: purple.withOpacity(0.17),
                  child: Icon(
                    chat['icon'],
                    color: purple,
                    size: 27,
                  ),
                ),
                if (chat['online'])
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.greenAccent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: background,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat['name'],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    chat['message'],
                    style: const TextStyle(
                      color: muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Text(
                  chat['time'],
                  style: const TextStyle(
                    color: muted,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 7),
                if (chat['unread'] > 0)
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: purple,
                    child: Text(
                      '${chat['unread']}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildContacts() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 65, color: purple),
          SizedBox(height: 15),
          Text(
            'مخاطبین ALEIN',
            style: TextStyle(fontSize: 20),
          ),
          SizedBox(height: 8),
          Text(
            'در مرحله بعد مخاطبین واقعی اضافه می‌شوند',
            style: TextStyle(color: muted),
          ),
        ],
      ),
    );
  }

  Widget buildCalls() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.call_outlined, size: 65, color: purple),
          SizedBox(height: 15),
          Text(
            'تماس‌های ALEIN',
            style: TextStyle(fontSize: 20),
          ),
          SizedBox(height: 8),
          Text(
            'قابلیت تماس در مراحل بعد ساخته می‌شود',
            style: TextStyle(color: muted),
          ),
        ],
      ),
    );
  }

  Widget buildSettings() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 42,
            backgroundColor: panel,
            child: Icon(
              Icons.person,
              size: 45,
              color: purple,
            ),
          ),
        ),
        const SizedBox(height: 15),
        const Center(
          child: Text(
            'کاربر ALEIN',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 25),
        settingsTile(Icons.person_outline, 'حساب کاربری'),
        settingsTile(Icons.lock_outline, 'حریم خصوصی'),
        settingsTile(Icons.notifications_none, 'اعلان‌ها'),
        settingsTile(Icons.palette_outlined, 'ظاهر برنامه'),
        settingsTile(Icons.help_outline, 'درباره ALEIN'),
      ],
    );
  }

  Widget settingsTile(IconData icon, String title) {
    return Card(
      color: panel,
      child: ListTile(
        leading: Icon(icon, color: purple),
        title: Text(title),
        trailing: const Icon(
          Icons.arrow_back_ios,
          size: 15,
          color: muted,
        ),
        onTap: () {},
      ),
    );
  }

  Widget buildNavigation() {
    return NavigationBar(
      backgroundColor: panel,
      indicatorColor: purple.withOpacity(0.2),
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        setState(() {
          selectedIndex = index;
        });
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.chat_bubble_outline),
          selectedIcon: Icon(Icons.chat_bubble, color: purple),
          label: 'چت‌ها',
        ),
        NavigationDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people, color: purple),
          label: 'مخاطبین',
        ),
        NavigationDestination(
          icon: Icon(Icons.call_outlined),
          selectedIcon: Icon(Icons.call, color: purple),
          label: 'تماس‌ها',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings, color: purple),
          label: 'تنظیمات',
        ),
      ],
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String name;

  const ChatScreen({
    super.key,
    required this.name,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();
  final List<String> messages = [];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void sendMessage() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add(text);
      controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: panel,
          title: Text(widget.name),
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: purple.withOpacity(0.22),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(messages[index]),
                    ),
                  );
                },
              ),
            ),
            Container(
              color: panel,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onSubmitted: (_) => sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'پیام خود را بنویسید...',
                        filled: true,
                        fillColor: background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: sendMessage,
                    icon: const Icon(
                      Icons.send,
                      color: purple,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
