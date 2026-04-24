// SALAAM S2 — Admin Panel App (Single File)
// Firebase Realtime DB: https://salaam-6576c-default-rtdb.firebaseio.com/
// ═══════════════════════════════════════════════════════════════════════════
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const AdminApp());

// ─── Firebase Config ────────────────────────────────────────────────────────
const String _fbBase = 'https://salaam-6576c-default-rtdb.firebaseio.com';

// ─── Firebase Helper ────────────────────────────────────────────────────────
class FirebaseHelper {
  static Future<Map<String, dynamic>?> get(String path) async {
    try {
      final res = await http.get(Uri.parse('$_fbBase/$path.json'));
      if (res.statusCode == 200 && res.body != 'null') {
        final decoded = json.decode(res.body);
        if (decoded is Map) return decoded.cast<String, dynamic>();
      }
    } catch (_) {}
    return null;
  }

  static Future<bool> put(String path, dynamic data) async {
    try {
      final res = await http.put(Uri.parse('$_fbBase/$path.json'),
          body: json.encode(data),
          headers: {'Content-Type': 'application/json'});
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> post(String path, dynamic data) async {
    try {
      final res = await http.post(Uri.parse('$_fbBase/$path.json'),
          body: json.encode(data),
          headers: {'Content-Type': 'application/json'});
      if (res.statusCode == 200) {
        final decoded = json.decode(res.body);
        return decoded['name'];
      }
    } catch (_) {}
    return null;
  }

  static Future<bool> delete(String path) async {
    try {
      final res = await http.delete(Uri.parse('$_fbBase/$path.json'));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

// ─── Key Generator ──────────────────────────────────────────────────────────
String _generateKey() {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final rng = Random();
  final suffix =
      List.generate(10, (_) => chars[rng.nextInt(chars.length)]).join();
  return 'SALAAM-$suffix';
}

// ─── Theme ──────────────────────────────────────────────────────────────────
const _adminDark = Color(0xFF0F0F1A);
const _adminBg = Color(0xFF151525);
const _adminCard = Color(0xFF1C1C32);
const _adminAccent = Color(0xFF7C5CFC);
const _adminText = Color(0xFFE0E0F0);
const _adminTextDim = Color(0xFF8888AA);
const _adminGreen = Color(0xFF4CAF50);
const _adminRed = Color(0xFFEF5350);
const _adminOrange = Color(0xFFFF9800);
const _adminBlue = Color(0xFF42A5F5);

// ═══════════════════════════════════════════════════════════════════════════
// APP ROOT
// ═══════════════════════════════════════════════════════════════════════════
class AdminApp extends StatelessWidget {
  const AdminApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Salaam S2 Admin',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: _adminBg,
          colorScheme: ColorScheme.dark(
            primary: _adminAccent,
            surface: _adminCard,
          ),
          useMaterial3: true,
          cardColor: _adminCard,
          appBarTheme: const AppBarTheme(
            backgroundColor: _adminDark,
            foregroundColor: _adminText,
            elevation: 0,
          ),
        ),
        home: const AdminHome(),
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// ADMIN HOME - Responsive Navigation (Drawer on mobile, Sidebar on desktop)
// ═══════════════════════════════════════════════════════════════════════════
class AdminHome extends StatefulWidget {
  const AdminHome({super.key});
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _currentIdx = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final _pages = const [
    DashboardPage(),
    PostsPage(),
    UsersPage(),
    AppUpdatePage(),
    BroadcastPage(),
  ];

  final _navItems = const [
    {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
    {'icon': Icons.article_rounded, 'label': 'Posts'},
    {'icon': Icons.people_rounded, 'label': 'Users'},
    {'icon': Icons.system_update_rounded, 'label': 'Update'},
    {'icon': Icons.campaign_rounded, 'label': 'Broadcast'},
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 768;

    if (isWide) {
      return Scaffold(
        key: _scaffoldKey,
        body: Row(children: [
          _sideNav(),
          Expanded(child: _pages[_currentIdx]),
        ]),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _adminAccent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.admin_panel_settings_rounded,
                color: _adminAccent, size: 18),
          ),
          const SizedBox(width: 8),
          const Text('Salaam S2 Admin',
              style: TextStyle(
                  color: _adminAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
        ]),
        backgroundColor: _adminDark,
      ),
      drawer: Drawer(
        backgroundColor: _adminDark,
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _adminAccent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.admin_panel_settings_rounded,
                      color: _adminAccent, size: 24),
                ),
                const SizedBox(width: 10),
                const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Salaam S2',
                          style: TextStyle(
                              color: _adminAccent,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      Text('Admin Panel',
                          style:
                              TextStyle(color: _adminTextDim, fontSize: 11)),
                    ]),
              ]),
            ),
            const SizedBox(height: 24),
            ...List.generate(
                _navItems.length,
                (i) => _drawerTile(
                    _navItems[i]['icon'] as IconData,
                    _navItems[i]['label'] as String,
                    i)),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('v3.0 Admin',
                  style: TextStyle(
                      color: _adminTextDim.withOpacity(0.5), fontSize: 11)),
            ),
          ]),
        ),
      ),
      body: _pages[_currentIdx],
    );
  }

  Widget _drawerTile(IconData icon, String label, int idx) {
    final active = _currentIdx == idx;
    return GestureDetector(
      onTap: () {
        setState(() => _currentIdx = idx);
        Navigator.pop(context);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: active ? _adminAccent.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: active
              ? Border.all(color: _adminAccent.withOpacity(0.3))
              : null,
        ),
        child: Row(children: [
          Icon(icon, color: active ? _adminAccent : _adminTextDim, size: 20),
          const SizedBox(width: 12),
          Text(label,
              style: TextStyle(
                  color: active ? _adminAccent : _adminTextDim,
                  fontSize: 14,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal)),
        ]),
      ),
    );
  }

  Widget _sideNav() => Container(
        width: 220,
        color: _adminDark,
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _adminAccent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.admin_panel_settings_rounded,
                      color: _adminAccent, size: 24),
                ),
                const SizedBox(width: 10),
                const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Salaam S2',
                          style: TextStyle(
                              color: _adminAccent,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      Text('Admin Panel',
                          style:
                              TextStyle(color: _adminTextDim, fontSize: 11)),
                    ]),
              ]),
            ),
            const SizedBox(height: 24),
            ...List.generate(
                _navItems.length,
                (i) => _navTile(
                    _navItems[i]['icon'] as IconData,
                    _navItems[i]['label'] as String,
                    i)),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('v3.0 Admin',
                  style: TextStyle(
                      color: _adminTextDim.withOpacity(0.5), fontSize: 11)),
            ),
          ]),
        ),
      );

  Widget _navTile(IconData icon, String label, int idx) {
    final active = _currentIdx == idx;
    return GestureDetector(
      onTap: () => setState(() => _currentIdx = idx),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: active ? _adminAccent.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: active
              ? Border.all(color: _adminAccent.withOpacity(0.3))
              : null,
        ),
        child: Row(children: [
          Icon(icon, color: active ? _adminAccent : _adminTextDim, size: 20),
          const SizedBox(width: 12),
          Text(label,
              style: TextStyle(
                  color: active ? _adminAccent : _adminTextDim,
                  fontSize: 14,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal)),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// DASHBOARD PAGE
// ═══════════════════════════════════════════════════════════════════════════
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _totalUsers = 0;
  int _activeUsers = 0;
  int _bannedUsers = 0;
  int _totalPosts = 0;
  int _todayNewUsers = 0;
  List<Map<String, dynamic>> _recentCopies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _loading = true);

    final users = await FirebaseHelper.get('users');
    if (users != null) {
      final today = DateTime.now().toIso8601String().split('T').first;
      int total = 0, active = 0, banned = 0, todayNew = 0;
      users.forEach((key, val) {
        if (val is Map) {
          total++;
          if (val['active'] == true) active++;
          if (val['banned'] == true) banned++;
          final reg = (val['registeredAt'] ?? '').toString();
          if (reg.startsWith(today)) todayNew++;
        }
      });
      _totalUsers = total;
      _activeUsers = active;
      _bannedUsers = banned;
      _todayNewUsers = todayNew;
    }

    final posts = await FirebaseHelper.get('posts');
    _totalPosts = posts?.length ?? 0;

    final copies = await FirebaseHelper.get('analytics/copies');
    if (copies != null) {
      final list = <Map<String, dynamic>>[];
      copies.forEach((key, val) {
        if (val is Map) {
          list.add({'id': key, ...val.cast<String, dynamic>()});
        }
      });
      list.sort((a, b) => (b['timestamp'] ?? '')
          .toString()
          .compareTo((a['timestamp'] ?? '').toString()));
      _recentCopies = list.take(20).toList();
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _adminBg,
        appBar: AppBar(
          title: const Text('Dashboard',
              style: TextStyle(fontWeight: FontWeight.bold)),
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
                onPressed: _loadDashboard,
                icon: const Icon(Icons.refresh_rounded)),
          ],
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: _adminAccent))
            : RefreshIndicator(
                onRefresh: _loadDashboard,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            _statCard('Total Users', '$_totalUsers',
                                Icons.people_rounded, _adminBlue),
                            _statCard('Active', '$_activeUsers',
                                Icons.check_circle_rounded, _adminGreen),
                            _statCard('Banned', '$_bannedUsers',
                                Icons.block_rounded, _adminRed),
                            _statCard('New Today', '$_todayNewUsers',
                                Icons.person_add_rounded, _adminOrange),
                            _statCard('Total Posts', '$_totalPosts',
                                Icons.article_rounded, _adminAccent),
                          ],
                        ),
                        const SizedBox(height: 28),
                        const Text('Recent Text Copies',
                            style: TextStyle(
                                color: _adminText,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        if (_recentCopies.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                                color: _adminCard,
                                borderRadius: BorderRadius.circular(12)),
                            child: const Center(
                                child: Text('No copy activity yet',
                                    style: TextStyle(color: _adminTextDim))),
                          )
                        else
                          ..._recentCopies.map((c) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                    color: _adminCard,
                                    borderRadius: BorderRadius.circular(10)),
                                child: Row(children: [
                                  Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                          color:
                                              _adminAccent.withOpacity(0.12),
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      child: const Icon(Icons.copy_rounded,
                                          color: _adminAccent, size: 16)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                        Text(
                                            c['text']?.toString() ??
                                                'Unknown',
                                            style: const TextStyle(
                                                color: _adminText,
                                                fontSize: 13),
                                            maxLines: 1,
                                            overflow:
                                                TextOverflow.ellipsis),
                                        const SizedBox(height: 2),
                                        Text(
                                            'User: ${c['userKey'] ?? 'Unknown'}',
                                            style: const TextStyle(
                                                color: _adminTextDim,
                                                fontSize: 11)),
                                      ])),
                                  Text(
                                      _formatTime(
                                          c['timestamp']?.toString() ?? ''),
                                      style: const TextStyle(
                                          color: _adminTextDim,
                                          fontSize: 10)),
                                ]),
                              )),
                      ]),
                ),
              ),
      );

  Widget _statCard(
          String label, String value, IconData icon, Color color) =>
      Container(
        width: 180,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _adminCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 20)),
            const Spacer(),
          ]),
          const SizedBox(height: 14),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(color: _adminTextDim, fontSize: 12)),
        ]),
      );

  String _formatTime(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// POSTS PAGE - Create & Manage Text Posts
// ═══════════════════════════════════════════════════════════════════════════
class PostsPage extends StatefulWidget {
  const PostsPage({super.key});
  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  List<Map<String, dynamic>> _posts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    setState(() => _loading = true);
    final data = await FirebaseHelper.get('posts');
    if (data != null) {
      final list = <Map<String, dynamic>>[];
      data.forEach((key, value) {
        if (value is Map) {
          list.add({'id': key, ...value.cast<String, dynamic>()});
        }
      });
      list.sort((a, b) => (b['createdAt'] ?? '')
          .toString()
          .compareTo((a['createdAt'] ?? '').toString()));
      _posts = list;
    }
    setState(() => _loading = false);
  }

  void _showCreatePost() {
    final textCtrl = TextEditingController();
    final keywordsCtrl = TextEditingController();
    final categoryCtrl = TextEditingController(text: '#Random');

    showDialog(
        context: context,
        builder: (dialogCtx) => AlertDialog(
              backgroundColor: _adminCard,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text('Create Post',
                  style: TextStyle(
                      color: _adminAccent, fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: 400,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: textCtrl,
                      maxLines: 5,
                      style: const TextStyle(color: _adminText),
                      decoration: _inputDecor('Post Text')),
                  const SizedBox(height: 12),
                  TextField(
                      controller: keywordsCtrl,
                      style: const TextStyle(color: _adminText),
                      decoration: _inputDecor(
                          'Keywords (#salaam #bio #love)')),
                  const SizedBox(height: 12),
                  TextField(
                      controller: categoryCtrl,
                      style: const TextStyle(color: _adminText),
                      decoration: _inputDecor('Category (#Random)')),
                ]),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogCtx),
                    child: const Text('Cancel',
                        style: TextStyle(color: _adminTextDim))),
                ElevatedButton(
                    onPressed: () async {
                      final text = textCtrl.text.trim();
                      if (text.isEmpty) return;
                      final ok = await FirebaseHelper.post('posts', {
                        'text': text,
                        'keywords': keywordsCtrl.text.trim(),
                        'category': categoryCtrl.text.trim(),
                        'createdAt': DateTime.now().toIso8601String(),
                      });
                      if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                      if (ok != null) {
                        _loadPosts();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Post created!'),
                                  backgroundColor: _adminGreen,
                                  behavior: SnackBarBehavior.floating));
                        }
                      } else {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Failed to create post!'),
                                  backgroundColor: _adminRed,
                                  behavior: SnackBarBehavior.floating));
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: _adminAccent),
                    child: const Text('Create',
                        style: TextStyle(color: Colors.white))),
              ],
            ));
  }

  Future<void> _deletePost(String id) async {
    final ok = await FirebaseHelper.delete('posts/$id');
    if (ok) {
      _loadPosts();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Post deleted!'),
            backgroundColor: _adminGreen,
            behavior: SnackBarBehavior.floating));
      }
    }
  }

  InputDecoration _inputDecor(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _adminTextDim, fontSize: 13),
        filled: true,
        fillColor: _adminBg,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _adminAccent)),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _adminBg,
        appBar: AppBar(
          title: const Text('Posts',
              style: TextStyle(fontWeight: FontWeight.bold)),
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
                onPressed: _loadPosts,
                icon: const Icon(Icons.refresh_rounded)),
            const SizedBox(width: 8),
            ElevatedButton.icon(
                onPressed: _showCreatePost,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Create Post'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: _adminAccent,
                    foregroundColor: Colors.white)),
            const SizedBox(width: 16),
          ],
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: _adminAccent))
            : _posts.isEmpty
                ? const Center(
                    child: Text('No posts yet',
                        style: TextStyle(color: _adminTextDim, fontSize: 16)))
                : RefreshIndicator(
                    onRefresh: _loadPosts,
                    child: ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: _posts.length,
                        itemBuilder: (_, i) {
                          final post = _posts[i];
                          final text = post['text']?.toString() ?? '';
                          final date = post['createdAt']?.toString() ?? '';
                          final dateStr = date.isNotEmpty
                              ? DateTime.tryParse(date)
                                      ?.toLocal()
                                      .toString()
                                      .split('.')
                                      .first ??
                                  date
                              : 'Unknown';
                          final category =
                              post['category']?.toString() ?? '#Random';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                color: _adminCard,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: _adminAccent.withOpacity(0.1))),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                            color: _adminAccent
                                                .withOpacity(0.12),
                                            borderRadius:
                                                BorderRadius.circular(6)),
                                        child: Text(category,
                                            style: const TextStyle(
                                                color: _adminAccent,
                                                fontSize: 11,
                                                fontWeight:
                                                    FontWeight.bold))),
                                    const Spacer(),
                                    Text(dateStr,
                                        style: const TextStyle(
                                            color: _adminTextDim,
                                            fontSize: 11)),
                                    const SizedBox(width: 8),
                                    IconButton(
                                        onPressed: () =>
                                            _deletePost(post['id']),
                                        icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: _adminRed,
                                            size: 18),
                                        visualDensity: VisualDensity.compact),
                                  ]),
                                  const SizedBox(height: 10),
                                  Text(text,
                                      style: const TextStyle(
                                          color: _adminText,
                                          fontSize: 14,
                                          height: 1.4)),
                                  if (post['keywords'] != null &&
                                      post['keywords']
                                          .toString()
                                          .trim()
                                          .isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(post['keywords'].toString(),
                                        style: const TextStyle(
                                            color: _adminTextDim,
                                            fontSize: 11)),
                                  ],
                                ]),
                          );
                        }),
                  ),
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// USERS PAGE - User & Key Management (with Generate Key)
// ═══════════════════════════════════════════════════════════════════════════
class UsersPage extends StatefulWidget {
  const UsersPage({super.key});
  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _filteredUsers = [];
  final _searchCtrl = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _searchCtrl.addListener(_filterUsers);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() => _loading = true);
    final data = await FirebaseHelper.get('users');
    if (data != null) {
      final list = <Map<String, dynamic>>[];
      data.forEach((key, value) {
        if (value is Map) {
          list.add({'id': key, ...value.cast<String, dynamic>()});
        }
      });
      list.sort((a, b) => (b['registeredAt'] ?? '')
          .toString()
          .compareTo((a['registeredAt'] ?? '').toString()));
      _users = list;
      _filteredUsers = list;
    }
    setState(() => _loading = false);
  }

  void _filterUsers() {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => _filteredUsers = _users);
      return;
    }
    setState(() {
      _filteredUsers = _users.where((u) {
        final key = (u['key'] ?? '').toString().toLowerCase();
        final name = (u['name'] ?? '').toString().toLowerCase();
        return key.contains(q) || name.contains(q);
      }).toList();
    });
  }

  Future<void> _toggleActive(String key, bool current) async {
    final ok = await FirebaseHelper.put('users/$key/active', !current);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(current ? 'User deactivated' : 'User activated!'),
          backgroundColor: current ? _adminOrange : _adminGreen,
          behavior: SnackBarBehavior.floating));
    }
    _loadUsers();
  }

  Future<void> _banUser(String key) async {
    final msgCtrl = TextEditingController();
    showDialog(
        context: context,
        builder: (dialogCtx) => AlertDialog(
              backgroundColor: _adminCard,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text('Ban User',
                  style: TextStyle(
                      color: _adminRed, fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: 350,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('Key: $key',
                      style: const TextStyle(
                          color: _adminTextDim, fontSize: 12)),
                  const SizedBox(height: 12),
                  TextField(
                      controller: msgCtrl,
                      maxLines: 3,
                      style: const TextStyle(color: _adminText),
                      decoration: InputDecoration(
                        hintText: 'Ban message (shown to user)',
                        hintStyle: const TextStyle(
                            color: _adminTextDim, fontSize: 13),
                        filled: true,
                        fillColor: _adminBg,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none),
                      )),
                ]),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogCtx),
                    child: const Text('Cancel',
                        style: TextStyle(color: _adminTextDim))),
                ElevatedButton(
                    onPressed: () async {
                      await FirebaseHelper.put('users/$key/banned', true);
                      await FirebaseHelper.put('users/$key/active', false);
                      await FirebaseHelper.put('users/$key/banMessage',
                          msgCtrl.text.trim().isEmpty
                              ? 'You have been banned by admin.'
                              : msgCtrl.text.trim());
                      if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                      _loadUsers();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('User banned!'),
                                backgroundColor: _adminRed,
                                behavior: SnackBarBehavior.floating));
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: _adminRed),
                    child: const Text('Ban User',
                        style: TextStyle(color: Colors.white))),
              ],
            ));
  }

  Future<void> _unbanUser(String key) async {
    await FirebaseHelper.put('users/$key/banned', false);
    await FirebaseHelper.put('users/$key/banMessage', '');
    _loadUsers();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('User unbanned!'),
          backgroundColor: _adminGreen,
          behavior: SnackBarBehavior.floating));
    }
  }

  void _showAddKey() {
    final keyCtrl = TextEditingController();
    showDialog(
        context: context,
        builder: (dialogCtx) => StatefulBuilder(
              builder: (stCtx, setDialogState) => AlertDialog(
                backgroundColor: _adminCard,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                title: const Text('Add & Activate Key',
                    style: TextStyle(
                        color: _adminAccent, fontWeight: FontWeight.bold)),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                        controller: keyCtrl,
                        style: const TextStyle(color: _adminText),
                        decoration: InputDecoration(
                          hintText: 'Enter key (e.g., SALAAM-ABC123)',
                          hintStyle: const TextStyle(
                              color: _adminTextDim, fontSize: 13),
                          filled: true,
                          fillColor: _adminBg,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: _adminAccent)),
                        )),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          setDialogState(() {
                            keyCtrl.text = _generateKey();
                          });
                        },
                        icon: const Icon(Icons.auto_awesome_rounded,
                            size: 16, color: _adminAccent),
                        label: const Text('Generate Random Key',
                            style: TextStyle(
                                color: _adminAccent, fontSize: 13)),
                        style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: _adminAccent),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10))),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      child: const Text('Cancel',
                          style: TextStyle(color: _adminTextDim))),
                  ElevatedButton(
                      onPressed: () async {
                        final key = keyCtrl.text.trim();
                        if (key.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Key cannot be empty!'),
                                  backgroundColor: _adminRed,
                                  behavior: SnackBarBehavior.floating));
                          return;
                        }
                        final ok = await FirebaseHelper.put('users/$key', {
                          'key': key,
                          'name': 'Manual',
                          'active': true,
                          'banned': false,
                          'banMessage': '',
                          'registeredAt':
                              DateTime.now().toIso8601String(),
                          'lastSeen': DateTime.now().toIso8601String(),
                        });
                        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                        if (ok) {
                          _loadUsers();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text('Key "$key" added & activated!'),
                                    backgroundColor: _adminGreen,
                                    behavior: SnackBarBehavior.floating));
                          }
                        } else {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'Failed to save key! Check network.'),
                                    backgroundColor: _adminRed,
                                    behavior: SnackBarBehavior.floating));
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: _adminAccent),
                      child: const Text('Add & Activate',
                          style: TextStyle(color: Colors.white))),
                ],
              ),
            ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _adminBg,
        appBar: AppBar(
          title: const Text('User Management',
              style: TextStyle(fontWeight: FontWeight.bold)),
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
                onPressed: _loadUsers,
                icon: const Icon(Icons.refresh_rounded)),
            const SizedBox(width: 8),
            ElevatedButton.icon(
                onPressed: _showAddKey,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Key'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: _adminAccent,
                    foregroundColor: Colors.white)),
            const SizedBox(width: 16),
          ],
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: _adminText, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search by key or name...',
                  hintStyle:
                      const TextStyle(color: _adminTextDim, fontSize: 13),
                  prefixIcon: const Icon(Icons.search,
                      color: _adminTextDim, size: 20),
                  filled: true,
                  fillColor: _adminCard,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none),
                )),
          ),
          Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: _adminAccent))
                  : _filteredUsers.isEmpty
                      ? const Center(
                          child: Text('No users found',
                              style: TextStyle(
                                  color: _adminTextDim, fontSize: 16)))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 8),
                          itemCount: _filteredUsers.length,
                          itemBuilder: (_, i) {
                            final user = _filteredUsers[i];
                            final key =
                                (user['key'] ?? user['id'] ?? '').toString();
                            final name =
                                (user['name'] ?? 'Unknown').toString();
                            final active = user['active'] == true;
                            final banned = user['banned'] == true;
                            final dateStr = (user['registeredAt'] ?? '')
                                        .toString()
                                        .isNotEmpty
                                    ? DateTime.tryParse(
                                                user['registeredAt']
                                                    .toString())
                                            ?.toLocal()
                                            .toString()
                                            .split('.')
                                            .first ??
                                        ''
                                    : '';

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                  color: _adminCard,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: banned
                                          ? _adminRed.withOpacity(0.3)
                                          : active
                                              ? _adminGreen.withOpacity(0.2)
                                              : Colors.transparent)),
                              child: Row(children: [
                                Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                        color: (banned
                                                ? _adminRed
                                                : active
                                                    ? _adminGreen
                                                    : _adminTextDim)
                                            .withOpacity(0.12),
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    child: Icon(Icons.person_rounded,
                                        color: banned
                                            ? _adminRed
                                            : active
                                                ? _adminGreen
                                                : _adminTextDim,
                                        size: 20)),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Row(children: [
                                        Expanded(
                                            child: Text(key,
                                                style: const TextStyle(
                                                    color: _adminText,
                                                    fontSize: 13,
                                                    fontWeight:
                                                        FontWeight.bold),
                                                overflow: TextOverflow
                                                    .ellipsis)),
                                        const SizedBox(width: 8),
                                        Container(
                                            padding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2),
                                            decoration: BoxDecoration(
                                                color: banned
                                                    ? _adminRed
                                                        .withOpacity(0.12)
                                                    : active
                                                        ? _adminGreen
                                                            .withOpacity(
                                                                0.12)
                                                        : _adminTextDim
                                                            .withOpacity(
                                                                0.12),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        4)),
                                            child: Text(
                                                banned
                                                    ? 'BANNED'
                                                    : active
                                                        ? 'ACTIVE'
                                                        : 'INACTIVE',
                                                style: TextStyle(
                                                    color: banned
                                                        ? _adminRed
                                                        : active
                                                            ? _adminGreen
                                                            : _adminTextDim,
                                                    fontSize: 9,
                                                    fontWeight:
                                                        FontWeight
                                                            .bold))),
                                      ]),
                                      const SizedBox(height: 2),
                                      Text('Name: $name  |  $dateStr',
                                          style: const TextStyle(
                                              color: _adminTextDim,
                                              fontSize: 11)),
                                    ])),
                                IconButton(
                                    onPressed: () =>
                                        _toggleActive(key, active),
                                    icon: Icon(
                                        active
                                            ? Icons.toggle_on_rounded
                                            : Icons.toggle_off_rounded,
                                        color: active
                                            ? _adminGreen
                                            : _adminTextDim,
                                        size: 28),
                                    tooltip: active
                                        ? 'Deactivate'
                                        : 'Activate'),
                                IconButton(
                                    onPressed: () {
                                      Clipboard.setData(
                                          ClipboardData(text: key));
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content:
                                                  Text('Key copied!'),
                                              behavior: SnackBarBehavior
                                                  .floating));
                                    },
                                    icon: const Icon(Icons.copy_rounded,
                                        color: _adminTextDim, size: 18),
                                    tooltip: 'Copy Key'),
                                IconButton(
                                    onPressed: banned
                                        ? () => _unbanUser(key)
                                        : () => _banUser(key),
                                    icon: Icon(
                                        banned
                                            ? Icons
                                                .lock_open_rounded
                                            : Icons.block_rounded,
                                        color: banned
                                            ? _adminGreen
                                            : _adminRed,
                                        size: 18),
                                    tooltip:
                                        banned ? 'Unban' : 'Ban'),
                              ]),
                            );
                          })),
        ]),
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// APP UPDATE PAGE
// ═══════════════════════════════════════════════════════════════════════════
class AppUpdatePage extends StatefulWidget {
  const AppUpdatePage({super.key});
  @override
  State<AppUpdatePage> createState() => _AppUpdatePageState();
}

