import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/profile_service.dart';
import '../../widgets/app_form_widgets.dart';
import 'signup_screen.dart';
import 'otp_screen.dart';
import 'terms_and_conditions_screen.dart';

class DoctorLoginScreen extends StatefulWidget {
  const DoctorLoginScreen({super.key});

  @override
  State<DoctorLoginScreen> createState() => _DoctorLoginScreenState();
}

class _DoctorLoginScreenState extends State<DoctorLoginScreen> {
  final TextEditingController mobileController = TextEditingController();
  bool isValid = false;
  bool _isLoading = false;

  void _validate() {
    setState(() {
      isValid = RegExp(r'^[0-9]{10}$').hasMatch(mobileController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      resizeToAvoidBottomInset: false,

      body: Stack(
        children: [
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFCCF3F8),
                  width: 40,
                ),
              ),
            ),
          ),

          Positioned(
            bottom: MediaQuery.of(context).size.height * 0.25,
            right: -50,
            child: Container(
              width: 158,
              height: 158,
              decoration: BoxDecoration(
                color: Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFCCF3F8),
                  width: 35,
                ),
              ),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(height: 60),

                            /// Logo
                            Center(
                              child: Column(
                                children: [
                                  Image.asset(
                                    'lib/images/new-logo.png',
                                    height: 220,
                                    width: 140,
                                    fit: BoxFit.contain,
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),

                            const SizedBox(height: 50),
                            /// Title
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Doctor Login",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Enter your credentials to login",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF374151),
                                ),
                              ),
                            ),
                            const SizedBox(height: 25),

                            AppPhoneField(
                              controller: mobileController,
                              onChanged: (_) => _validate(),
                              isRequired: true,
                            ),

                            const SizedBox(height: 20),

                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: isValid && !_isLoading
                                    ? () async {
                                        debugPrint('[LOGIN] Login button pressed');
                                        debugPrint('[LOGIN] Mobile number: ${mobileController.text}');

                                        setState(() => _isLoading = true);
                                        try {
                                          debugPrint('[LOGIN] Calling checkProfileExists...');
                                          final authResponse = await ProfileService()
                                              .checkProfileExists(mobileController.text.trim());
                                          
                                          if (authResponse.exists) {
                                            debugPrint('[LOGIN] User exists, sending OTP...');
                                            final success = await ProfileService()
                                                .sendOtp(mobileController.text.trim());

                                            if (!mounted) return;

                                            if (success) {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => OtpVerificationScreen(
                                                    mobileNumber: mobileController.text.trim(),
                                                  ),
                                                ),
                                              );
                                            } else {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Failed to send OTP. Please try again.')),
                                              );
                                            }
                                          } else {
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('Account does not exist. Please Sign Up to create an account.'),
                                                backgroundColor: Colors.red,
                                                duration: Duration(seconds: 4),
                                              ),
                                            );
                                          }
                                        } catch (e) {
                                          debugPrint('[LOGIN] ERROR: $e');
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Error: $e')),
                                          );
                                        } finally {
                                          if (mounted) setState(() => _isLoading = false);
                                        }
                                      }
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00BCD4),
                                  disabledBackgroundColor: Colors.grey[300],
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                child: _isLoading
                                    ? const CircularProgressIndicator(color: Colors.white)
                                    : const Text(
                                        "Login",
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 16),
                                      ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Text(
                                  "Don't have an account yet? ",
                                  style: TextStyle(color: Colors.black),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                        const DoctorSignupScreen(),
                                      ),
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero),
                                  child: const Text(
                                    "Sign up",
                                    style: TextStyle(
                                      color: Color(0xFF00BCD4),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const Spacer(),

                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const TermsAndConditionsScreen(),
                                  ),
                                );
                              },
                              child: const Padding(
                                padding: EdgeInsets.only(bottom: 16),
                                child: Text(
                                  'Terms and Conditions',
                                  style: TextStyle(
                                    color: Color(0xFF00BCD4),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    decoration: TextDecoration.underline,
                                    decorationColor: Color(0xFF00BCD4),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
