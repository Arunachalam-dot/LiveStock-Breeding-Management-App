import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart' as fl;
import 'package:pie_chart/pie_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/profile_service.dart';
import '../../services/admin_service.dart';
import '../../models/user_profile_model.dart';
import '../../screens/auth/login_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> with SingleTickerProviderStateMixin {
  UserProfile? _userProfile;
  bool _isLoading = true;
  Map<String, dynamic>? _dashboardStats;
  TabController? _tabController;
  int _selectedTabIndex = 0;
  List<Map<String, dynamic>> _overallDoctors = [];
  List<Map<String, dynamic>> _overallAnimals = [];
  List<Map<String, dynamic>> _overallFarmers = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController!.addListener(() {
      if (_tabController!.index != _selectedTabIndex) {
        setState(() => _selectedTabIndex = _tabController!.index);
      }
    });
    _loadData();
  }

  Future<void> _loadData() async {
    // Only show full loading spinner if we don't have data yet
    if (_userProfile == null) {
      setState(() => _isLoading = true);
    }
    
    try {
      final adminService = AdminService();
      final results = await Future.wait([
        ProfileService().getProfile(),
        adminService.getDashboardStats(),
        adminService.getOverallDoctors(),
        adminService.getOverallAnimals(),
        adminService.getOverallFarmers(),
      ]);

      if (mounted) {
        setState(() {
          _userProfile = results[0] as UserProfile;
          _dashboardStats = results[1] as Map<String, dynamic>;
          _overallDoctors = results[2] as List<Map<String, dynamic>>;
          _overallAnimals = results[3] as List<Map<String, dynamic>>;
          _overallFarmers = results[4] as List<Map<String, dynamic>>;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading admin home data: $e');
      if (mounted) {
         setState(() {
           _isLoading = false;
           _dashboardStats ??= {};
         });
      }
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const DoctorLoginScreen()),
            (route) => false,
      );
    }
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.logout, color: Color(0xFFE53E3E), size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Logout Confirmation',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFE53E3E),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Are you sure you want to logout from the application?',
                style: GoogleFonts.inter(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF455A64),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 10,
                      ),
                      backgroundColor: const Color(0xFFE53E3E),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.pop(context); // Close dialog
                      await _logout();
                    },
                    child: Text(
                      'Logout',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFF00BCD4))));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: _userProfile?.profileImage != null && _userProfile!.profileImage!.isNotEmpty
                    ? Image.network(
                        _userProfile!.profileImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Center(
                          child: Text(
                            (_userProfile?.displayName ?? 'A').substring(0, 1).toUpperCase(),
                            style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358)),
                          ),
                        ),
                      )
                    : Center(
                        child: Text(
                          (_userProfile?.displayName ?? 'A').substring(0, 1).toUpperCase(),
                          style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358)),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${_userProfile?.displayName ?? 'Admin'}',
                  style: GoogleFonts.inter(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'How you feel today?',
                  style: GoogleFonts.inter(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: _showLogoutConfirmation,
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: _loadData,
        color: const Color(0xFF00BCD4),
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Today's Overview",
              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
            ),
            const SizedBox(height: 16),
            _buildOverviewGrid(),
            const SizedBox(height: 24),
            Text(
              "Animals",
              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
            ),
            const SizedBox(height: 12),
            _buildPieChart(),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Text(
              "Overall Data",
              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
            ),
            const SizedBox(height: 16),
            TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF00BCD4),
              unselectedLabelColor: Colors.grey,
              indicatorColor: const Color(0xFF00BCD4),
              indicatorWeight: 3,
              labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
              unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 14),
              tabs: const [
                Tab(text: 'Doctors'),
                Tab(text: 'Animals'),
                Tab(text: 'Farmers'),
              ],
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onHorizontalDragEnd: (details) {
                if (details.primaryVelocity == null) return;
                if (details.primaryVelocity! < 0 && _selectedTabIndex < 2) {
                  _tabController!.animateTo(_selectedTabIndex + 1);
                } else if (details.primaryVelocity! > 0 && _selectedTabIndex > 0) {
                  _tabController!.animateTo(_selectedTabIndex - 1);
                }
              },
              child: _selectedTabIndex == 0
                  ? _OverallDoctorsList(doctors: _overallDoctors)
                  : _selectedTabIndex == 1
                      ? _OverallAnimalsList(animals: _overallAnimals)
                      : _OverallFarmersList(farmers: _overallFarmers),
            ),
          ],
        ),
      ),
    ));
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
        _buildStatCard('Animals', '${_dashboardStats?['animals_count'] ?? 0}', 'lib/images/cows.png'),
        _buildStatCard('AI Completed', '${_dashboardStats?['ai_completed'] ?? 0}', 'lib/images/AI-completed.png'),
        _buildStatCard('Doctors', '${_dashboardStats?['doctors_count'] ?? 0}', 'lib/images/doctor.jpg'),
        _buildStatCard('AI Technicians', '${_dashboardStats?['ai_practitioners'] ?? 0}', 'lib/images/practitioner.png'),
        _buildStatCard('Treatment', '${_dashboardStats?['treatments'] ?? 0}', 'lib/images/vaccine.png'),
        _buildStatCard('Revenue', '\₹${_dashboardStats?['revenue'] ?? 0}', 'lib/images/revenue.png'),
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
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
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
                    style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
                errorBuilder: (c, e, s) => const Icon(Icons.image, color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart() {
    final Map<String, dynamic>? distribution = _dashboardStats?['species_distribution'];
    
    Map<String, double> dataMap = {};
    if (distribution != null) {
      distribution.forEach((key, value) {
        final displayKey = key[0].toUpperCase() + key.substring(1).toLowerCase();
        dataMap[displayKey] = (value as num).toDouble();
      });
    }

    if (dataMap.isEmpty) {
      dataMap = {"None": 100};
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
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          PieChart(
            dataMap: dataMap,
            animationDuration: const Duration(milliseconds: 800),
            chartLegendSpacing: 32,
            chartRadius: MediaQuery.of(context).size.width / 1.8,
            colorList: colorList,
            initialAngleInDegree: 0,
            chartType: ChartType.disc,
            legendOptions: const LegendOptions(
              showLegendsInRow: true,
              legendPosition: LegendPosition.bottom,
              showLegends: true,
              legendShape: BoxShape.circle,
              legendTextStyle: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12),
            ),
            chartValuesOptions: const ChartValuesOptions(
              showChartValueBackground: false,
              showChartValues: true,
              showChartValuesInPercentage: true,
              showChartValuesOutside: false,
              decimalPlaces: 0,
              chartValueStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverallDoctorsList extends StatelessWidget {
  final List<Map<String, dynamic>> doctors;
  const _OverallDoctorsList({required this.doctors});

  @override
  Widget build(BuildContext context) {
    if (doctors.isEmpty) return const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No doctors found')));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: doctors.length,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) => _buildDoctorCard(doctors[index]),
    );
  }

  Widget _buildDoctorCard(Map<String, dynamic> doc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildAvatar(
                doc['profile_image'], 
                doc['name'] ?? 'Doctor', 
                size: 50, 
                borderRadius: 8
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: Text(doc['name'] ?? '', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                        if ((doc['code'] ?? '').toString().isNotEmpty) ...[
                          const SizedBox(width: 8),
                          _buildCodeChip(doc['code']),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(doc['location'] ?? '', style: GoogleFonts.inter(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 4),
                    _buildRoleTag(doc['role'] ?? 'doctor'),
                  ],
                ),
              ),
              // IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert, color: Colors.grey, size: 20)),
            ],
          ),
          // const SizedBox(height: 12),
          // const Divider(height: 1),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildInfoChip('Animals - ${doc['animals_count'] ?? 0}'),
                const SizedBox(width: 8),
                _buildInfoChip('AI Treatment - ${doc['ai_treatment_count'] ?? 0}'),
                const SizedBox(width: 8),
                _buildInfoChip('Available Straw - ${doc['available_straw'] ?? 0}'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeChip(String code) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: const Color(0xFFE0F7FA), borderRadius: BorderRadius.circular(4)),
      child: Text(code, style: GoogleFonts.inter(fontSize: 9, color: const Color(0xFF00796B), fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildRoleTag(String role) {
    final isDr = role.toLowerCase() == 'doctor';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isDr ? Colors.blue.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        isDr ? 'Doctor' : 'AI Technician',
        style: GoogleFonts.inter(fontSize: 10, color: isDr ? Colors.blue.shade700 : Colors.orange.shade700, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildInfoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey.shade200)),
      child: Text(text, style: GoogleFonts.inter(fontSize: 10, color: Colors.black87)),
    );
  }

  Widget _buildAvatar(String? imageUrl, String name, {double size = 40, double borderRadius = 8}) {
    final initials = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?';
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: size,
        height: size,
        color: Colors.grey.shade100,
        child: (imageUrl != null && imageUrl.isNotEmpty)
            ? Image.network(
                imageUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Center(
                  child: Text(initials, style: TextStyle(fontSize: size * 0.4, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358))),
                ),
              )
            : Center(
                child: Text(initials, style: TextStyle(fontSize: size * 0.4, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358))),
              ),
      ),
    );
  }
}