class _AppUpdatePageState extends State<AppUpdatePage> {
  final _infoCtrl = TextEditingController();
  final _linkCtrl = TextEditingController();
  bool _loading = true;
  bool _hasUpdate = false;

  @override
  void initState() {
    super.initState();
    _loadUpdate();
  }

  @override
  void dispose() {
    _infoCtrl.dispose();
    _linkCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUpdate() async {
    setState(() => _loading = true);
    final data = await FirebaseHelper.get('appUpdate');
    if (data != null) {
      _infoCtrl.text = data['info']?.toString() ?? '';
      _linkCtrl.text = data['link']?.toString() ?? '';
      _hasUpdate = true;
    } else {
      _hasUpdate = false;
    }
    setState(() => _loading = false);
  }

  Future<void> _saveUpdate() async {
    if (_infoCtrl.text.trim().isEmpty || _linkCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please fill both fields!'),
          backgroundColor: _adminRed,
          behavior: SnackBarBehavior.floating));
      return;
    }
    final ok = await FirebaseHelper.put('appUpdate', {
      'info': _infoCtrl.text.trim(),
      'link': _linkCtrl.text.trim(),
      'updatedAt': DateTime.now().toIso8601String(),
    });
    if (ok) {
      setState(() => _hasUpdate = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Update saved! Users will see it.'),
            backgroundColor: _adminGreen,
            behavior: SnackBarBehavior.floating));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Failed to save update!'),
            backgroundColor: _adminRed,
            behavior: SnackBarBehavior.floating));
      }
    }
  }

  Future<void> _deleteUpdate() async {
    final ok = await FirebaseHelper.delete('appUpdate');
    if (ok) {
      _infoCtrl.clear();
      _linkCtrl.clear();
      setState(() => _hasUpdate = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Update removed!'),
            backgroundColor: _adminGreen,
            behavior: SnackBarBehavior.floating));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _adminBg,
        appBar: AppBar(
          title: const Text('App Update',
              style: TextStyle(fontWeight: FontWeight.bold)),
          automaticallyImplyLeading: false,
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: _adminAccent))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                            color: _adminCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: _adminAccent.withOpacity(0.2))),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                        color:
                                            _adminAccent.withOpacity(0.12),
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    child: const Icon(
                                        Icons.system_update_rounded,
                                        color: _adminAccent,
                                        size: 24)),
                                const SizedBox(width: 12),
                                Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text('Force Update',
                                          style: TextStyle(
                                              color: _adminText,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold)),
                                      Text(
                                          _hasUpdate
                                              ? 'Update is active'
                                              : 'No update configured',
                                          style: TextStyle(
                                              color: _hasUpdate
                                                  ? _adminGreen
                                                  : _adminTextDim,
                                              fontSize: 12)),
                                    ]),
                              ]),
                              const SizedBox(height: 20),
                              TextField(
                                  controller: _infoCtrl,
                                  maxLines: 3,
                                  style: const TextStyle(color: _adminText),
                                  decoration: InputDecoration(
                                    hintText:
                                        'Update info (shown to users)',
                                    hintStyle: const TextStyle(
                                        color: _adminTextDim, fontSize: 13),
                                    filled: true,
                                    fillColor: _adminBg,
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                            color: _adminAccent)),
                                  )),
                              const SizedBox(height: 12),
                              TextField(
                                  controller: _linkCtrl,
                                  style: const TextStyle(color: _adminText),
                                  decoration: InputDecoration(
                                    hintText: 'Download link (APK URL)',
                                    hintStyle: const TextStyle(
                                        color: _adminTextDim, fontSize: 13),
                                    filled: true,
                                    fillColor: _adminBg,
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        borderSide: BorderSide.none),
                                    focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                            color: _adminAccent)),
                                  )),
                              const SizedBox(height: 16),
                              Row(children: [
                                Expanded(
                                    child: ElevatedButton.icon(
                                        onPressed: _saveUpdate,
                                        icon: const Icon(
                                            Icons.save_rounded,
                                            size: 18),
                                        label: const Text('Save Update',
                                            style: TextStyle(
                                                fontWeight:
                                                    FontWeight.bold)),
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: _adminAccent,
                                            foregroundColor: Colors.white,
                                            padding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 14),
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        10))))),
                                if (_hasUpdate) ...[
                                  const SizedBox(width: 12),
                                  Expanded(
                                      child: OutlinedButton.icon(
                                          onPressed: _deleteUpdate,
                                          icon: const Icon(
                                              Icons
                                                  .delete_outline_rounded,
                                              size: 18,
                                              color: _adminRed),
                                          label: const Text(
                                              'Remove Update',
                                              style: TextStyle(
                                                  color: _adminRed,
                                                  fontWeight:
                                                      FontWeight.bold)),
                                          style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                  color: _adminRed),
                                              padding: const EdgeInsets
                                                  .symmetric(vertical: 14),
                                              shape:
                                                  RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius
                                                              .circular(
                                                                  10))))),
                                ],
                              ]),
                            ]),
                      ),
                    ]),
              ),
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// BROADCAST PAGE
// ═══════════════════════════════════════════════════════════════════════════
class BroadcastPage extends StatefulWidget {
  const BroadcastPage({super.key});
  @override
  State<BroadcastPage> createState() => _BroadcastPageState();
}

