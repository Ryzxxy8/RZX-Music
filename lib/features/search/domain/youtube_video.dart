class YouTubeVideo {
  const YouTubeVideo({
    required this.videoId,
    required this.title,
    required this.channelTitle,
    required this.thumbnailUrl,
    this.publishedAt,
  });

  final String videoId;
  final String title;
  final String channelTitle;
  final String thumbnailUrl;
  final DateTime? publishedAt;

  factory YouTubeVideo.fromJson(Map<String, dynamic> json) {
    final videoId = json['videoId'];
    final title = json['title'];
    final channelTitle = json['channelTitle'];
    final thumbnailUrl = json['thumbnailUrl'];
    final thumbnailUri =
        thumbnailUrl is String ? Uri.tryParse(thumbnailUrl) : null;

    if (videoId is! String ||
        title is! String ||
        channelTitle is! String ||
        videoId.isEmpty ||
        thumbnailUri == null ||
        thumbnailUri.scheme != 'https' ||
        thumbnailUri.host.isEmpty ||
        thumbnailUri.userInfo.isNotEmpty) {
      throw const FormatException('Invalid YouTube search item.');
    }

    final publishedAtValue = json['publishedAt'];
    return YouTubeVideo(
      videoId: videoId,
      title: title,
      channelTitle: channelTitle,
      thumbnailUrl: thumbnailUri.toString(),
      publishedAt: publishedAtValue is String
          ? DateTime.tryParse(publishedAtValue)
          : null,
    );
  }
}
