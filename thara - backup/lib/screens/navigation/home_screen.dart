import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pie_chart/pie_chart.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../services/admin_service.dart';
import '../../services/notification_api_service.dart';

import 'package:thara/screens/navigation/account_screen.dart';

import '../farmer/farmer_list_screen.dart';
import '../animal/animal_list_screen.dart';
import '../ai/ai_schedule_screen.dart';
import '../../services/profile_service.dart';
import '../../models/user_profile_model.dart';
import '../inventory/inventory_screen.dart';
import 'profile_status_screens.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/login_screen.dart';

// Main Navigation Wrapper - Use this instead of DoctorHomeScreen
class MainNavigationWrapper extends StatefulWidget {
  const MainNavigationWrapper({super.key});

  @override
  State<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends State<MainNavigationWrapper> {
  int selectedIndex = 0;
  final GlobalKey<FarmerListPageState> _farmerListKey = GlobalKey();
  final GlobalKey<AnimalListPageState> _animalListKey = GlobalKey();

  void _navigateToTab(int index, {bool openForm = false, String? message}) {
    setState(() {
      selectedIndex = index;
    });

    if (openForm) {
      // Small delay to allow IndexedStack to build the new tab if it hasn't yet
      Future.delayed(const Duration(milliseconds: 100), () {
        if (index == 1) {
          _farmerListKey.currentState?.showAddForm();
        } else if (index == 2) {
          _animalListKey.currentState?.showAddForm();
        }
      });
    }

    if (message != null) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: const Color(0xFF00BCD4),
              duration: const Duration(seconds: 4),
            ),
          );
        }
      });
    }
  }

  late final List<Widget> _screens;
  UserProfile? _userProfile;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _screens = [
      DoctorHomeContent(onNavigate: _navigateToTab),
      FarmerListPage(key: _farmerListKey),
      AnimalListPage(key: _animalListKey),
      const AIScheduleScreen(),
    ];
    _refreshData();
  }

  Future<void> _refreshData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    
    debugPrint('MainWrapper: Initializing data...');
    await _fetchProfile();
    
    if (mounted) {
      setState(() => _isLoading = false);
      debugPrint('MainWrapper: Initialization complete. Status: ${_userProfile?.status}');
    }
  }

  Future<void> _fetchProfile() async {
    try {
      final profile = await ProfileService().getProfile();
      if (mounted) {
        setState(() {
          _userProfile = profile;
        });
      }

      // Automatically update FCM token if it changes or is missing
      try {
        debugPrint('MainWrapper: Checking FCM token status...');
        final fcmToken = await NotificationApiService().getFCMToken();
        debugPrint('MainWrapper: Current Device Token: $fcmToken');
        debugPrint('MainWrapper: Profile Backend Token: ${profile.fcmToken}');
        
        if (fcmToken != null && fcmToken != profile.fcmToken) {
          debugPrint('MainWrapper: Token mismatch found. Updating FCM token...');
          await ProfileService().updateProfile(profile.copyWith(fcmToken: fcmToken));
          debugPrint('MainWrapper: FCM token updated successfully on backend');
        } else {
          debugPrint('MainWrapper: FCM token is already up to date.');
        }
      } catch (fcmError) {
        debugPrint('MainWrapper: CRITICAL Error in FCM registration: $fcmError');
      }

<<<<<<< HEAD
    } on AccountRevokedException catch (e) {
      debugPrint('MainWrapper: Account revoked - $e');
      if (mounted) {
        setState(() {
          _userProfile = _userProfile?.copyWith(
            approvalStatus: 'revoked',
            status: 'revoked',
            revocationReason: e.reason,
          ) ?? UserProfile(
            id: '',
            displayName: '',
            firstName: '',
            lastName: '',
            email: '',
            mobile: '',
            approvalStatus: 'revoked',
            status: 'revoked',
            revocationReason: e.reason,
          );
        });
      }
=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
    } on UnauthorizedException catch (e) {
      debugPrint('MainWrapper: Session expired - $e');
      // Session expired, redirect to login
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const DoctorLoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint('MainWrapper: Error loading profile: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF00BCD4)),
        ),
      );
    }

    // Gatekeeping: Check status
    debugPrint('MainWrapper: Gatekeeping - Status: ${_userProfile?.status}, SeenApproved: ${_userProfile?.hasSeenApprovalNotification}');
    
    // 0. Revoked
    if (_userProfile?.approvalStatus == 'revoked' || _userProfile?.status == 'revoked') {
      debugPrint('MainWrapper: Showing AccessRevokedScreen');
      return AccessRevokedScreen(userProfile: _userProfile);
    }

    // 1. Under Review
    if (_userProfile?.status == 'under_review') {
      debugPrint('MainWrapper: Showing ApplicationReviewScreen');
      return ApplicationReviewScreen(userProfile: _userProfile, onRefresh: _refreshData);
    }

    // 2. Rejected
    if (_userProfile?.status == 'rejected' || _userProfile?.approvalStatus == 'rejected') {
      debugPrint('MainWrapper: Showing AccountRejectedScreen');
      return AccountRejectedScreen(userProfile: _userProfile, onRefresh: _refreshData);
    }
    
    // 3. Account Approved (Show Once)
    // Show if (Approved OR Active) AND Not Seen Yet (from backend)
    if ((_userProfile?.status == 'approved' || _userProfile?.status == 'active') && _userProfile?.hasSeenApprovalNotification == false) {
      debugPrint('MainWrapper: Showing AccountApprovedScreen (Backend Flag: false)');
      return AccountApprovedScreen(
        userProfile: _userProfile,
        onRefresh: () async {
           debugPrint('MainWrapper: User clicked Lets Explore');
           try {
             await ProfileService().acknowledgeNotification();
             if (mounted) {
               setState(() {
                 // Optimistically update status to active for UI consistency
                 // and mark notification as seen locally to prevent flicker
                 _userProfile = _userProfile?.copyWith(
                    status: 'active',
                    hasSeenApprovalNotification: true
                 );
               });
             }
           } catch (e) {
             debugPrint('MainWrapper: Failed to acknowledge notification: $e');
             // Even if API fails, we might want to proceed locally for this session?
             // For now, let's just update locally so user isn't stuck.
             if (mounted) {
                setState(() {
                 _userProfile = _userProfile?.copyWith(
                    status: 'active',
                    hasSeenApprovalNotification: true
                 );
               });
             }
           }
        },
      );
    } 
    
    // 3. Pending / Incomplete
    // Show if NOT active AND NOT approved (and NOT under_review handled above)
    // This catches 'incomplete', 'rejected', or null status (if profile exists but status invalid)
    if (_userProfile?.status != 'active' && _userProfile?.status != 'approved' && _userProfile != null) {
       debugPrint('MainWrapper: Showing PendingDetailsScreen');
       return PendingDetailsScreen(userProfile: _userProfile, onRefresh: _refreshData);
    }

    // 4. Active Dashboard
    debugPrint('MainWrapper: Showing Active Dashboard');
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    final List<Map<String, dynamic>> navItems = [
      {"icon": "lib/icons/home-bnb.svg", "label": "Home"},
      {"icon": "lib/icons/farmer-bnb.svg", "label": "Farmer"},
      {"icon": "lib/icons/animal-bnb.svg", "label": "Animal"},
      {"icon": "lib/icons/diagnosis.svg", "label": "Diagnosis"},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, -2),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(navItems.length, (index) {
          final isSelected = selectedIndex == index;
          return GestureDetector(
            onTap: () => setState(() => selectedIndex = index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF00BCD4)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: SvgPicture.asset(
                    navItems[index]["icon"] as String,
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(
                      isSelected ? Colors.white : Colors.black87,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  navItems[index]["label"] as String,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFF00BCD4)
                        : Colors.black87,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// Home Screen Content (extracted from DoctorHomeScreen)
class DoctorHomeContent extends StatefulWidget {
  final Function(int, {bool openForm, String? message}) onNavigate;
  const DoctorHomeContent({super.key, required this.onNavigate});

  @override
  State<DoctorHomeContent> createState() => _DoctorHomeContentState();
}

class _DoctorHomeContentState extends State<DoctorHomeContent> {
  String selectedPeriod = "This Week";
  UserProfile? _userProfile;
  Map<String, dynamic>? _dashboardStats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    // Only show full loading spinner if we don't have data yet
    if (_userProfile == null) {
      setState(() => _isLoading = true);
    }
    
    try {
      final profileService = ProfileService();
      final profile = await profileService.getProfile();
      final role = await profileService.getRole();
      
      Map<String, dynamic> stats = {};
      
      if (role == 'doctor' || role == 'ai_practitioner') {
        if (profile.id != null) {
          stats = await profileService.getProfileStats(profile.id!);
        }
      } else if (role == 'admin') {
        stats = await AdminService().getDashboardStats();
      }

      if (mounted) {
        setState(() {
          _userProfile = profile;
          _dashboardStats = stats;
          _isLoading = false;
        });
      }
    } on UnauthorizedException catch (e) {
      debugPrint('Home: Session expired - $e');
      // Session expired, redirect to login
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const DoctorLoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint('Home: Error loading data: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF00BCD4)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadData,
              color: const Color(0xFF00BCD4),
              backgroundColor: Colors.white,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Today's Overview",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF111827),
                          ),
                        ),
                      ],
                    ),
                    // const SizedBox(height: 12),
                    _buildOverviewGrid(),
                    const SizedBox(height: 24),
                    Text(
                      "Categories",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildCategoriesSection(),
                    const SizedBox(height: 24),
                    Text(
                      "Animals",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPieChartSection(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
                          ),
            ),
        ),
      ],
            ));
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE0F7FA),
            Color(0xFFFFFFFF),
          ],
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 16, 20, 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AccountScreen(),
                ),
              ).then((_) => _loadData());
            },
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 25,
                backgroundColor: Colors.grey.shade100,
                backgroundImage: (_userProfile?.profileImage != null &&
                        _userProfile!.profileImage!.isNotEmpty)
                    ? NetworkImage(_userProfile!.profileImage!)
                    : null,
                child: (_userProfile?.profileImage == null ||
                        _userProfile!.profileImage!.isEmpty)
                    ? Text(
                        (_userProfile?.displayName ?? 'A')
                            .substring(0, 1)
                            .toUpperCase(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFC5A358),
                        ),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hello, ${_userProfile?.displayName ?? 'Dr. User'}",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF111827),
                  ),
                ),
                Text(
                  "How you feel today?",
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade100),
            ),
            // child: IconButton(
            //   icon: const Icon(Icons.notifications_none_rounded,
            //       color: Color(0xFF111827), size: 26),
            //   onPressed: () {},
            // ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.7,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatCard(
          'Animals',
          '${_dashboardStats?['animals_count'] ?? 0}',
          'lib/images/cows.png',
        ),
        _buildStatCard(
          'Completed',
          '${_dashboardStats?['ai_completed'] ?? 0}',
          'lib/images/AI-completed.png',
        ),
        _buildStatCard(
          'Revenue',
          '₹${_dashboardStats?['revenue'] ?? 0}',
          'lib/images/revenue.png',
        ),
        _buildStatCard(
          'Treatment',
          '${_dashboardStats?['treatments'] ?? 0}',
          'lib/images/vaccine.png',
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, String imagePath) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF111827),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
              errorBuilder: (c, e, s) =>
                  const Icon(Icons.show_chart, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection() {
    final List<Map<String, dynamic>> categories = [
      {"title": "Add Farmers", "icon": Icons.people, "color": const Color(0xFF00BCD4)},
<<<<<<< HEAD
      {"title": "Add Animals", "icon": Icons.pets, "color": const Color(0xFF00BCD4)},
=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
      {"title": "Add AI/RX", "icon": Icons.vaccines, "color": const Color(0xFF00BCD4)},
      {"title": "Add FSS", "icon": Icons.medical_services, "color": const Color(0xFF00BCD4)},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: categories.asMap().entries.map((entry) {
        final int index = entry.key;
        final Map<String, dynamic> cat = entry.value;
        return Expanded(
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  if (cat["title"] == "Add Animals") {
                    widget.onNavigate(2, openForm: true);
                  } else if (cat["title"] == "Add Farmers") {
                    widget.onNavigate(1, openForm: true);
                  } else if (cat["title"] == "Add AI/RX") {
                    widget.onNavigate(2, message: "Please select any animal to add the artificial insemination details");
                  } else if (cat["title"] == "Add FSS") {
                    // Navigate to inventory screen with form open
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const InventoryScreen(openAddForm: true),
                      ),
                    );
                  }
                },
                child: Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    color: cat["color"] as Color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (cat["color"] as Color).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(cat["icon"] as IconData, color: Colors.white, size: 28),
                ),
              ),
              const SizedBox(height: 8),
              cat["title"] == "Add AI/RX"
                ? Text.rich(
                    TextSpan(
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF374151),
                      ),
                      children: [
                        const TextSpan(text: 'Add AI/R'),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.baseline,
                          baseline: TextBaseline.alphabetic,
                          child: Transform.translate(
                            offset: const Offset(0, 2),
                            child: Text(
                              'x',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF374151),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  )
                : Text(
                    cat["title"] as String,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF374151),
                    ),
                  ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPieChartSection() {
    final Map<String, dynamic>? distribution =
        _dashboardStats?['species_distribution'];

    Map<String, double> dataMap = {};
    if (distribution != null) {
      distribution.forEach((key, value) {
        final displayKey =
            key[0].toUpperCase() + key.substring(1).toLowerCase();
        dataMap[displayKey] = (value as num).toDouble();
      });
    }

    if (dataMap.isEmpty) {
      return Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pie_chart_rounded, size: 48, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              "No animals data available",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    List<Color> colorList = [
      const Color(0xFF00BCD4), // Cyan
      const Color(0xFF2A1ECD), // Indigo
      const Color(0xFFFF9800), // Orange
      const Color(0xFFE91E63), // Pink
      const Color(0xFF4CAF50), // Green
      const Color(0xFF9C27B0), // Purple
      const Color(0xFFFFC107), // Amber
      const Color(0xFF009688), // Teal
      const Color(0xFF795548), // Brown
      const Color(0xFF607D8B), // Blue Grey
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          PieChart(
            dataMap: dataMap,
            animationDuration: const Duration(milliseconds: 800),
            chartLegendSpacing: 32,
            chartRadius: MediaQuery.of(context).size.width / 2.5,
            colorList: colorList,
            initialAngleInDegree: 0,
            chartType: ChartType.disc,
            legendOptions: const LegendOptions(
              showLegendsInRow: true,
              legendPosition: LegendPosition.bottom,
              showLegends: true,
              legendShape: BoxShape.circle,
              legendTextStyle: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF4B5563),
                fontSize: 12,
              ),
            ),
            chartValuesOptions: const ChartValuesOptions(
              showChartValueBackground: false,
              showChartValues: true,
              showChartValuesInPercentage: true,
              showChartValuesOutside: false,
              decimalPlaces: 0,
              chartValueStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Placeholder screens for Animal and AI tabs
class AnimalPlaceholderScreen extends StatelessWidget {
  const AnimalPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Animal',
          style: GoogleFonts.inter(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pets, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'Animal Screen',
              style: TextStyle(fontSize: 20, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            Text(
              'Coming Soon',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }
}

class AIPlaceholderScreen extends StatelessWidget {
  const AIPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Artifical Insemination',
          style: GoogleFonts.inter(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.smart_toy, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'Artifical Insemination',
              style: TextStyle(fontSize: 20, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            Text(
              'Coming Soon',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }
}