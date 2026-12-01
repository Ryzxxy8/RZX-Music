// Flutter stable currently provides the Material widgets used by this screen.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../search/domain/youtube_video.dart';

const _playerBackground = Color(0xFF080B12);
const _playerSurface = Color(0xFF121826);
const _playerBlue = Color(0xFF3D8BFF);
const _playerMuted = Color(0xFF98A6BA);

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key, required this.video});

  final YouTubeVideo video;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.video.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _playerBackground,
      appBar: AppBar(
        title: const Text('Now Playing'),
        backgroundColor: _playerBackground,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: YoutubePlayer(
              controller: _controller,
              aspectRatio: 16 / 9,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            widget.video.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              height: 1.3,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.video.channelTitle,
            style: const TextStyle(color: _playerMuted, fontSize: 14),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _playerSurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.ondemand_video, color: _playerBlue),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Playback is provided by the official YouTube embedded player. YouTube controls, branding and ads remain available.',
                    style: TextStyle(
                      color: _playerMuted,
                      height: 1.5,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
