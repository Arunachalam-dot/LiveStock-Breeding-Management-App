import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/farmer_models.dart';
import '../../services/farmer_service.dart';
import '../../services/profile_service.dart';
import '../../widgets/ai_timeline_widget.dart';
import '../../widgets/vaccine_details_bottom_sheet.dart';
import '../../widgets/ai_details_bottom_sheet.dart';
import 'farmer_list_screen.dart';
import 'package:url_launcher/url_launcher.dart';

/// Farmer detail page showing profile, animals, and AI/Treatment records.
class FarmerDetailPage extends StatefulWidget {
  final Map<String, dynamic> farmerData;

  const FarmerDetailPage({super.key, required this.farmerData});

  @override
  State<FarmerDetailPage> createState() => _FarmerDetailPageState();
}

class _FarmerDetailPageState extends State<FarmerDetailPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int? _selectedAnimalIndex;
  List<AIRecord> _aiRecords = [];
  List<TreatmentRecord> _treatmentRecords = [];
  late Map<String, dynamic> _farmerData;
  String? _userRole;

  // Role detection helper
  bool get _isDoctor => _userRole == 'doctor';
  bool get _shouldShowTreatment => _isDoctor;

  @override
  void initState() {
    super.initState();
    _farmerData = Map<String, dynamic>.from(widget.farmerData);
    // Initialize TabController with length 1 (AI Technician default)
    // Will be updated to 2 if user is a doctor
    _tabController = TabController(length: 1, vsync: this);
    _loadUserRole();
    _initializeSelectedAnimal();
    // Refresh data immediately to get full details (animals list, etc.)
    _refreshFarmerData();
  }

  Future<void> _loadUserRole() async {
    final role = await ProfileService().getRole();
    if (mounted) {
      setState(() {
        _userRole = role;
        // Update TabController length based on role
        final newLength = _shouldShowTreatment ? 2 : 1;
        if (_tabController.length != newLength) {
          _tabController.dispose();
          _tabController = TabController(
            length: newLength,
            vsync: this,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _initializeSelectedAnimal() {
    final animals = _animals;
    if (animals.isNotEmpty) {
      _selectedAnimalIndex = 0;
      _loadRecordsForSelectedAnimal();
    }
  }

  List<dynamic> get _animals =>
      _farmerData['animals'] as List<dynamic>? ?? [];

  /// Refresh farmer data from API
  Future<void> _refreshFarmerData() async {
    try {
      final farmerId = _farmerData['id'];
      if (farmerId == null) return;
      
      final farmer = await FarmerService().getFarmerById(farmerId);
      setState(() {
        _farmerData = farmer.toDisplayMap();
        // If no animal was selected, select the first/last one. 
        // Otherwise, keep the current selection and just reload records.
        if (_selectedAnimalIndex == null && _animals.isNotEmpty) {
          _selectedAnimalIndex = 0;
        }
        _loadRecordsForSelectedAnimal();
      });
    } catch (e) {
      debugPrint('Error refreshing farmer data: $e');
    }
  }

  Map<String, dynamic>? get _selectedAnimal {
    if (_selectedAnimalIndex == null || _selectedAnimalIndex! >= _animals.length) {
      return null;
    }
    return _animals[_selectedAnimalIndex!] as Map<String, dynamic>;
  }

  Future<void> _loadRecordsForSelectedAnimal() async {
    final animal = _selectedAnimal;
    if (animal == null) {
      if (mounted) {
        setState(() {
          _aiRecords = [];
          _treatmentRecords = [];
        });
      }
      return;
    }

    final animalId = animal['id']?.toString();
    if (animalId == null) return;

    // Clear old data immediately to avoid stale flash
    if (mounted) {
      setState(() {
        _aiRecords = [];
        _treatmentRecords = [];
      });
    }

    // Fetch latest records from API
    try {
      final fetchedAI = await FarmerService().getAIRecords(animalId);

      // Only fetch treatment records for doctors
      List<TreatmentRecord> fetchedTreat = [];
      if (_shouldShowTreatment) {
        fetchedTreat = await FarmerService().getTreatmentRecords(animalId);
      }

      if (mounted) {
        setState(() {
          _aiRecords = fetchedAI;
          _treatmentRecords = fetchedTreat;
        });
      }
    } catch (e) {
      debugPrint('Error fetching animal records: $e');
    }
  }

  /// Automatically mark previous "Inseminated" AI as "Failed" when adding new AI
  /// This handles the scenario where animal came back into heat
  Future<void> _autoFailPreviousAI(String animalId) async {
    try {
      // Get all AI records for this animal
      final aiRecords = await FarmerService().getAIRecords(animalId);

      if (aiRecords.isEmpty) return;

      // Find the latest AI record
      final latestAI = aiRecords.first;

      // Check if latest AI is still "Inseminated" (pending)
      final status = latestAI.status.toLowerCase();
      if (status == 'inseminated' || status == 'injected') {
        // Mark it as Failed since farmer is adding new AI (animal in heat again)
        await FarmerService().updateAIStatus(
          latestAI.aiId,
          'Failed',
        );

        // Update local state
        setState(() {
          final index = _aiRecords.indexWhere((r) => r.aiId == latestAI.aiId);
          if (index != -1) {
            _aiRecords[index] = AIRecord(
              aiId: latestAI.aiId,
              veterinarianName: latestAI.veterinarianName,
              veterinarianImage: latestAI.veterinarianImage,
              dateOfAI: latestAI.dateOfAI,
              oestrusEndDate: latestAI.oestrusEndDate,
              calvingStartDate: latestAI.calvingStartDate,
              endDate: latestAI.endDate,
              status: 'Failed',
              isPreviouslyInseminated: latestAI.isPreviouslyInseminated,
              lastCalvingDate: latestAI.lastCalvingDate,
              serviceFee: latestAI.serviceFee,
              strawType: latestAI.strawType,
              strawUsed: latestAI.strawUsed,
              dischargeNature: latestAI.dischargeNature,
              aiExperience: latestAI.aiExperience,
              diagnosisInterval: latestAI.diagnosisInterval,
              notes: latestAI.notes,
              doctorName: latestAI.doctorName,
              userId: latestAI.userId,
              statusUpdateDate: DateTime.now(),
              oestrusFromDate: latestAI.oestrusFromDate,
              oestrusToDate: latestAI.oestrusToDate,
              calvingFromDate: latestAI.calvingFromDate,
              calvingToDate: latestAI.calvingToDate,
              diagnosisDate: latestAI.diagnosisDate,
            );
          }
        });

        debugPrint('✅ Auto-failed previous AI (${latestAI.aiId}) as animal is in heat again');
      } else {
        debugPrint('ℹ️  Previous AI status is "$status" - not auto-failing');
      }
    } catch (e) {
      debugPrint('⚠️  Error auto-failing previous AI: $e');
      // Don't throw error - allow new AI to be added even if auto-fail fails
    }
  }

  List<AIRecord> _parseAIRecords(List<dynamic> list) {
    return list.map<AIRecord>((e) {
      if (e is AIRecord) return e;
      return AIRecord.fromJson(e as Map<String, dynamic>);
    }).toList();
  }

  List<TreatmentRecord> _parseTreatmentRecords(List<dynamic> list) {
    return list.map<TreatmentRecord>((e) {
      if (e is TreatmentRecord) return e;
      return TreatmentRecord.fromJson(e as Map<String, dynamic>);
    }).toList();
  }

  void _selectAnimal(int index) {
    setState(() => _selectedAnimalIndex = index);
    _loadRecordsForSelectedAnimal();
  }

  void _showVaccineDetailsSheet() {
    if (_animals.isEmpty) {
      _showErrorSnackBar('Please add an animal first');
      return;
    }

    if (_tabController.index == 0) {
      // AI Tab
      final species = _selectedAnimal?['species'] ?? _selectedAnimal?['type'] ?? 'Cow';
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => AIDetailsBottomSheet(
          animalSpecies: species,
          onSave: (record) async {
            try {
              final animalId = _selectedAnimal?['id'];
              if (animalId == null) {
                _showErrorSnackBar('No animal selected');
                return;
              }

              // Auto-fail previous inseminated AI before adding new one
              await _autoFailPreviousAI(animalId.toString());

              final savedRecord = await FarmerService().addAIRecord(animalId.toString(), record);
              setState(() {
                _aiRecords.insert(0, savedRecord);
              });

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('AI Details saved successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            } catch (e) {
              _showErrorSnackBar('Failed to save AI record: $e');
            }
          },
        ),
      );
    } else {
      // Treatment tab
      final animalId = _selectedAnimal?['id']?.toString();
      if (animalId == null) {
        _showErrorSnackBar('No animal selected');
        return;
      }
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => VaccineDetailsBottomSheet(
          animalId: animalId,
          onSave: (data) async {
            final savedRecord = await FarmerService().addTreatmentRecord(animalId, data);
            setState(() {
              _treatmentRecords.insert(0, savedRecord);
            });
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Treatment details saved successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
        ),
      );
    }
  }

  void _editTreatment(TreatmentRecord record) {
    final animalId = _selectedAnimal?['id']?.toString();
    if (animalId == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VaccineDetailsBottomSheet(
        animalId: animalId,
        editRecord: record,
        onSave: (data) async {
          final updated = await FarmerService().updateTreatmentRecord(record.id, data);
          setState(() {
            final idx = _treatmentRecords.indexWhere((r) => r.id == record.id);
            if (idx != -1) {
              _treatmentRecords[idx] = updated;
            }
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Treatment updated successfully'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      ),
    );
  }

  void _deleteTreatment(TreatmentRecord record) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.delete_outline, color: Colors.red, size: 24),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      'Delete Confirmation',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(ctx, false),
                    icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Are you sure you want to permanently delete this treatment record${record.tentativeDiagnosis.isNotEmpty ? ' "${record.tentativeDiagnosis}"' : ''}?',
                style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('Cancel', style: TextStyle(color: Color(0xFF455A64), fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(ctx, true);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      backgroundColor: const Color(0xFFD32F2F),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).then((confirmed) async {
      if (confirmed != true) return;
      try {
        await FarmerService().deleteTreatmentRecord(record.id);
        setState(() {
          _treatmentRecords.removeWhere((r) => r.id == record.id);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Treatment deleted successfully'),
              backgroundColor: Color(0xFF66BB6A),
            ),
          );
        }
      } catch (e) {
        if (mounted) _showErrorSnackBar('Failed to delete: $e');
      }
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.orange),
    );
  }

  void _showAddAnimalSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddFarmerBottomSheet(
        existingFarmer: _farmerData,
        onSave: (success) async {
          if (success) {
            // Refresh the farmer data from API to get the new animal
            await _refreshFarmerData();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Animal added successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          }
        },
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: _buildAppBar(),
      floatingActionButton: _buildFAB(),
      body: Column(
        children: [
          _FarmerHeader(
            farmerData: _farmerData,
            animals: _animals,
            selectedAnimalIndex: _selectedAnimalIndex,
            onAnimalSelected: _selectAnimal,
            onAddAnimal: _showAddAnimalSheet,
          ),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _AIRecordsTab(
                  records: _aiRecords,
                  species: _selectedAnimal?['species'] ?? _selectedAnimal?['type'] ?? 'Cow',
                  onStatusUpdate: (record, newStatus) async {
                    try {
                      await FarmerService().updateAIStatus(record.aiId.toString(), newStatus);

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Status updated to $newStatus successfully'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        _refreshFarmerData();
                      }
                    } catch (e) {
                      if (mounted) {
                        _showErrorSnackBar('Failed to update status: $e');
                      }
                    }
                  },
                ),
<<<<<<< HEAD
                if (_shouldShowTreatment) _TreatmentRecordsTab(
                  records: _treatmentRecords,
                  onEdit: (record) => _editTreatment(record),
                  onDelete: (record) => _deleteTreatment(record),
                ),
=======
                if (_shouldShowTreatment) _TreatmentRecordsTab(records: _treatmentRecords),
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
              ],
            ),
          ),
        ],
      ),
      // bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'Farmer Details',
        style: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      backgroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      leading: const BackButton(color: Colors.black),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton(
      heroTag: 'farmer_details_fab',
      onPressed: _showVaccineDetailsSheet,
      backgroundColor: AppColors.primary,
      child: const Icon(Icons.add, color: Colors.white),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primary,
        unselectedLabelColor: Colors.grey,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        tabs: [
          const Tab(text: 'AI'),
          if (_shouldShowTreatment) const Tab(text: 'Treatment'),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavBarItem(
                icon: Icons.home_outlined,
                label: 'Home',
                isSelected: false,
              ),
              _NavBarItem(
                icon: Icons.person_outline,
                label: 'Farmer',
                isSelected: true,
                selectedColor: AppColors.primary,
              ),
              _NavBarItem(
                icon: Icons.pets_outlined,
                label: 'Animal',
                isSelected: false,
              ),
              _NavBarItem(
                icon: Icons.auto_awesome_outlined,
                label: 'AI',
                isSelected: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// FARMER HEADER WIDGET

class _FarmerHeader extends StatelessWidget {
  final Map<String, dynamic> farmerData;
  final List<dynamic> animals;
  final int? selectedAnimalIndex;
  final ValueChanged<int> onAnimalSelected;
  final VoidCallback? onAddAnimal;

  const _FarmerHeader({
    required this.farmerData,
    required this.animals,
    required this.selectedAnimalIndex,
    required this.onAnimalSelected,
    this.onAddAnimal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Column(
        children: [
          _buildProfileSection(),
          const SizedBox(height: 16),
          _buildActionButtons(),
          const SizedBox(height: 20),
          _AnimalCardsRow(
            animals: animals,
            selectedIndex: selectedAnimalIndex,
            onAnimalSelected: onAnimalSelected,
            onAddAnimal: onAddAnimal,
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    final name = farmerData['name'] ?? farmerData['owner_name'] ?? 'Unknown';
    final location = farmerData['location'] ?? farmerData['address'] ?? '';
    final image = farmerData['image'] ?? '';

    final initials = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '';

    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFF5E6CA),
            border: Border.all(color: const Color(0xFFC5A358), width: 3),
          ),
          child: ClipOval(
            child: (image != null && image.toString().isNotEmpty)
                ? Image.network(
                    image,
                    width: 140,
                    height: 140,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => 
                        Center(child: Text(initials, style: const TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: Color(0xFFC5A358)))),
                  )
                : Center(child: Text(initials, style: const TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: Color(0xFFC5A358)))),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          location.isNotEmpty ? '$name ($location)' : name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    final email = farmerData['email'] ?? '';
    final phone = farmerData['phone'] ?? farmerData['mobile'] ?? '';

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // _ActionButton(
        //   icon: Icons.mail_outline,
        //   label: 'Mail',
        //   onTap: () async {
        //     if (email.isEmpty) return;
        //     final Uri emailLaunchUri = Uri(
        //       scheme: 'mailto',
        //       path: email,
        //     );
        //     if (await canLaunchUrl(emailLaunchUri)) {
        //       await launchUrl(emailLaunchUri);
        //     }
        //   },
        // ),
        // const SizedBox(width: 12),
        _ActionButton(
          icon: Icons.phone_outlined,
          label: 'Call',
          onTap: () async {
            if (phone.isEmpty) return;
            final Uri phoneLaunchUri = Uri(
              scheme: 'tel',
              path: phone,
            );
            if (await canLaunchUrl(phoneLaunchUri)) {
              await launchUrl(phoneLaunchUri);
            }
          },
        ),
      ],
    );
  }
}

// ACTION BUTTON WIDGET
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ANIMAL CARDS ROW WIDGET

class _AnimalCardsRow extends StatelessWidget {
  final List<dynamic> animals;
  final int? selectedIndex;
  final ValueChanged<int> onAnimalSelected;
  final VoidCallback? onAddAnimal;

  const _AnimalCardsRow({
    required this.animals,
    required this.selectedIndex,
    required this.onAnimalSelected,
    this.onAddAnimal,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: animals.length + 1,
        itemBuilder: (context, index) {
          // Last item is the Add Animal button
          if (index == animals.length) {
            return _AddAnimalButton(onTap: onAddAnimal);
          }

          final animal = animals[index] as Map<String, dynamic>;
          final isSelected = selectedIndex == index;

          return _AnimalCard(
            name: animal['name'] ?? animal['breed'] ?? animal['notes'] ?? animal['species'] ?? '',
            type: animal['species'] ?? '',
            petId: animal['pet_id'] ?? animal['petId'] ?? '',
            isSelected: isSelected,
            onTap: () => onAnimalSelected(index),
          );
        },
      ),
    );
  }
}

// ADD ANIMAL BUTTON WIDGET
class _AddAnimalButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _AddAnimalButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 20, color: Colors.grey.shade600),
            const SizedBox(height: 4),
            Text(
              'Add Animal',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ANIMAL CARD WIDGET
class _AnimalCard extends StatelessWidget {
  final String name;
  final String type;
  final String petId;
  final bool isSelected;
  final VoidCallback onTap;

  const _AnimalCard({
    required this.name,
    required this.type,
    required this.petId,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.05) : Colors.white,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.primary : Colors.black,
                  ),
                ),
                if (petId.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    petId,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                type,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.green,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// AI RECORDS TAB WIDGET

class _AIRecordsTab extends StatelessWidget {
  final List<AIRecord> records;
  final Function(AIRecord, String) onStatusUpdate;
  final String species;

  const _AIRecordsTab({
    required this.records,
    required this.onStatusUpdate,
    required this.species,
  });

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return _EmptyState(
        svgPath: 'lib/icons/empty-AI.svg',
        message: 'No AI records found',
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: AITimelineWidget(
        records: records,
        onStatusUpdate: onStatusUpdate,
        species: species,
      ),
    );
  }
}

// =============================================================================
// TREATMENT RECORDS TAB WIDGET
// =============================================================================

class _TreatmentRecordsTab extends StatelessWidget {
  final List<TreatmentRecord> records;
  final Function(TreatmentRecord) onEdit;
  final Function(TreatmentRecord) onDelete;

  const _TreatmentRecordsTab({
    required this.records,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return _EmptyState(
        svgPath: 'lib/icons/empty-treatment.svg',
        message: 'No treatment records found',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: records.length,
      itemBuilder: (context, index) {
        return _TreatmentRecordCard(
          record: records[index],
          onEdit: () => onEdit(records[index]),
          onDelete: () => onDelete(records[index]),
        );
      },
    );
  }
}

// TREATMENT RECORD CARD WIDGET

class _TreatmentRecordCard extends StatefulWidget {
  final TreatmentRecord record;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TreatmentRecordCard({
    required this.record,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_TreatmentRecordCard> createState() => _TreatmentRecordCardState();
}

class _TreatmentRecordCardState extends State<_TreatmentRecordCard> {
  bool _isExpanded = false;

  String _formatDate(DateTime date) {
    final d = date.toLocal();
    final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}';
  }

  String _drugsSummary(List<DrugEntry> drugs) {
    if (drugs.isEmpty) return '';
    if (drugs.length == 1) return drugs.first.drugName;
    return '${drugs.first.drugName} +${drugs.length - 1} more';
  }

  @override
  Widget build(BuildContext context) {
    final record = widget.record;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _isExpanded ? AppColors.primary.withOpacity(0.3) : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // Compact card — always visible
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left: Date column
                  Container(
                    width: 42,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      children: [
                        Text(
                          record.treatmentDate.day.toString().padLeft(2, '0'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][record.treatmentDate.month - 1],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primary.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Middle: Diagnosis + drugs summary
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.tentativeDiagnosis.isNotEmpty
                              ? record.tentativeDiagnosis
                              : 'No diagnosis',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: record.tentativeDiagnosis.isNotEmpty
                                ? Colors.black87
                                : Colors.grey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (record.drugs.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(Icons.medication_outlined, size: 13, color: Colors.grey.shade500),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  _drugsSummary(record.drugs),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Expand arrow
                  Icon(
                    _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    size: 20,
                    color: Colors.grey.shade400,
                  ),
                  // 3-dot menu
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, size: 18, color: Colors.grey.shade500),
                    padding: EdgeInsets.zero,
                    color: Colors.white,
                    constraints: const BoxConstraints(),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    onSelected: (value) {
                      if (value == 'edit') widget.onEdit();
                      if (value == 'delete') widget.onDelete();
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18, color: Colors.black87),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Expanded details
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _buildExpandedContent(record),
            crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedContent(TreatmentRecord record) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          // Date + Doctor row
          Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 13, color: Colors.grey.shade500),
              const SizedBox(width: 5),
              Text(
                _formatDate(record.treatmentDate),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              if (record.doctorName.isNotEmpty) ...[
                const SizedBox(width: 16),
                Icon(Icons.person_outline, size: 13, color: Colors.grey.shade500),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    record.doctorName,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),

          // Diagnosis (full)
          if (record.tentativeDiagnosis.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Diagnosis',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 4),
            Text(
              record.tentativeDiagnosis,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ],

          // Drugs
          if (record.drugs.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Prescribed Drugs',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 6),
            ...record.drugs.map((drug) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      drug.drugName,
                      style: const TextStyle(fontSize: 13, color: Colors.black87),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${drug.quantity % 1 == 0 ? drug.quantity.toInt() : drug.quantity} ${drug.unit}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ],

          // Notes
          if (record.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Notes',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 4),
            Text(
              record.notes,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ],
        ],
      ),
    );
  }
}

// EMPTY STATE WIDGET

class _EmptyState extends StatelessWidget {
  final String svgPath;
  final String message;

  const _EmptyState({required this.svgPath, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              svgPath,
              width: 120,
              height: 120,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// NAVIGATION BAR ITEM WIDGET
// =============================================================================

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color? selectedColor;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? (selectedColor ?? AppColors.primary) : Colors.grey;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: isSelected
              ? BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                )
              : null,
          child: Icon(
            icon,
            color: isSelected ? Colors.white : color,
            size: 24,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isSelected ? AppColors.primary : color,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