class _OverallAnimalsList extends StatelessWidget {
  final List<Map<String, dynamic>> animals;
  const _OverallAnimalsList({required this.animals});

  @override
  Widget build(BuildContext context) {
    if (animals.isEmpty) return const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No animals found')));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: animals.length,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) => _buildAnimalCard(animals[index]),
    );
  }

  Widget _buildAnimalCard(Map<String, dynamic> animal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(animal['name'] ?? '', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              _buildSpeciesChip(animal['species'] ?? ''),
              const Spacer(),
              // IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert, color: Colors.grey, size: 20)),
            ],
          ),
          Text(animal['pet_id'] ?? '', style: GoogleFonts.inter(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStaffRow(animal['doctor'], label: 'Doctor'),
                    if (animal['practitioner'] != null) ...[
                      const SizedBox(height: 6),
                      _buildStaffRow(animal['practitioner'], label: 'Practitioner'),
                    ],
                  ],
                ),
              ),
              Container(width: 1, height: 40, color: Colors.grey.shade200, margin: const EdgeInsets.symmetric(horizontal: 12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStaffRow(animal['farmer'], label: 'Farmer'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpeciesChip(String s) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(20)),
      child: Text(s, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green.shade700)),
    );
  }

  Widget _buildStaffRow(Map<String, dynamic>? staff, {required String label}) {
    if (staff == null) return const SizedBox();
    final name = staff['name'] ?? label;
    final imageUrl = staff['profile_image'] ?? staff['farmer_photo'];
    final initials = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?';

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Container(
            width: 32,
            height: 32,
            color: Colors.grey.shade100,
            child: (imageUrl != null && imageUrl.isNotEmpty)
                ? Image.network(
                    imageUrl,
                    width: 32,
                    height: 32,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Center(
                      child: Text(initials, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358))),
                    ),
                  )
                : Center(
                    child: Text(initials, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358))),
                  ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(child: Text(staff['name'] ?? '', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                  if (staff['code'] != null) ...[
                    const SizedBox(width: 4),
                    _buildTinyCodeChip(staff['code']),
                  ],
                ],
              ),
              Text(label, style: GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTinyCodeChip(String code) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(color: const Color(0xFFE0F7FA), borderRadius: BorderRadius.circular(3)),
      child: Text(code, style: GoogleFonts.inter(fontSize: 8, color: const Color(0xFF00796B), fontWeight: FontWeight.bold)),
    );
  }
}

