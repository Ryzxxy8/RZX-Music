// Flutter's stable SDK still provides the Material widgets used by this app.
// The SDK currently marks this library as deprecated; keep the supported import
// until the documented replacement is available in the project's dependencies.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: RzxMusicApp()));
}

const _background = Color(0xFF080B12);
const _surface = Color(0xFF121826);
const _surfaceAlt = Color(0xFF1A2435);
const _blue = Color(0xFF3D8BFF);
const _muted = Color(0xFF98A6BA);

class RzxMusicApp extends StatelessWidget {
  const RzxMusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RZX Music',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _background,
        colorScheme: const ColorScheme.dark(
          primary: _blue,
          surface: _surface,
          onSurface: Colors.white,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: _background,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: _surface,
          indicatorColor: _blue.withValues(alpha: 0.18),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected) ? _blue : _muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _pages = [
    HomeScreen(),
    SearchScreen(),
    LibraryScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _index, children: _pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: Icon(Icons.library_music_outlined),
            selectedIcon: Icon(Icons.library_music),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        Row(
          children: [
            const Icon(Icons.graphic_eq, color: _blue, size: 30),
            const SizedBox(width: 9),
            const Text(
              'RZX MUSIC',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.2,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: _muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Text(
          'YOUR MUSIC,\\nYOUR WORLD.',
          style: TextStyle(
            fontSize: 31,
            height: 1.12,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Discover music and videos you love.',
          style: TextStyle(color: _muted, fontSize: 14),
        ),
        const SizedBox(height: 24),
        const _SearchPrompt(),
        const SizedBox(height: 30),
        const _SectionTitle(title: 'Discover', action: 'Explore'),
        const SizedBox(height: 14),
        const _FeatureCard(),
        const SizedBox(height: 28),
        const _SectionTitle(title: 'Browse by mood'),
        const SizedBox(height: 14),
        const Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _MoodChip(label: 'Chill', icon: Icons.nightlight_round),
            _MoodChip(label: 'Focus', icon: Icons.bolt),
            _MoodChip(label: 'Energy', icon: Icons.flash_on),
            _MoodChip(label: 'Acoustic', icon: Icons.music_note),
          ],
        ),
        const SizedBox(height: 28),
        const _SectionTitle(title: 'Made for discovery'),
        const SizedBox(height: 8),
        const Text(
          'Search YouTube to find your next favorite track.',
          style: TextStyle(color: _muted, height: 1.5),
        ),
        const SizedBox(height: 22),
        const _MiniPlayer(),
      ],
    );
  }
}

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Search',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        const Text(
          'Find songs, artists and music videos.',
          style: TextStyle(color: _muted),
        ),
        const SizedBox(height: 22),
        TextField(
          decoration: InputDecoration(
            hintText: 'Search music on YouTube',
            prefixIcon: const Icon(Icons.search, color: _blue),
            filled: true,
            fillColor: _surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const _EmptyState(
          icon: Icons.travel_explore,
          title: 'Ready to discover?',
          message:
              'YouTube search will be connected in the next development step.',
        ),
      ],
    );
  }
}

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Text(
          'Your Library',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
        ),
        SizedBox(height: 8),
        Text(
          'Your saved music videos and playlists.',
          style: TextStyle(color: _muted),
        ),
        SizedBox(height: 28),
        _EmptyState(
          icon: Icons.library_music_outlined,
          title: 'Your library is waiting',
          message: 'Save videos and build playlists as you discover music.',
        ),
      ],
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Text(
          'Settings',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
        ),
        SizedBox(height: 22),
        _SettingsTile(
          icon: Icons.palette_outlined,
          title: 'Appearance',
          subtitle: 'Modern Dark',
        ),
        _SettingsTile(
          icon: Icons.language,
          title: 'Language',
          subtitle: 'English · Myanmar (planned)',
        ),
        _SettingsTile(
          icon: Icons.privacy_tip_outlined,
          title: 'Privacy',
          subtitle: 'How RZX Music uses data',
        ),
        _SettingsTile(
          icon: Icons.info_outline,
          title: 'About RZX Music',
          subtitle: 'Version 0.1.0 · Early preview',
        ),
        SizedBox(height: 18),
        Text(
          'Playback uses the supported YouTube embedded player. YouTube content is not downloaded or converted to audio.',
          style: TextStyle(color: _muted, height: 1.5, fontSize: 12),
        ),
      ],
    );
  }
}

class _SearchPrompt extends StatelessWidget {
  const _SearchPrompt();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: const Row(
        children: [
          Icon(Icons.search, color: _blue),
          SizedBox(width: 12),
          Text(
            'What do you want to hear?',
            style: TextStyle(color: _muted),
          ),
          Spacer(),
          Icon(Icons.arrow_forward_ios, size: 14, color: _muted),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 176,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF173D75),
            Color(0xFF101827),
            Color(0xFF111827),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.equalizer_rounded, color: Colors.white, size: 30),
          Spacer(),
          Text(
            'THE SOUND OF NOW',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Discover something\\nnew today.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.action});
  final String title;
  final String? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const Spacer(),
        if (action != null)
          Text(
            action!,
            style: const TextStyle(color: _blue, fontWeight: FontWeight.w600),
          ),
      ],
    );
  }
}

class _MoodChip extends StatelessWidget {
  const _MoodChip({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16, color: _blue),
      label: Text(label),
      backgroundColor: _surface,
      side: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    );
  }
}

class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surfaceAlt,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.music_note, color: Colors.white),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nothing playing yet',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 3),
                Text(
                  'Discover music to get started',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          Icon(Icons.play_arrow_rounded, color: _muted, size: 28),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: _blue, size: 38),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 5),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: _blue),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: _muted, fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right, color: _muted),
    );
  }
}
