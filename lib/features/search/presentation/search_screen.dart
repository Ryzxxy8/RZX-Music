// Flutter stable currently provides the Material widgets used by this screen.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/youtube_search_repository.dart';
import '../domain/youtube_video.dart';
import '../../player/presentation/video_player_screen.dart';

const _searchBlue = Color(0xFF3D8BFF);
const _searchSurface = Color(0xFF121826);
const _searchMuted = Color(0xFF98A6BA);

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.repository});

  final YouTubeSearchRepository? repository;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final YouTubeSearchRepository _repository;
  late final bool _ownsRepository;
  final _controller = TextEditingController();
  List<YouTubeVideo> _videos = const [];
  bool _isLoading = false;
  bool _hasSearched = false;
  String? _errorMessage;
  int _searchRequestId = 0;

  @override
  void initState() {
    super.initState();
    _ownsRepository = widget.repository == null;
    _repository = widget.repository ?? YouTubeSearchRepository();
  }

  @override
  void dispose() {
    // Invalidates any in-flight request so its completion cannot update state.
    _searchRequestId++;
    _controller.dispose();
    if (_ownsRepository) {
      _repository.close();
    }
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      return;
    }

    // Each search supersedes the previous one. Older responses are ignored.
    final requestId = ++_searchRequestId;
    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _errorMessage = null;
      _videos = const [];
    });

    try {
      final results = await _repository.search(query);
      if (!mounted || requestId != _searchRequestId) return;
      setState(() => _videos = results);
    } on YouTubeSearchException catch (error) {
      if (!mounted || requestId != _searchRequestId) return;
      setState(() => _errorMessage = error.message);
    } catch (_) {
      if (!mounted || requestId != _searchRequestId) return;
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
      });
    } finally {
      if (mounted && requestId == _searchRequestId) {
        setState(() => _isLoading = false);
      }
    }
  }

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
          style: TextStyle(color: _searchMuted),
        ),
        const SizedBox(height: 22),
        TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _search(),
          decoration: InputDecoration(
            hintText: 'Search music on YouTube',
            prefixIcon: const Icon(Icons.search, color: _searchBlue),
            suffixIcon: IconButton(
              tooltip: 'Search',
              onPressed: _search,
              icon: const Icon(Icons.arrow_forward_rounded),
            ),
            filled: true,
            fillColor: _searchSurface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_errorMessage != null)
          _SearchMessage(
            icon: Icons.wifi_off_rounded,
            title: 'Search unavailable',
            message: _errorMessage!,
          )
        else if (_hasSearched && _videos.isEmpty)
          const _SearchMessage(
            icon: Icons.search_off_rounded,
            title: 'No results found',
            message: 'Try another song, artist, or keyword.',
          )
        else if (_videos.isNotEmpty)
          ..._videos.map((video) => _VideoResultTile(video))
        else
          const _SearchMessage(
            icon: Icons.travel_explore,
            title: 'Ready to discover?',
            message: 'Search for a song, artist, or music video.',
          ),
      ],
    );
  }
}

class _VideoResultTile extends StatelessWidget {
  const _VideoResultTile(this.video);

  final YouTubeVideo video;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => VideoPlayerScreen(video: video),
          ),
        );
      },
      child: Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: _searchSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(16),
            ),
            child: SizedBox(
              width: 116,
              height: 82,
              child: Image.network(
                video.thumbnailUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const ColoredBox(
                  color: Color(0xFF202B3C),
                  child: Icon(Icons.music_video, color: _searchMuted),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    video.channelTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _searchMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      ),
    );
  }
}

class _SearchMessage extends StatelessWidget {
  const _SearchMessage({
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
        color: _searchSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: _searchBlue, size: 38),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _searchMuted, height: 1.5),
          ),
        ],
      ),
    );
  }
}
