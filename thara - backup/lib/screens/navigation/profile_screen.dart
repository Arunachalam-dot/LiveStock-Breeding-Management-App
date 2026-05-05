import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/profile_service.dart';
import '../../models/user_profile_model.dart';
import '../../core/constants/api_config.dart';
import '../../widgets/app_form_widgets.dart';

class ProfilePage extends StatefulWidget {
  final VoidCallback? onSaveSuccess;

  const ProfilePage({super.key, this.onSaveSuccess});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _dobController = TextEditingController();
  final _registrationController = TextEditingController();
  final _qualificationTextController = TextEditingController(); // For AI Technician free text
  final _specializationController = TextEditingController();
  final _addressLine1Controller = TextEditingController();
  final _addressLine2Controller = TextEditingController();
  final _pincodeController = TextEditingController();
  final _districtController = TextEditingController();
  final _stateController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _businessGstinController = TextEditingController();

  // Selection Variables
  String? _selectedTitle;
  final List<String> _titleOptions = ['Mr.', 'Miss.', 'Mrs.', 'Dr.'];
  String? _selectedGender;
  String? _selectedQualification;
  String? _selectedEmployedIn;

  // File Variables
  XFile? _profileImage;
  Uint8List? _profileImageBytes;

  XFile? _vetDegreeFile;
  String? _vetDegreeFileName;

  XFile? _additionalCertFile;
  String? _additionalCertFileName;

  final ImagePicker _picker = ImagePicker();

  bool _isLoading = true;
  UserProfile? _userProfile;

  // Dropdown options
  final List<String> _genderOptions = ['Male', 'Female', 'Other'];
  final List<String> _qualificationOptions = ['B.V.SC.,& A.H.', 'M.V.SC.', 'Ph.D.'];

  // Role detection helpers
  bool get _isAITechnician => _userProfile?.role == 'ai_practitioner';
  bool get _isDoctor => _userProfile?.role == 'doctor';

