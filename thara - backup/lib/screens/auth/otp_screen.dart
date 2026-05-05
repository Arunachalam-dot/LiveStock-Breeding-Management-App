import 'package:flutter/material.dart';
import '../../services/profile_service.dart';
import '../navigation/home_screen.dart';
import '../admin/admin_navigation_wrapper.dart';
import 'signup_screen.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String mobileNumber;
  const OtpVerificationScreen({Key? key, required this.mobileNumber})
      : super(key: key);

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> otpControllers =
  List.generate(6, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());
  bool isFilled = false;
  bool _isLoading = false;
  String? _errorMessage;
<<<<<<< HEAD
  int _resendCooldown = 0;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    // Start cooldown immediately since OTP was already sent from login screen
    _startResendCooldown();
  }
=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d

  void _checkFilled() {
    setState(() {
      isFilled = otpControllers.every((controller) => controller.text.isNotEmpty);
    });
  }

  void _startResendCooldown() {
    setState(() => _resendCooldown = 30);
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() => _resendCooldown--);
      return _resendCooldown > 0;
    });
  }

  Future<void> _resendOtp() async {
    if (_isResending || _resendCooldown > 0) return;
    setState(() {
      _isResending = true;
      _errorMessage = null;
    });
    try {
      await ProfileService().sendOtp(widget.mobileNumber);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('OTP resent successfully'),
            backgroundColor: Colors.green,
          ),
        );
        // Clear old OTP input
        for (var c in otpControllers) {
          c.clear();
        }
        _checkFilled();
        _startResendCooldown();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = 'Failed to resend OTP. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  void dispose() {
    for (var controller in otpControllers) {
      controller.dispose();
    }
    for (var node in focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onOtpChanged(String value, int index) {
    if (value.isNotEmpty) {
      if (index < 5) {
        FocusScope.of(context).requestFocus(focusNodes[index + 1]);
      } else {
        FocusScope.of(context).unfocus();
      }
    } else {
      if (index > 0) {
        FocusScope.of(context).requestFocus(focusNodes[index - 1]);
      }
    }
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
    _checkFilled();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,

      body: Stack(
        children: [
          Positioned(
            top: -120,
            left: -120,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFCCF3F8),
                  width: 45,
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 20,
            right: -70,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFCCF3F8),
                  width: 35,
                ),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset('lib/images/new-logo.png', height: 142, width: 90),
                  const SizedBox(height: 30),

                  const Text(
                    'Enter OTP',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'We have sent an OTP to your mobile number\n+91 ${widget.mobileNumber}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF374151)),
                  ),
                  const SizedBox(height: 30),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      6,
                          (index) => SizedBox(
                        width: 45,
                        child: TextField(
                          controller: otpControllers[index],
                          focusNode: focusNodes[index],
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          maxLength: 1,
                          cursorColor: Colors.black,
                          decoration: InputDecoration(
                            counterText: "",
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: _errorMessage != null ? Colors.red : Colors.black,
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: _errorMessage != null ? Colors.red : Colors.black,
                                width: 2,
                              ),
                            ),
                          ),
                          onChanged: (value) => _onOtpChanged(value, index),
                        ),
                      ),
                    ),
                  ),

                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isFilled && !_isLoading
                          ? () async {
                                setState(() => _isLoading = true);
                                try {
                                  // 1. Construct OTP
                                  final otp = otpControllers.map((c) => c.text).join();
                                  debugPrint('[OTP] Verifying OTP: $otp for ${widget.mobileNumber}');

                                  // 2. Verify OTP
                                  final authResponse = await ProfileService()
                                      .verifyOtp(widget.mobileNumber, otp);
                                  
                                  debugPrint('[OTP] Response isExistingUser: ${authResponse.isExistingUser}');
                                  
                                  if (!mounted) return;

                                  // 3. Handle Navigation based on existing user status
                                  // AuthResponse usually has `isExistingUser` or we check profile content
                                  // For now, let's assume if token is present, we are logged in.
                                  // If new user, backend might return specific flag or we check profile completion?
                                  // Based on requirement: 
                                  // "is_existing_user": true -> Home
                                  // "is_existing_user": false -> Signup (or fill details)
                                  
                                  if (authResponse.isExistingUser == true) {
                                     debugPrint('[OTP] User exists, navigating to Home/Admin...');
                                     if (authResponse.role == 'admin') {
                                      Navigator.pushAndRemoveUntil(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const AdminNavigationWrapper(),
                                        ),
                                        (route) => false,
                                      );
                                    } else {
                                      Navigator.pushAndRemoveUntil(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const MainNavigationWrapper(),
                                        ),
                                        (route) => false,
                                      );
                                    }
                                  } else {
                                     debugPrint('[OTP] New user, navigating to Signup...');
                                     // Navigate to Signup to fill details, passing mobile number
                                     Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => DoctorSignupScreen(
                                            mobileNumber: widget.mobileNumber,
                                          ),
                                        ),
                                      );
                                  }

                                } catch (e) {
                                  debugPrint('[OTP] Error: $e');
                                  if (mounted) {
                                    setState(() {
                                      _errorMessage = 'Invalid OTP entered. Please try again.';
                                    });
                                  }
                                } finally {
                                  if (mounted) setState(() => _isLoading = false);
                                }
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1EC1CD),
                        disabledBackgroundColor: Colors.grey[300],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'Verify',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextButton(
                    onPressed: (_isResending || _resendCooldown > 0) ? null : _resendOtp,
                    child: _isResending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.teal),
                          )
                        : Text.rich(
                            TextSpan(
                              text: "Not yet received? ",
                              style: const TextStyle(color: Colors.black54),
                              children: [
                                TextSpan(
                                  text: _resendCooldown > 0
                                      ? "Resend in ${_resendCooldown}s"
                                      : "Resend OTP",
                                  style: TextStyle(
                                    color: _resendCooldown > 0 ? Colors.grey : Colors.teal,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
