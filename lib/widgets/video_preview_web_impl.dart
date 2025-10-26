// 📁 Buat file: lib/widgets/video_preview_web_impl.dart

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
// ignore: avoid_web_libraries_in_flutter
import 'dart:ui_web' as ui_web;

// ✅ Implementasi untuk Web
void registerYoutubeView(String viewId, String videoId) {
  // ignore: undefined_prefixed_name
  ui_web.platformViewRegistry.registerViewFactory(
    viewId,
    (int viewIdInt) {
      final iframe = html.IFrameElement()
        ..src = 'https://www.youtube.com/embed/$videoId'
        ..style.border = 'none'
        ..style.height = '100%'
        ..style.width = '100%'
        ..allow =
            'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture'
        ..allowFullscreen = true;

      return iframe;
    },
  );
}
