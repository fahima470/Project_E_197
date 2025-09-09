import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:memorymap_project/pages/onboarding.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _textController;
  @override
  void initState() {
    super.initState();
    // Icon rotation controller
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    // rotates continuously

    // Text fade/slide animation
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    // Start text animation after 1s
    Future.delayed(const Duration(milliseconds: 500), () {
      _textController.forward();
    });
    _navigatetoOnboarding();
  }

  _navigatetoOnboarding() async {
    await Future.delayed(Duration(seconds: 4), () {});
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => Onboarding()),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue, // full screen background
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Rotating Book Icon
            RotationTransition(
              turns: _rotationController,
              child: const Icon(Icons.book, size: 100, color: Colors.white),
            ),
            const SizedBox(height: 20),

            // Animated App Name
            FadeTransition(
              opacity: _textController,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1), // start from bottom
                  end: Offset.zero,
                ).animate(_textController),
                child: Text(
                  "MemoryMap",
                  style: GoogleFonts.nunito(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
