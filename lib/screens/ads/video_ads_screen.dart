import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../main_screen.dart';

class VideoAdsScreen extends StatefulWidget {
  const VideoAdsScreen({super.key});

  @override
  State<VideoAdsScreen> createState() => _VideoAdsScreenState();
}

class _VideoAdsScreenState extends State<VideoAdsScreen> {
  late VideoPlayerController controller;
  bool showSkip = false;

  // BK Color Palette đồng bộ toàn app
  static const Color bkOrange = Color(0xFFFF8710);
  static const Color bkBrown = Color(0xFF502314);
  static const Color bkWhite = Color(0xFFF5EBD7);

  @override
  void initState() {
    super.initState();

    controller = VideoPlayerController.asset("assets/videos/ads.mp4")
      ..initialize().then((_) {
        setState(() {});
        controller.play();
      });

    // Hiện nút skip sau 5s
    Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          showSkip = true;
        });
      }
    });

    // Khi video hết → vào home
    controller.addListener(() {
      if (controller.value.isInitialized &&
          controller.value.position >= controller.value.duration) {
        goHome();
      }
    });
  }

  void goHome() {
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Giữ nền đen để tôn video
      body: Stack(
        children: [
          // 1. VIDEO PLAYER
          Center(
            child: controller.value.isInitialized
                ? AspectRatio(
                    aspectRatio: controller.value.aspectRatio,
                    child: VideoPlayer(controller),
                  )
                : const CircularProgressIndicator(color: bkOrange),
          ),

          // 2. GRADIENT OVERLAY (Để nút Skip nổi bật hơn)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 150,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                ),
              ),
            ),
          ),

          // 3. NÚT SKIP (Style Burger King)
          if (showSkip)
            Positioned(
              top: 50,
              right: 20,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 500),
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(20 * (1 - value), 0),
                      child: child,
                    ),
                  );
                },
                child: ElevatedButton(
                  onPressed: goHome,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: bkOrange,
                    foregroundColor: Colors.white,
                    elevation: 8,
                    shadowColor: bkOrange.withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                      side: const BorderSide(color: Colors.white, width: 2),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "BỎ QUA",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(width: 5),
                      Icon(Icons.fast_forward_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            ),

          // 4. PROGRESS BAR PHÍA DƯỚI (Cho pro)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: VideoProgressIndicator(
              controller,
              allowScrubbing: false,
              colors: const VideoProgressColors(
                playedColor: bkOrange,
                bufferedColor: Colors.white24,
                backgroundColor: Colors.black26,
              ),
            ),
          ),

          // 5. LOGO HOẶC TEXT NHẸ
          Positioned(
            bottom: 30,
            left: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Đang trình chiếu quảng cáo".toUpperCase(),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  "Ưu đãi đặc biệt từ Burger King 🍔",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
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
