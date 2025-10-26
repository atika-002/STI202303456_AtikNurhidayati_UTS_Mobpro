import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

// ✅ Conditional import - hanya di web yang import dart:html dan dart:ui_web
import 'video_preview_web_stub.dart'
    if (dart.library.html) 'video_preview_web_impl.dart';

class VideoPreviewWidget extends StatefulWidget {
  final String videoUrl;

  const VideoPreviewWidget({Key? key, required this.videoUrl})
      : super(key: key);

  @override
  State<VideoPreviewWidget> createState() => _VideoPreviewWidgetState();
}

class _VideoPreviewWidgetState extends State<VideoPreviewWidget> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isLoading = true;
  bool _hasError = false;
  String? _youtubeVideoId;
  String _viewId = '';

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void didUpdateWidget(VideoPreviewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _disposeControllers();
      _initializeVideo();
    }
  }

  // ✅ Extract YouTube video ID dari berbagai format URL
  String? _extractYoutubeVideoId(String url) {
    try {
      Uri uri = Uri.parse(url);

      // Format: https://www.youtube.com/watch?v=VIDEO_ID
      if (uri.host.contains('youtube.com') &&
          uri.queryParameters.containsKey('v')) {
        return uri.queryParameters['v'];
      }

      // Format: https://youtu.be/VIDEO_ID
      if (uri.host.contains('youtu.be')) {
        return uri.pathSegments.isNotEmpty ? uri.pathSegments[0] : null;
      }

      // Format: https://www.youtube.com/embed/VIDEO_ID
      if (uri.host.contains('youtube.com') &&
          uri.pathSegments.contains('embed')) {
        int embedIndex = uri.pathSegments.indexOf('embed');
        if (embedIndex + 1 < uri.pathSegments.length) {
          return uri.pathSegments[embedIndex + 1];
        }
      }

      // Format: https://m.youtube.com/watch?v=VIDEO_ID
      if (uri.host.contains('m.youtube.com') &&
          uri.queryParameters.containsKey('v')) {
        return uri.queryParameters['v'];
      }

      return null;
    } catch (e) {
      print('Error extracting YouTube ID: $e');
      return null;
    }
  }

  // ✅ Check apakah URL adalah YouTube
  bool _isYoutubeUrl(String url) {
    return url.contains('youtube.com') ||
        url.contains('youtu.be') ||
        url.contains('m.youtube.com');
  }

  Future<void> _initializeVideo() async {
    if (widget.videoUrl.isEmpty) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // ✅ Cek apakah URL YouTube
      if (_isYoutubeUrl(widget.videoUrl)) {
        _youtubeVideoId = _extractYoutubeVideoId(widget.videoUrl);

        if (_youtubeVideoId == null) {
          throw Exception('Invalid YouTube URL');
        }

        print(
            'DEBUG VideoPreview: YouTube video detected - ID: $_youtubeVideoId');

        // ✅ Untuk Web, register iframe
        if (kIsWeb) {
          _viewId =
              'youtube-player-${_youtubeVideoId}-${DateTime.now().millisecondsSinceEpoch}';

          // ✅ Register iframe view - akan dipanggil dari web_impl
          registerYoutubeView(_viewId, _youtubeVideoId!);
        }

        setState(() {
          _isLoading = false;
        });
      } else {
        // ✅ Bukan YouTube, coba load sebagai video langsung
        print('DEBUG VideoPreview: Direct video URL detected');
        Uri uri = Uri.parse(widget.videoUrl);

        _videoPlayerController = VideoPlayerController.networkUrl(uri);
        await _videoPlayerController!.initialize();

        _chewieController = ChewieController(
          videoPlayerController: _videoPlayerController!,
          aspectRatio: _videoPlayerController!.value.aspectRatio,
          autoPlay: false,
          looping: false,
          allowFullScreen: true,
          allowMuting: true,
          showControls: true,
          materialProgressColors: ChewieProgressColors(
            playedColor: const Color(0xFF00897B),
            handleColor: const Color(0xFFFFB74D),
            backgroundColor: Colors.grey,
            bufferedColor: const Color(0xFF00897B).withOpacity(0.3),
          ),
          placeholder: Container(
            color: Colors.grey[300],
            child: const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF00897B),
              ),
            ),
          ),
          errorBuilder: (context, errorMessage) {
            return Container(
              color: Colors.grey[300],
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Error loading video',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),
            );
          },
        );

        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('ERROR VideoPreview: $e');
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _disposeControllers() {
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    _chewieController = null;
    _videoPlayerController = null;
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: Color(0xFF00897B),
              ),
              SizedBox(height: 12),
              Text('Loading video...'),
            ],
          ),
        ),
      );
    }

    if (_hasError) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red,
              ),
              const SizedBox(height: 8),
              Text(
                'URL video tidak valid',
                style: TextStyle(color: Colors.grey[700]),
              ),
              const SizedBox(height: 4),
              Text(
                'Pastikan URL YouTube atau video langsung',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    // ✅ Tampilkan YouTube player (Web)
    if (_youtubeVideoId != null && kIsWeb) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: HtmlElementView(
            viewType: _viewId,
          ),
        ),
      );
    }

    // ✅ Tampilkan YouTube thumbnail + link (Mobile - fallback)
    if (_youtubeVideoId != null && !kIsWeb) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          children: [
            // Thumbnail YouTube
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                'https://img.youtube.com/vi/$_youtubeVideoId/hqdefault.jpg',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[400],
                    child: const Center(
                      child: Icon(Icons.video_library,
                          size: 64, color: Colors.white),
                    ),
                  );
                },
              ),
            ),
            // Overlay play button
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
            // Info text
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'YouTube Video - Tap to open',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // ✅ Tampilkan video player biasa (untuk non-YouTube)
    if (_chewieController != null) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.black,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: _videoPlayerController!.value.aspectRatio,
            child: Chewie(controller: _chewieController!),
          ),
        ),
      );
    }

    // Fallback
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Icon(Icons.video_library, size: 64, color: Colors.grey),
      ),
    );
  }
}
