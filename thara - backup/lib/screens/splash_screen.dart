import 'package:flutter/material.dart';
import '../services/profile_service.dart'; // This is correct, services is in lib/
import 'navigation/home_screen.dart'; // Sibling directory
import 'admin/admin_navigation_wrapper.dart'; // Sibling directory
import 'auth/login_screen.dart'; // Sibling directory

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();

    // Navigate based on Auth Status
    Future.delayed(const Duration(seconds: 3), () async {
      if (!mounted) return;
      
      final token = await ProfileService().getToken();
      final role = await ProfileService().getRole();
      
      if (mounted) {
        if (token != null) {
          if (role == 'admin') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AdminNavigationWrapper()),
            );
          } else {
             Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const MainNavigationWrapper()),
            );
          }
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DoctorLoginScreen()),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'lib/images/new-logo.png',
                  width: 250,
                  height: 250,
                ),
                const SizedBox(height: 20),
                // const Text(
                //   'TharaGenix',
                //   style: TextStyle(
                //     fontSize: 24,
                //     fontWeight: FontWeight.bold,
                //     color: Color(0xFF00BCD4),
                //     letterSpacing: 1.2,
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