class _OverallFarmersList extends StatelessWidget {
  final List<Map<String, dynamic>> farmers;
  const _OverallFarmersList({required this.farmers});

  @override
  Widget build(BuildContext context) {
    if (farmers.isEmpty) return const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No farmers found')));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: farmers.length,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) => _buildFarmerCard(farmers[index]),
    );
  }

  Widget _buildFarmerCard(Map<String, dynamic> farmer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildAvatar(
                farmer['farmer_photo'], 
                farmer['name'] ?? 'Farmer', 
                size: 50, 
                borderRadius: 8
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(farmer['name'] ?? '', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold)),
                    Text(farmer['location'] ?? '', style: GoogleFonts.inter(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(farmer['mobile'] ?? '', style: GoogleFonts.inter(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              // IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert, color: Colors.grey, size: 20)),
            ],
          ),
          // const SizedBox(height: 12),
          // const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMetricChip('Animals - ${farmer['animals_count'] ?? 0}'),
              const SizedBox(width: 8),
              if (farmer['doctor'] != null)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey.shade200)),
                    child: Row(
                      children: [
                        Text('Doctor: ', style: GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
                        Flexible(child: Text(farmer['doctor']['name'] ?? '', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 4),
                        _buildTinyCodeChip(farmer['doctor']['code'] ?? ''),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricChip(String t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey.shade200)),
      child: Text(t, style: GoogleFonts.inter(fontSize: 10, color: Colors.black87)),
    );
  }

  Widget _buildTinyCodeChip(String code) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(color: const Color(0xFFE0F7FA), borderRadius: BorderRadius.circular(3)),
      child: Text(code, style: GoogleFonts.inter(fontSize: 8, color: const Color(0xFF00796B), fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildAvatar(String? imageUrl, String name, {double size = 40, double borderRadius = 8}) {
    final initials = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?';
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: size,
        height: size,
        color: Colors.grey.shade100,
        child: (imageUrl != null && imageUrl.isNotEmpty)
            ? Image.network(
                imageUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Center(
                  child: Text(initials, style: TextStyle(fontSize: size * 0.4, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358))),
                ),
              )
            : Center(
                child: Text(initials, style: TextStyle(fontSize: size * 0.4, fontWeight: FontWeight.bold, color: const Color(0xFFC5A358))),
              ),
      ),
    );
  }
}
