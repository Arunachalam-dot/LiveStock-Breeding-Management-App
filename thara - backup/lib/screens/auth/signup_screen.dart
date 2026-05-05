import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../models/user_profile_model.dart';
import '../../services/profile_service.dart';
import '../../widgets/app_form_widgets.dart';
import '../navigation/home_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';
import 'terms_and_conditions_screen.dart';

class DoctorSignupScreen extends StatefulWidget {
  final String? mobileNumber;
  const DoctorSignupScreen({super.key, this.mobileNumber});

  @override
  State<DoctorSignupScreen> createState() => _DoctorSignupScreenState();
}

class _DoctorSignupScreenState extends State<DoctorSignupScreen> {
  int _currentStep = 1;
  final int _totalSteps = 4; // Indicator shows 4 steps (Role, Working, Account, OTP)
  bool _isLoading = false;

  // Step 1: Role
  String? _selectedRole;

  // Step 2: Working Details
  final _idController = TextEditingController();
  final _locationController = TextEditingController();

  // Step 3: Account Info
  String? _selectedTitle;
  final List<String> _titleOptions = ['Mr.', 'Miss.', 'Mrs.', 'Dr.'];
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _agree = false;

  // Step 4: OTP
  final List<TextEditingController> _otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());
  int _resendCooldown = 0;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    if (widget.mobileNumber != null) {
      _phoneController.text = widget.mobileNumber!;
    }
  }

  @override
  void dispose() {
    _idController.dispose();
    _locationController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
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
    setState(() => _isResending = true);
    try {
      await ProfileService().sendOtp(_phoneController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('OTP resent successfully'),
            backgroundColor: Colors.green,
          ),
        );
        for (var c in _otpControllers) {
          c.clear();
        }
        _startResendCooldown();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to resend OTP. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  void _nextStep() {
    if (_currentStep < 5) { // Internal success screen is step 5
      setState(() => _currentStep++);
    }
  }

  void _previousStep() {
    if (_currentStep > 1) {
      setState(() => _currentStep--);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DoctorLoginScreen()),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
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
            top: 502,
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
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
                      return Stack(
                        alignment: Alignment.topCenter,
                        children: <Widget>[
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      );
                    },
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.1, 0.0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: SingleChildScrollView(
                      key: ValueKey<int>(_currentStep),
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: _buildCurrentStep(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  bool get _isStep1Valid => _selectedRole != null;
  bool get _isStep2Valid => _idController.text.isNotEmpty && _locationController.text.isNotEmpty;
  bool get _isStep3Valid => _nameController.text.isNotEmpty &&
                            _isValidEmail(_emailController.text) &&
                            _phoneController.text.length >= 10 &&
                            _agree;
  bool get _isStep4Valid => _otpControllers.every((c) => c.text.isNotEmpty);

  // Role detection helpers
  bool get _isAITechnician => _selectedRole == 'Artificial Insemination Technician';
  bool get _isDoctor => _selectedRole == 'Veterinary Doctor';

  String _getRegistrationLabel() {
    if (_isAITechnician) {
      return 'Certificate Number';
    } else {
      return 'VCI Registration Number';
    }
  }

  String _getRegistrationHint() {
    if (_isAITechnician) {
      return 'Certificate No';
    } else {
      return 'VCI No';
    }
  }

<<<<<<< HEAD
  String? get _nameError {
    if (_nameController.text.isEmpty) return null;
    if (_nameController.text.trim().isEmpty) return 'Name is required';
    return null;
  }

=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
  String? get _emailError {
    if (_emailController.text.isEmpty) return null;
    if (!_isValidEmail(_emailController.text)) return 'Invalid email format';
    return null;
  }

  String? get _phoneError {
    if (_phoneController.text.isEmpty) return null;
    if (_phoneController.text.length != 10) return 'Enter a valid 10-digit number';
    return null;
  }

  Future<void> _pickContact(TextEditingController controller) async {
    debugPrint('[CONTACT_PICKER] === Button tapped ===');
    try {
      // Request permission via permission_handler (shows OS dialog properly)
      debugPrint('[CONTACT_PICKER] Requesting permission...');
      PermissionStatus status = await Permission.contacts.request();
      debugPrint('[CONTACT_PICKER] Permission status: $status');
      if (status.isPermanentlyDenied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enable contacts permission in app settings'), backgroundColor: Colors.orange),
          );
        }
        await openAppSettings();
        return;
      }
      if (!status.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Contacts permission denied'), backgroundColor: Colors.red),
          );
        }
        return;
      }

      // Open native contact picker (OS handles UI, no memory issues)
      debugPrint('[CONTACT_PICKER] Opening native contact picker...');
      final contact = await FlutterContacts.openExternalPick();
      debugPrint('[CONTACT_PICKER] Picked contact: ${contact?.displayName}');
      if (contact == null) {
        debugPrint('[CONTACT_PICKER] User cancelled');
        return;
      }

      // Re-fetch full contact with phone numbers
      debugPrint('[CONTACT_PICKER] Fetching full contact details for id: ${contact.id}');
      final fullContact = await FlutterContacts.getContact(contact.id, withProperties: true);
      debugPrint('[CONTACT_PICKER] Full contact phones: ${fullContact?.phones.length ?? 0}');
      if (fullContact == null || fullContact.phones.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Selected contact has no phone number')),
          );
        }
        return;
      }

      // Clean the phone number
      String phone = fullContact.phones.first.number;
      debugPrint('[CONTACT_PICKER] Raw phone: $phone');
      phone = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
      if (phone.startsWith('+91')) phone = phone.substring(3);
      else if (phone.startsWith('091')) phone = phone.substring(3);
      else if (phone.startsWith('91') && phone.length > 10) phone = phone.substring(2);
      if (phone.length > 10) phone = phone.substring(phone.length - 10);
      debugPrint('[CONTACT_PICKER] Cleaned phone: $phone');

      if (mounted) {
        setState(() => controller.text = phone);
      }
    } catch (e, stackTrace) {
      debugPrint('[CONTACT_PICKER] ERROR: $e');
      debugPrint('[CONTACT_PICKER] STACK: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking contact: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          IconButton(
            onPressed: _previousStep,
            icon: const Icon(Icons.arrow_back_ios, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 1: return _buildRoleSelection();
      case 2: return _buildWorkingDetails();
      case 3: return _buildAccountInfo();
      case 4: return _buildOtpVerification();
      // case 5: return _buildSuccessStep();
      default: return const SizedBox.shrink();
    }
  }

  Widget _buildRoleSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Text('$_currentStep/$_totalSteps', style: const TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 20),
        const Text('Choose your Primary Usability', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        const Text('Select your role', style: TextStyle(color: Colors.grey, fontSize: 16)),
        const SizedBox(height: 30),
        _buildRoleCard(
          'Veterinary Doctor',
          'Able to Use all type drug for animals',
          'lib/images/doctor.jpg',
        ),
        const SizedBox(height: 20),
        _buildRoleCard(
          'Artificial Insemination Technician',
          'Use Only AI treatment for Animal',
          'lib/images/practitioner.png',
        ),
        const SizedBox(height: 30),
        _buildStepButton(),
        const SizedBox(height: 20),
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text("Already Haven't account? ", style: TextStyle(color: Colors.grey)),
              GestureDetector(
                onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DoctorLoginScreen())),
                child: const Text('Sign In', style: TextStyle(color: Color(0xFF1EC1CD), fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRoleCard(String title, String subtitle, String imagePath) {
    bool isSelected = _selectedRole == title;
    return GestureDetector(
      onTap: () => setState(() => _selectedRole = title),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? const Color(0xFF1EC1CD) : Colors.grey.shade100, width: 2),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? const Color(0xFF1EC1CD) : Colors.grey, width: 2),
              ),
              child: isSelected ? Center(child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFF1EC1CD), shape: BoxShape.circle))) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B))),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(imagePath, height: 50, width: 50, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 50, color: Colors.grey)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkingDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Text('$_currentStep/$_totalSteps', style: const TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 20),
        const Text('Working Details', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
        const Text('Fill your Occupational Details', style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w400)),
        const SizedBox(height: 20),
        AppTextField(
          label: _getRegistrationLabel(),
          controller: _idController,
          hintText: _getRegistrationHint(),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\-\/]'))],
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 20),
        AppTextField(
          label: 'Working Location', 
          controller: _locationController, 
          hintText: 'Your Practising Area',
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 30),
        _buildStepButton(),
        const SizedBox(height: 20),
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text("Already Haven't account? ", style: TextStyle(color: Colors.grey)),
              GestureDetector(
                onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DoctorLoginScreen())),
                child: const Text('Sign In', style: TextStyle(color: Color(0xFF1EC1CD), fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAccountInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Text('$_currentStep/$_totalSteps', style: const TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 20),
        const Text('Create Your Veterinary\nProfessional Account', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
        const Text('We will send OTP to Verify your mobile number', style: TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(height: 20),
        AppDropdownField<String>(
          label: 'Title',
          value: _selectedTitle,
          items: _titleOptions,
          itemLabel: (s) => s,
          onChanged: (val) => setState(() => _selectedTitle = val),
<<<<<<< HEAD
=======
        ),
        const SizedBox(height: 15),
        AppTextField(
          label: 'Name',
          controller: _nameController,
          hintText: 'Name',
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
        ),
        const SizedBox(height: 15),
        AppTextField(
          label: 'Name',
          controller: _nameController,
          hintText: 'Name',
          isRequired: true,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
          onChanged: (_) => setState(() {}),
          errorText: _nameError,
        ),
        const SizedBox(height: 15),
        AppTextField(
          label: 'Email',
          controller: _emailController,
          hintText: 'Email',
          isRequired: true,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) => setState(() {}),
          errorText: _emailError,
        ),
        const SizedBox(height: 15),
        AppPhoneField(
          controller: _phoneController,
          errorText: _phoneError,
          onChanged: (_) => setState(() {}),
          isRequired: true,
          onTapSuffix: () => _pickContact(_phoneController),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            SizedBox(
              height: 24,
              width: 24,
              child: Checkbox(
                value: _agree,
                onChanged: (v) => setState(() => _agree = v ?? false),
                activeColor: const Color(0xFF1EC1CD),
                side: const BorderSide(color: Colors.grey),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(TextSpan(
                text: 'I agree with ',
                style: const TextStyle(fontSize: 14, color: Colors.black),
                children: [
                  TextSpan(
                    text: 'terms',
                    style: const TextStyle(color: Color(0xFF1EC1CD), fontWeight: FontWeight.w500),
                    recognizer: TapGestureRecognizer()..onTap = () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsAndConditionsScreen()));
                    },
                  ),
                  const TextSpan(text: ' and '),
                  TextSpan(
                    text: 'privacy policy',
                    style: const TextStyle(color: Color(0xFF1EC1CD), fontWeight: FontWeight.w500),
                    recognizer: TapGestureRecognizer()..onTap = () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsAndConditionsScreen()));
                    },
                  ),
                ]
              )),
            ),
          ],
        ),
        const SizedBox(height: 30),
        _buildStepButton(),
      ],
    );
  }


  Widget _buildOtpVerification() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 10),
        Align(alignment: Alignment.centerLeft, child: Text('$_currentStep/$_totalSteps', style: const TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w500))),
        const SizedBox(height: 20),
        const Align(alignment: Alignment.centerLeft, child: Text('Enter OTP', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)))),
        const Align(alignment: Alignment.centerLeft, child: Text('We have sent an OTP to your mobile number', style: TextStyle(color: Colors.grey, fontSize: 14))),
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (index) => _buildOtpBox(index)),
        ),
        const SizedBox(height: 30),
        _buildStepButton(),
        const SizedBox(height: 30),
        TextButton(
          onPressed: (_isResending || _resendCooldown > 0) ? null : _resendOtp,
          child: _isResending
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1EC1CD)),
                )
              : Text.rich(TextSpan(
                  text: 'Not Yet received? ',
                  style: const TextStyle(color: Colors.grey),
                  children: [
                    TextSpan(
                      text: _resendCooldown > 0
                          ? 'Resend in ${_resendCooldown}s'
                          : 'Resend OTP',
                      style: TextStyle(
                        color: _resendCooldown > 0 ? Colors.grey : const Color(0xFF1EC1CD),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                )),
        ),
      ],
    );
  }

  Widget _buildSuccessStep() {
    return Column(
      children: [
        const SizedBox(height: 40),
        CircleAvatar(radius: 40, backgroundImage: AssetImage('lib/images/doctor.jpg')), // Mocked profile
        const SizedBox(height: 20),
        Text('Hello, Dr. ${_nameController.text.split(' ').first}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const Text('How you feel today?', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 40),
        Image.asset('lib/images/verify_Illustration.png', height: 200, fit: BoxFit.contain), 
        const SizedBox(height: 30),
        const Text('Complete Your Profile to Get Full Access', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text('Your profile is currently incomplete. To unlock all features and start using the application without restrictions, please complete the remaining mandatory details.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainNavigationWrapper()), (route) => false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00BCD4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: const Text(
              'Fill Pending Details',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text('This helps us verify your credentials and ensure compliance.', style: TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildOtpBox(int index) {
    return SizedBox(
      width: 45,
      child: TextField(
        controller: _otpControllers[index],
        focusNode: _otpFocusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        onChanged: (value) {
          if (value.isNotEmpty && index < 5) {
            _otpFocusNodes[index + 1].requestFocus();
          } else if (value.isEmpty && index > 0) {
            _otpFocusNodes[index - 1].requestFocus();
          }
          setState(() {});
        },
        decoration: InputDecoration(
          counterText: "",
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.grey)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF1EC1CD))),
        ),
      ),
    );
  }

  Widget _buildStepButton() {
    bool isValid = false;
    String text = _currentStep == 3 || _currentStep == 4 ? (_currentStep == 4 ? 'Verify' : 'Send OTP') : 'Next';
    
    if (_currentStep == 1) isValid = _isStep1Valid;
    else if (_currentStep == 2) isValid = _isStep2Valid;
    else if (_currentStep == 3) isValid = _isStep3Valid;
    else if (_currentStep == 4) isValid = _isStep4Valid;

    return SizedBox(
      width: double.infinity,
      height: 50, // Standard height 50
      child: ElevatedButton(
        onPressed: isValid && !_isLoading ? _handleNext : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00BCD4),
          disabledBackgroundColor: Colors.grey.shade300,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
        child: _isLoading 
            ? const SizedBox(
                height: 20,
                width: 20, 
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
              ) 
            : Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Future<void> _handleNext() async {
    if (_currentStep == 3) {
      setState(() => _isLoading = true);
      try {
        // Check if mobile number already exists
        final authResponse = await ProfileService().checkProfileExists(_phoneController.text.trim());
        if (authResponse.exists) {
          if (mounted) _showExistingNumberSheet();
<<<<<<< HEAD
          return;
        }

        // Check if registered/VCI number already exists
        final regNumber = _idController.text.trim();
        if (regNumber.isNotEmpty) {
          final regExists = await ProfileService().checkRegisteredNumberExists(regNumber);
          if (regExists) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('This registration/VCI number is already registered. Please use a different number.'),
                  backgroundColor: Colors.red,
                  duration: Duration(seconds: 4),
                ),
              );
            }
            return;
          }
        }

        // Both checks passed, send OTP
        final success = await ProfileService().sendOtp(_phoneController.text.trim());
        if (success) {
          _startResendCooldown();
          _nextStep();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to send OTP. Please try again.')));
=======
        } else {
             final success = await ProfileService().sendOtp(_phoneController.text.trim());
          if (success) {
            _nextStep();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to send OTP. Please try again.')));
          }
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    } else if (_currentStep == 4) {
      // Logic for Verifying OTP and Creating Profile
      setState(() => _isLoading = true);
      try {
        final name = _nameController.text.trim();
        // Determine role constant based on selection
        final roleConstant = _isAITechnician ? 'ai_practitioner' : 'doctor';

        final displayName = _selectedTitle != null
            ? '${_selectedTitle} $name'
            : name;

        final profile = UserProfile(
          id: '',
          displayName: displayName,
          firstName: name.split(' ').first,
          lastName: name.split(' ').length > 1 ? name.split(' ').sublist(1).join(' ') : '',
          email: _emailController.text.trim(),
          mobile: '+91 ${_phoneController.text.trim()}',
          registeredNumber: _idController.text.trim(),
          address: _locationController.text.trim(),
          status: 'incomplete', // Default status for new users
          role: roleConstant, // Set role based on signup selection
          nameTitle: _selectedTitle,
        );
        await ProfileService().createProfile(profile);
        
        // Skip success screen and go directly to main app
        if (mounted) {
           Navigator.pushAndRemoveUntil(
             context,
             MaterialPageRoute(builder: (_) => const MainNavigationWrapper()),
             (route) => false,
           );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      } finally {
        setState(() => _isLoading = false);
      }
    } else {
      _nextStep();
    }
  }

  void _showExistingNumberSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.error_outline, color: Colors.red, size: 32),
            ),
            const SizedBox(height: 16),
            const Text(
              'Number Already Exists',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'The mobile number +91 ${_phoneController.text} is already registered with an account.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close sheet
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const DoctorLoginScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BCD4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                child: const Text(
                  'Go to Login',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Verify with different number',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