  // Dynamic employment options based on role
  List<String> get _employedInOptions {
    if (_isAITechnician) {
      return ['Government', 'Private Organization', 'Private Inseminator'];
    } else {
      return ['Government', 'Private Organization', 'Private Practitioner'];
    }
  }

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      final profile = await ProfileService().getProfile();
      setState(() {
        _userProfile = profile;
        _selectedTitle = profile.nameTitle;
        if (_selectedTitle != null && !_titleOptions.contains(_selectedTitle)) {
          _selectedTitle = null;
        }
        _firstNameController.text = profile.firstName;
        _lastNameController.text = profile.lastName;
        _emailController.text = profile.email;
        _mobileController.text = profile.mobile.replaceFirst('+91 ', '');
        _dobController.text = profile.dob ?? '';

        _selectedGender = profile.gender;
        if (_selectedGender != null && !_genderOptions.contains(_selectedGender)) {
          _selectedGender = null;
        }

        // Handle qualification based on role
        if (_isAITechnician) {
          // AI Technician: Use text field, populate text controller
          _qualificationTextController.text = profile.education ?? '';
          _selectedQualification = null; // Don't use dropdown
        } else {
          // Doctor: Use dropdown
          _selectedQualification = profile.education;
          if (_selectedQualification != null && !_qualificationOptions.contains(_selectedQualification)) {
            // If stored value not in dropdown, clear it
            _selectedQualification = null;
          }
        }

        _registrationController.text = profile.registeredNumber ?? '';
        _specializationController.text = profile.specialization ?? ''; 
        
        // Business Fields
        _businessNameController.text = profile.businessName ?? '';
        _businessGstinController.text = profile.businessGstin ?? '';
        _selectedEmployedIn = profile.employedIn;
        if (_selectedEmployedIn != null && !_employedInOptions.contains(_selectedEmployedIn)) {
          _selectedEmployedIn = null;
        }

        // Address Split
        _addressLine1Controller.text = profile.addressLine1 ?? '';
        _addressLine2Controller.text = profile.addressLine2 ?? '';
        _pincodeController.text = profile.pincode ?? '';
        
        // If legacy address exists but new fields don't, populate line 1
        if (_addressLine1Controller.text.isEmpty && profile.address != null) {
           _addressLine1Controller.text = profile.address!;
        }

        if (profile.veterinaryDegreeCertificate != null) {
          _vetDegreeFileName = 'View existing document';
        }
        if (profile.additionalCertificates != null) {
          _additionalCertFileName = 'View existing document';
        }

        _districtController.text = profile.district ?? '';
        _stateController.text = profile.state ?? '';

        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading profile data: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load profile: $e')),
        );
      }
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF00BCD4),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _pickImage(ImageSource source, {bool isProfile = true, bool isVetDegree = false, bool isAddCert = false}) async {
    try {
      PermissionStatus status;
      if (source == ImageSource.gallery) {
        status = await Permission.photos.request();
        if (status.isDenied && Platform.isAndroid) {
          status = await Permission.storage.request();
        }
      } else {
        status = await Permission.camera.request();
      }

      if (!status.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Permission required')));
        }
        return;
      }

      final pickedFile = await _picker.pickImage(source: source, imageQuality: 80);

      if (pickedFile != null) {
        if (isProfile) {
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _profileImage = pickedFile;
            _profileImageBytes = bytes;
          });
        } else if (isVetDegree) {
          setState(() {
            _vetDegreeFile = pickedFile;
            _vetDegreeFileName = pickedFile.name;
          });
        } else if (isAddCert) {
          setState(() {
            _additionalCertFile = pickedFile;
            _additionalCertFileName = pickedFile.name;
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
    }
  }

  void _showImagePickerDialog({bool isProfile = true, bool isVetDegree = false, bool isAddCert = false}) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return SafeArea(
            child: Wrap(
              children: <Widget>[
                ListTile(
                    leading: const Icon(Icons.photo_library),
                    title: const Text('Photo Library'),
                    onTap: () {
                      _pickImage(ImageSource.gallery, isProfile: isProfile, isVetDegree: isVetDegree, isAddCert: isAddCert);
                      Navigator.of(context).pop();
                    }),
                ListTile(
                  leading: const Icon(Icons.photo_camera),
                  title: const Text('Camera'),
                  onTap: () {
                    _pickImage(ImageSource.camera, isProfile: isProfile, isVetDegree: isVetDegree, isAddCert: isAddCert);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          );
        }
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    _registrationController.dispose();
    _qualificationTextController.dispose();
    _specializationController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _pincodeController.dispose();
    _districtController.dispose();
    _stateController.dispose();
    _businessNameController.dispose();
    _businessGstinController.dispose();
    super.dispose();
  }

  void _viewDocument(String? pathOrUrl) {
    debugPrint('VIEW_DOCUMENT: Attempting to view: $pathOrUrl');
    if (pathOrUrl == null || pathOrUrl.isEmpty) return;
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Document Preview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 400),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: pathOrUrl.startsWith('http') 
                      ? Image.network(
                          pathOrUrl, 
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(child: CircularProgressIndicator());
                          },
                          errorBuilder: (c, e, s) => const Center(child: Text('Error loading image URL')),
                        )
                      : Image.file(
                          File(pathOrUrl), 
                          fit: BoxFit.contain,
                          errorBuilder: (c, e, s) => const Center(child: Text('Error loading local file')),
                        ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Profile Page',
          style: GoogleFonts.inter(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00BCD4)))
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(), // Old banner design
                  Center(
                    child: Column(
                      children: [
                        Text(
                          _userProfile?.displayName ?? 'Guest User',
                          style: GoogleFonts.inter(
                            textStyle: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _selectedQualification ?? 'Qualification',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.grey,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildAdBanner(),
                  const SizedBox(height: 24),
                  
                  // Form Area
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20.0),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                   Text(
                                    'Personal Information',
                                    style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
                                  ),
                                  const SizedBox(height: 20),
                                  AppDropdownField<String>(
                                    label: 'Title',
                                    value: _selectedTitle,
                                    items: _titleOptions,
                                    itemLabel: (s) => s,
                                    onChanged: (val) => setState(() => _selectedTitle = val),
                                  ),
                                  const SizedBox(height: 20),
                                  Row(
                                    children: [
                                      Expanded(child: AppTextField(
                                        label: 'First Name',
                                        controller: _firstNameController,
                                        isRequired: true,
                                        validator: (val) => val == null || val.isEmpty ? 'First Name is required' : null,
                                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))]
                                      )),
                                      const SizedBox(width: 16),
                                      Expanded(child: AppTextField(
                                        label: 'Last Name', 
                                        controller: _lastNameController,
                                        isRequired: true,
                                        validator: (val) => val == null || val.isEmpty ? 'Last Name is required' : null,
                                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))]
                                      )),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  AppTextField(
                                    label: 'Email ID', 
                                    controller: _emailController,
                                    validator: (val) {
                                      if (val != null && val.isNotEmpty) {
                                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val)) return 'Invalid Email';
                                      }
                                      return null;
                                    }
                                  ),
                                  const SizedBox(height: 20),
                                  AppPhoneField(
                                    controller: _mobileController, 
                                    readOnly: true,
                                    isRequired: true, 
                                  ),
                                  const SizedBox(height: 20),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => _pickDate(context),
                                          child: AbsorbPointer(
                                            child: AppTextField(
                                              label: 'Date of Birth', 
                                              controller: _dobController, 
                                              hintText: 'Choose date', 
                                              suffixIcon: Icons.calendar_today_outlined,
                                              isRequired: true,
                                              validator: (val) => val == null || val.isEmpty ? 'DOB is required' : null,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: AppDropdownField<String>(
                                          label: 'Gender',
                                          value: _selectedGender,
                                          items: _genderOptions,
                                          itemLabel: (s) => s,
                                          onChanged: (val) => setState(() => _selectedGender = val),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 32),
                                  Text(
                                    'Professional Information',
                                    style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
                                  ),
                                  const SizedBox(height: 20),
                                  AppTextField(
                                    label: _isAITechnician ? 'Certificate Number' : 'VCI Reg No / Drug Licence No',
                                    controller: _registrationController,
                                    isRequired: true,
                                    validator: (val) => val == null || val.isEmpty ? (_isAITechnician ? 'Certificate Number is required' : 'VCI/Licence No is required') : null,
                                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\-\/]'))]
                                  ),
                                  const SizedBox(height: 20),
                                   AppDropdownField<String>(
                                     label: 'Employed In (Optional)',
                                     value: _selectedEmployedIn,
                                     items: _employedInOptions,
                                     itemLabel: (s) => s,
                                     onChanged: (val) => setState(() => _selectedEmployedIn = val),
                                   ),
                                  const SizedBox(height: 20),
                                  if (_selectedEmployedIn != 'Government') ...[
                                    AppTextField(
                                      label: 'Business Name (Optional)', 
                                      controller: _businessNameController, 
                                      isRequired: false
                                    ),
                                    const SizedBox(height: 20),
                                    AppTextField(
                                      label: 'Business GSTIN (Optional)', 
                                      controller: _businessGstinController, 
                                      isRequired: false
                                    ),
                                    const SizedBox(height: 20),
                                  ],
                                  _buildQualificationField(),
                                  const SizedBox(height: 20),
                                  
                                  // Conditional Specialization Field
                                  if (_selectedQualification == 'M.V.SC.') ...[
                                     AppTextField(
                                      label: 'Specialization', 
                                      controller: _specializationController, 
                                      isRequired: true,
                                      validator: (val) => val == null || val.isEmpty ? 'Specialization is required' : null,
                                    ),
                                    const SizedBox(height: 20),
                                  ],

                                  _buildFileUpload(
                                    _isAITechnician ? 'Insemination Training Certificate' : 'Veterinary Medicine Degree',
                                    _vetDegreeFileName,
                                    () => _showImagePickerDialog(isProfile: false, isVetDegree: true),
                                    isRequired: true,
                                    validator: (val) => val == null || val.isEmpty ? 'Certificate is required' : null,
                                    onView: (_vetDegreeFile != null || (_userProfile?.veterinaryDegreeCertificate != null && _userProfile!.veterinaryDegreeCertificate!.isNotEmpty))
                                        ? () => _viewDocument(_vetDegreeFile != null ? _vetDegreeFile!.path : _userProfile?.veterinaryDegreeCertificate)
                                        : null,
                                    onRemove: () => setState(() {
                                      _vetDegreeFile = null;
                                      _vetDegreeFileName = null;
                                    }),
                                  ),
                                  const SizedBox(height: 20),
                                  _buildFileUpload(
                                    'Additional Certificates', 
                                    _additionalCertFileName, 
                                    () => _showImagePickerDialog(isProfile: false, isAddCert: true),
                                    onView: (_additionalCertFile != null || (_userProfile?.additionalCertificates != null && _userProfile!.additionalCertificates!.isNotEmpty))
                                        ? () => _viewDocument(_additionalCertFile != null ? _additionalCertFile!.path : _userProfile?.additionalCertificates)
                                        : null,
                                    onRemove: () => setState(() {
                                      _additionalCertFile = null;
                                      _additionalCertFileName = null;
                                    }),
                                  ),
                                  const SizedBox(height: 32),
                                  Text(
                                    'Address Information',
                                    style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
                                  ),
                                  const SizedBox(height: 20),
                                  AppTextField(
                                    label: 'Address Line 1', 
                                    controller: _addressLine1Controller,
                                    isRequired: true,
                                    validator: (val) => val == null || val.isEmpty ? 'Address is required' : null,
                                  ),
                                  const SizedBox(height: 20),
                                  AppTextField(
                                    label: 'Address Line 2 (Optional)', 
                                    controller: _addressLine2Controller, 
                                    isRequired: false
                                  ),
                                  const SizedBox(height: 20),
                                  Row(
                                    children: [
                                      Expanded(child: AppTextField(
                                        label: 'Pincode', 
                                        controller: _pincodeController, 
                                        keyboardType: TextInputType.number,
                                        isRequired: true,
                                        validator: (val) => val == null || val.isEmpty ? 'Pincode is required' : null,
                                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)]
                                      )),
                                      const SizedBox(width: 16),
                                      Expanded(child: AppTextField(
                                        label: 'District', 
                                        controller: _districtController,
                                        isRequired: true,
                                        validator: (val) => val == null || val.isEmpty ? 'District is required' : null,
                                      )),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  AppTextField(
                                    label: 'State', 
                                    controller: _stateController,
                                    isRequired: true,
                                    validator: (val) => val == null || val.isEmpty ? 'State is required' : null,
                                  ),
                          
                          const SizedBox(height: 40),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _saveProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00BCD4),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                elevation: 0,
                              ),
                              child: const Text('Save', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                            ),
                          ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 230,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 135,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('lib/images/banner.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: Center(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 64,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 62,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage: _profileImageBytes != null
                            ? MemoryImage(_profileImageBytes!) as ImageProvider
                            : (_userProfile?.profileImage != null && _userProfile!.profileImage!.isNotEmpty)
                                ? NetworkImage(_userProfile!.profileImage!)
                                : null,
                        child: (_profileImageBytes == null && (_userProfile?.profileImage == null || _userProfile!.profileImage!.isEmpty))
                            ? Text(
                                _firstNameController.text.isNotEmpty 
                                    ? _firstNameController.text[0].toUpperCase() 
                                    : (_userProfile?.firstName.isNotEmpty ?? false 
                                        ? _userProfile!.firstName[0].toUpperCase() 
                                        : ''),
                                style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: Color(0xFFC5A358)),
                              )
                            : null,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: () => _showImagePickerDialog(isProfile: true),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF00BCD4),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(10),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 15,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 140,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF59D), Color(0xFFFFF176)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
             Positioned.fill(
              child: Image.asset(
                'lib/images/BG.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                   Expanded(
                    flex: 4,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Shop the Medical Products in one Click',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Get the best deals now!',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 32,
                           child: ElevatedButton(
                            onPressed: () => launchUrl(Uri.parse('https://shop.tharanutrition.in/'), mode: LaunchMode.externalApplication),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Shop Now',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                   const Spacer(flex: 2), // Space for image background if any
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQualificationField() {
    if (_isAITechnician) {
      // AI Technician: Free text input
      return AppTextField(
        label: 'Qualification',
        controller: _qualificationTextController,
        isRequired: true,
        validator: (val) => val == null || val.isEmpty ? 'Qualification is required' : null,
      );
    } else {
      // Doctor: Dropdown
      return AppDropdownField<String>(
        label: 'Qualification',
        value: _selectedQualification,
        items: _qualificationOptions,
        itemLabel: (s) => s,
        isRequired: true,
        validator: (val) => val == null ? 'Qualification is required' : null,
        onChanged: (val) => setState(() {
          _selectedQualification = val;
          if (val != 'M.V.SC.') {
            _specializationController.clear();
          }
        }),
      );
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
       debugPrint('PROFILE_SAVE: Validation failed');
       return;
    }
    
    setState(() => _isLoading = true);
    try {
        // URLs will be automatically stripped of base/query params by UserProfile.toCreateJson()
        String? vetDegreeUrl = _vetDegreeFile != null ? await ProfileService().uploadProfileImage(_vetDegreeFile!) : _userProfile?.veterinaryDegreeCertificate;
        String? addCertUrl = _additionalCertFile != null ? await ProfileService().uploadProfileImage(_additionalCertFile!) : _userProfile?.additionalCertificates;
        String? profilePicUrl = _profileImage != null ? await ProfileService().uploadProfileImage(_profileImage!) : _userProfile?.profileImage;

        
        // Construct full address for legacy compatibility/display if needed
        String addr1 = _addressLine1Controller.text.trim();
        String addr2 = _addressLine2Controller.text.trim();
        String fullAddress = addr1;
        if (addr2.isNotEmpty) {
          fullAddress += (fullAddress.isNotEmpty ? ', ' : '') + addr2;
        }
        
        // Handle conditional logic for business fields
        String? businessName = _businessNameController.text.trim();
        String? businessGstin = _businessGstinController.text.trim();
        
        if (_selectedEmployedIn == 'Government') {
           businessName = null;
           businessGstin = null;
        } else {
           if (businessName.isEmpty) businessName = null;
           if (businessGstin.isEmpty) businessGstin = null;
        }
        
        // Get qualification based on role
        String? qualificationValue;
        if (_isAITechnician) {
          qualificationValue = _qualificationTextController.text.trim();
        } else {
          qualificationValue = _selectedQualification;
        }

        final fullName = '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}';
        final displayWithTitle = _selectedTitle != null
            ? '$_selectedTitle $fullName'
            : fullName;

        final updatedProfile = _userProfile!.copyWith(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          displayName: displayWithTitle,
          nameTitle: _selectedTitle,
          email: _emailController.text.trim(),
          dob: _dobController.text,
          gender: _selectedGender,
          registeredNumber: _registrationController.text.trim(),
          education: qualificationValue,
          specialization: _specializationController.text.trim(), 
          veterinaryDegreeCertificate: vetDegreeUrl,
          additionalCertificates: addCertUrl,
          profileImage: profilePicUrl,
          address: fullAddress, // Legacy support
          addressLine1: _addressLine1Controller.text.trim(), 
          addressLine2: _addressLine2Controller.text.trim(), 
          pincode: _pincodeController.text.trim(), 
          district: _districtController.text.trim(), 
          state: _stateController.text.trim(),
          businessName: businessName?.trim(), 
          businessGstin: businessGstin?.trim(), 
          employedIn: _selectedEmployedIn,
          isProfileFilled: true,
          status: (_userProfile?.status == 'active') ? 'active' : 'under_review',
        );
        
        debugPrint('PROFILE_SAVE: Final Payload: ${json.encode(updatedProfile.toCreateJson())}');

        final result = await ProfileService().updateProfile(updatedProfile);
        debugPrint('PROFILE_SAVE: Update Success. New Status: ${result.status}');
        
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile saved successfully'), backgroundColor: Colors.green),
           );
          if (widget.onSaveSuccess != null) {
             widget.onSaveSuccess!();
          } else {
             Navigator.pop(context);
          }
        }
      } catch (e) {
        debugPrint('PROFILE_SAVE_ERROR: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }





  Widget _buildFileUpload(String label, String? fileName, VoidCallback onTap, {VoidCallback? onView, VoidCallback? onRemove, bool isRequired = false, FormFieldValidator<String>? validator}) {
    return FormField<String>(
      key: ValueKey('$label$fileName'), // Ensure unique key per field
      initialValue: fileName,
      validator: validator,
      builder: (FormFieldState<String> state) {
        bool hasFile = state.value != null && state.value!.isNotEmpty;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    text: label,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                    children: [
                      if (isRequired)
                        const TextSpan(
                          text: ' *',
                          style: TextStyle(color: Colors.red),
                        ),
                    ],
                  ),
                ),
                if (hasFile)
                  const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 16),
                      SizedBox(width: 4),
                      Text('Uploaded', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            CustomPaint(
              painter: !hasFile ? _DashedBorderPainter(color: state.hasError ? Colors.red : Colors.grey.shade300) : null,
              child: Container(
                decoration: BoxDecoration(
                  color: hasFile ? const Color(0xFFF0FDFF) : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: hasFile 
                      ? Border.all(color: const Color(0xFF00BCD4).withOpacity(0.3)) 
                      : (state.hasError ? Border.all(color: Colors.red) : null), // Red border on error
                ),
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: hasFile ? const Color(0xFF00BCD4) : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: hasFile ? [
                              BoxShadow(
                                color: const Color(0xFF00BCD4).withOpacity(0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ] : null,
                          ),
                          child: Text(
                            'Browse...',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: hasFile ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            hasFile ? fileName! : 'Or drop files here',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: hasFile ? Colors.black87 : Colors.grey.shade400,
                              fontWeight: hasFile ? FontWeight.w500 : FontWeight.normal,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (hasFile) ...[
                          if (onView != null)
                            _buildActionButton(
                              icon: Icons.visibility_outlined,
                              onTap: onView,
                              color: const Color(0xFF00BCD4),
                              tooltip: 'View Document',
                            ),
                          const SizedBox(width: 8),
                          if (onRemove != null)
                            _buildActionButton(
                              icon: Icons.close_rounded,
                              onTap: onRemove,
                              color: Colors.red.shade400,
                              tooltip: 'Remove',
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  state.errorText!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildActionButton({required IconData icon, required VoidCallback onTap, required Color color, String? tooltip}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;
  final double borderRadius;

  _DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.0,
    this.dashWidth = 5.0,
    this.dashSpace = 3.0,
    this.borderRadius = 8.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromLTRBR(0, 0, size.width, size.height, Radius.circular(borderRadius));
    final Path path = Path()..addRRect(rrect);

    final Path dashedPath = Path();
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        dashedPath.addPath(
          metric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }
    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