class _BroadcastPageState extends State<BroadcastPage> {
  final _msgCtrl = TextEditingController();
  bool _sending = false;
  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final data = await FirebaseHelper.get('broadcasts');
    if (data != null) {
      final list = <Map<String, dynamic>>[];
      data.forEach((key, value) {
        if (value is Map) {
          list.add({'id': key, ...value.cast<String, dynamic>()});
        }
      });
      list.sort((a, b) => (b['timestamp'] ?? '')
          .toString()
          .compareTo((a['timestamp'] ?? '').toString()));
      setState(() => _history = list);
    }
  }

  Future<void> _sendBroadcast() async {
    final msg = _msgCtrl.text.trim();
    if (msg.isEmpty) return;

    setState(() => _sending = true);

    await FirebaseHelper.post('broadcasts', {
      'message': msg,
      'timestamp': DateTime.now().toIso8601String(),
      'sentBy': 'Admin',
    });

    await FirebaseHelper.post('notifications', {
      'message': 'Broadcast: $msg',
      'timestamp': DateTime.now().toIso8601String(),
      'type': 'broadcast',
    });

    _msgCtrl.clear();
    setState(() => _sending = false);
    _loadHistory();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Broadcast sent to all active users!'),
          backgroundColor: _adminGreen,
          behavior: SnackBarBehavior.floating));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _adminBg,
        appBar: AppBar(
          title: const Text('Broadcast',
              style: TextStyle(fontWeight: FontWeight.bold)),
          automaticallyImplyLeading: false,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      color: _adminCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: _adminAccent.withOpacity(0.2))),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                  color: _adminAccent.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(10)),
                              child: const Icon(
                                  Icons.campaign_rounded,
                                  color: _adminAccent,
                                  size: 24)),
                          const SizedBox(width: 12),
                          const Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text('Send Broadcast',
                                    style: TextStyle(
                                        color: _adminText,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                                Text(
                                    'Message will be sent to all active users',
                                    style: TextStyle(
                                        color: _adminTextDim,
                                        fontSize: 12)),
                              ]),
                        ]),
                        const SizedBox(height: 16),
                        TextField(
                            controller: _msgCtrl,
                            maxLines: 4,
                            style: const TextStyle(color: _adminText),
                            decoration: InputDecoration(
                              hintText: 'Type your broadcast message...',
                              hintStyle: const TextStyle(
                                  color: _adminTextDim, fontSize: 13),
                              filled: true,
                              fillColor: _adminBg,
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                      color: _adminAccent)),
                            )),
                        const SizedBox(height: 14),
                        SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                                onPressed: _sending ? null : _sendBroadcast,
                                icon: _sending
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2))
                                    : const Icon(Icons.send_rounded,
                                        size: 18),
                                label: Text(
                                    _sending ? 'Sending...' : 'Send Broadcast',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: _adminAccent,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10))))),
                      ]),
                ),
                const SizedBox(height: 28),
                const Text('Broadcast History',
                    style: TextStyle(
                        color: _adminText,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (_history.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: _adminCard,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Center(
                        child: Text('No broadcasts sent yet',
                            style: TextStyle(
                                color: _adminTextDim, fontSize: 14))),
                  )
                else
                  ..._history.map((b) {
                    final ts = b['timestamp']?.toString() ?? '';
                    final dateStr = ts.isNotEmpty
                        ? DateTime.tryParse(ts)
                                ?.toLocal()
                                .toString()
                                .split('.')
                                .first ??
                            ts
                        : 'Unknown';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: _adminCard,
                          borderRadius: BorderRadius.circular(10)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              const Icon(Icons.campaign_rounded,
                                  color: _adminAccent, size: 16),
                              const SizedBox(width: 8),
                              Text(dateStr,
                                  style: const TextStyle(
                                      color: _adminTextDim,
                                      fontSize: 11)),
                              const Spacer(),
                              Text(
                                  'By ${b['sentBy'] ?? 'Admin'}',
                                  style: const TextStyle(
                                      color: _adminTextDim,
                                      fontSize: 11)),
                            ]),
                            const SizedBox(height: 8),
                            Text(b['message']?.toString() ?? '',
                                style: const TextStyle(
                                    color: _adminText,
                                    fontSize: 14,
                                    height: 1.4)),
                          ]),
                    );
                  }),
              ]),
        ),
      );
}
