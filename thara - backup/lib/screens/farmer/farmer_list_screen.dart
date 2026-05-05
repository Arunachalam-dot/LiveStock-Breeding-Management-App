import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../../core/constants/app_colors.dart';
import '../../services/admin_service.dart';
import '../../services/farmer_service.dart';
import '../../models/farmer_models.dart';
import '../../widgets/app_form_widgets.dart';
import '../../core/utils/refresh_notifier.dart';
import 'package:google_fonts/google_fonts.dart';
import 'farmer_details_screen.dart';

class FarmerListPage extends StatefulWidget {
  const FarmerListPage({super.key});

  @override
  State<FarmerListPage> createState() => FarmerListPageState();
}
class FarmerListPageState extends State<FarmerListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  String _sortBy = 'Latest';

  List<Map<String, dynamic>> _farmers = [];
  bool _isLoading = true;
  String? _error;
  List<String> _speciesOptions = ['All'];

  Future<void> _loadSpecies() async {
    try {
      final speciesList = await AdminService().getSpecies();
      setState(() {
        _speciesOptions = ['All', ...speciesList.map((e) => e['name'].toString()).toList()];
      });
    } catch (e) {
      debugPrint('Error loading species: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSpecies();
    _loadFarmers();
    GlobalRefreshNotifier().addListener(_loadFarmers);
  }

  @override
  void dispose() {
    GlobalRefreshNotifier().removeListener(_loadFarmers);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFarmers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Map sort value to API format
      String apiSort = 'createdAt:desc';
      if (_sortBy == 'Oldest') {
        apiSort = 'createdAt:asc';
      }

      // Map filter
      String? apiSpecies;
      if (_selectedFilter != 'All') {
        apiSpecies = _selectedFilter;
      }

      final farmers = await FarmerService().getAllFarmers(
        sort: apiSort,
        species: apiSpecies,
        search: _searchController.text.isNotEmpty ? _searchController.text : null,
      );

      setState(() {
        // Convert to display maps for backward compatibility
        _farmers = farmers.map((f) => f.toDisplayMap()).toList();
        _isLoading = false;
      });
      debugPrint('Loaded ${_farmers.length} farmers from API');
    } catch (e) {
      debugPrint('Error loading farmers: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }


  void showAddForm() {
    _showAddFarmerBottomSheet();
  }

  void _showAddFarmerBottomSheet({Map<String, dynamic>? existingFarmer, bool isEditing = false}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => AddFarmerBottomSheet(
            existingFarmer: existingFarmer,
            isEditing: isEditing,
            onSave: (success) {
              if (success) {
                _loadFarmers();
              }
            },
          ),
    );
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFE0F7FA),
                Colors.white,
              ],
            ),
          ),
        ),
        automaticallyImplyLeading: false,
        title: Text(
          'Farmer List',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search and Filter Section
          if (!(_searchController.text.isEmpty && _selectedFilter == 'All' && _farmers.isEmpty && !_isLoading))
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  // Filter Dropdown
                  FilterDropdown<String>(
                    width: 100,
                    value: _selectedFilter,
                    items: _speciesOptions,
                    itemLabel: (item) => item,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedFilter = value);
                        _loadFarmers();
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  // Search Field
                  Expanded(
                    child: SearchField(
                      controller: _searchController,
                      hintText: 'Search...',
                      onChanged: (value) {
                        setState(() {});
                        // Debounce could be added here, for now direct reload
                        _loadFarmers();
                      },
                    ),
                  ),
                ],
              ),
            ),
          // Count and Sort Row
          if (!(_searchController.text.isEmpty && _selectedFilter == 'All' && _farmers.isEmpty && !_isLoading))
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_farmers.length} Items',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2D3748),
                    ),
                  ),
                  FilterDropdown<String>(
                    width: 100,
                    value: _sortBy,
                    items: const ['Latest', 'Oldest'],
                    itemLabel: (item) => item,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _sortBy = value);
                        _loadFarmers();
                      }
                    },
                  ),
                ],
              ),
            ),
          // Content
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'farmer_list_fab',
        onPressed: () => _showAddFarmerBottomSheet(),
        backgroundColor: const Color(0xFF00BCD4),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF00BCD4),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Failed to load farmers',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadFarmers,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BCD4),
              ),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    final farmers = _farmers;
    
    if (farmers.isEmpty) {
      return const EmptyStateImage(
        imagePath: 'lib/icons/farmer-empty-state.svg',
        title: 'Let’s add your Farmer Details',
        subtitle: 'Enter farmer details to get started.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFarmers,
      color: const Color(0xFF00BCD4),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: farmers.length,
        itemBuilder: (context, index) {
          final farmer = farmers[index];
          return _buildFarmerCard(farmer);
        },
      ),
    );
  }

  Widget _buildFarmerCard(Map<String, dynamic> farmer) {
    final name = farmer['name'] ?? farmer['owner_name'] ?? 'Unknown';
    final id = farmer['id'] ?? '';
    final image = farmer['image'];
    final initials = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '';

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FarmerDetailPage(farmerData: farmer),
          ),
        ).then((_) => _loadFarmers()); // Refresh when returning
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                  ),
                  child: image != null && image.toString().isNotEmpty
                      ? Image.network(
                          image.toString(),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => 
                              Center(child: Text(initials, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFC5A358)))),
                        )
                      : Center(child: Text(initials, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFC5A358)))),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      farmer['mobile'] ?? '',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                color: Colors.white,
                onSelected: (value) {
                  if (value == 'edit') {
                    _showAddFarmerBottomSheet(existingFarmer: farmer, isEditing: true);
                  } else if (value == 'delete') {
                    _showDeleteConfirmation(farmer);
                  }
                },
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                offset: const Offset(0, 40),
                icon: const Icon(Icons.more_vert, color: Colors.black54),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18, color: Colors.grey.shade700),
                        const SizedBox(width: 12),
                        const Text('Edit', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18, color: Colors.red),
                        const SizedBox(width: 12),
                        const Text('Delete', style: TextStyle(color: Colors.red, fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildAnimalCards(farmer['animals'] ?? [], farmer),
        ],
      ),
      ),
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> farmer) {
    final name = farmer['name'] ?? farmer['owner_name'] ?? 'this farmer';
    final id = farmer['id'];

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
                  const Icon(Icons.delete_outline, color: Colors.red, size: 24),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      'Delete Confirmation',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                  ),
                ],
              ),
              // const SizedBox(height: 20),
              Text(
                'Are you sure you want to permanently delete $name?',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Color(0xFF455A64), fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      try {
                        await FarmerService().deleteFarmer(id);
                        _loadFarmers();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Farmer deleted successfully'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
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
    );
  }

  Widget _buildAnimalCards(List<dynamic> animals, Map<String, dynamic> farmer) {
    if (animals.isEmpty) {
      // Show "Add Animal" button for farmers with no animals
      return _buildAddAnimalButton(farmer);
    }

    // Show up to 2 animals, and a "+N more" card if there are more
    final int displayCount = animals.length > 2 ? 2 : animals.length;
    final int remainingCount = animals.length > 2 ? animals.length - 2 : 0;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Display first 2 animals
        for (int i = 0; i < displayCount; i++) _buildAnimalCard(animals[i]),
        // Display "+N more" card if there are more than 2 animals
        if (remainingCount > 0) _buildMoreAnimalsCard(remainingCount),
        // Always show Add Animal button
        _buildAddAnimalButton(farmer),
      ],
    );
  }

  Widget _buildAddAnimalButton(Map<String, dynamic> farmer) {
    return InkWell(
      onTap: () => _showAddFarmerBottomSheet(existingFarmer: farmer),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300, width: 1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, size: 16, color: Colors.grey.shade600),
            const SizedBox(width: 4),
            Text(
              'Add Animal',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildAnimalCard(dynamic animal) {
    final name = (animal is Animal
        ? (animal.name?.isNotEmpty == true ? animal.name : 'Animal') 
        : (animal['name']?.toString().isNotEmpty == true ? animal['name'] : 'Animal')) ?? 'Animal';
    
    final petId = (animal is Animal ? animal.petId : (animal['pet_id'] ?? animal['petId'])) ?? '';
    final species = (animal is Animal ? animal.species : animal['species']) ?? '';
    
    return Container(
      constraints: const BoxConstraints(maxWidth: 120),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFF00BCD4), width: 1.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  name.toString(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (species.isNotEmpty) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    species,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (petId.toString().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              petId.toString(),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMoreAnimalsCard(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '+$count more',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }
}



// Bottom Sheet for Add Farmer Form
class AddFarmerBottomSheet extends StatefulWidget {
  final Function(bool success) onSave;
  final Map<String, dynamic>? existingFarmer;
  final bool isEditing;

  const AddFarmerBottomSheet({
    super.key,
    required this.onSave,
    this.existingFarmer,
    this.isEditing = false,
    this.isGeneralAddAnimal = false,
    this.existingAnimal,
  });

  final bool isGeneralAddAnimal;
  final Animal? existingAnimal;

  @override
  State<AddFarmerBottomSheet> createState() => _AddFarmerBottomSheetState();
}


class _AddFarmerBottomSheetState extends State<AddFarmerBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _ownerNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _animalNameController = TextEditingController();
  final _petIdController = TextEditingController();
  final _animalIdController = TextEditingController();
  final _notesController = TextEditingController();
  final _customBreedController = TextEditingController(); // For "Other" breed option
<<<<<<< HEAD

  bool _sameWhatsAppNumber = true;
  final _whatsappController = TextEditingController();
=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d

  String? _selectedSpecies;
  String? _selectedMilkYield;
  String? _selectedBreed;
  XFile? _animalPhoto;
  XFile? _farmerPhoto;
  final ImagePicker _picker = ImagePicker();
  bool _isAddingToExisting = false;
  bool _isSaving = false;
  bool _isPhotoDeleted = false;
  List<Farmer> _allFarmers = [];
  String? _selectedFarmerId;
  bool _isLoadingFarmers = false;
  bool _loadingMasterData = false;
  Uint8List? _farmerPhotoBytes;
  Uint8List? _animalPhotoBytes;

  List<String> _speciesList = [];
  Map<String, List<String>> _breedsMap = {};

  final List<String> _milkYieldList = ['Low', 'Medium', 'High'];
  static const Map<String, String> _milkYieldLabels = {
    'Low': 'Low - upto 6 l/day',
    'Medium': 'Medium - 7 to 26 l/day',
    'High': 'High - Above 26 l/day',
  };

  @override
  void initState() {
    super.initState();
    _loadMasterData();
    
    if (widget.existingFarmer != null) {
      if (widget.isEditing) {
        _isAddingToExisting = false;
      } else {
        _isAddingToExisting = true;
      }
      _ownerNameController.text = widget.existingFarmer!['name'] ?? widget.existingFarmer!['owner_name'] ?? '';
      _mobileController.text = widget.existingFarmer!['phone'] ?? widget.existingFarmer!['mobile'] ?? '';
      _emailController.text = widget.existingFarmer!['email'] ?? '';
      _addressController.text = widget.existingFarmer!['address'] ?? '';
      // WhatsApp number
      final existingWhatsapp = widget.existingFarmer!['whatsapp_mobile'];
      if (existingWhatsapp != null && existingWhatsapp.toString().isNotEmpty) {
        _sameWhatsAppNumber = false;
        _whatsappController.text = existingWhatsapp.toString();
      }
    }

    if (widget.existingAnimal != null) {
      _isAddingToExisting = true;
      _animalNameController.text = widget.existingAnimal!.name ?? '';
      _selectedSpecies = widget.existingAnimal!.species;
      _selectedBreed = widget.existingAnimal!.breed;
      _selectedMilkYield = widget.existingAnimal!.milkYield;
      _animalIdController.text = widget.existingAnimal!.animalId ?? '';
      _notesController.text = widget.existingAnimal!.notes ?? '';
      _selectedFarmerId = widget.existingAnimal!.farmerId;
    }

    if (widget.isGeneralAddAnimal) {
      if (widget.existingAnimal == null) {
        _isAddingToExisting = true;
      }
      _loadAllFarmers();
    }
  }

  Future<void> _loadMasterData() async {
    setState(() => _loadingMasterData = true);
    try {
      final speciesData = await AdminService().getSpecies();
      
      final speciesList = <String>[];
      final breedsMap = <String, List<String>>{};

      for (var s in speciesData) {
        final name = s['name'] as String;
        speciesList.add(name);
        
        final breeds = (s['breeds'] as List<dynamic>?)
            ?.map((b) => b['name'].toString())
            .toList() ?? [];
        
        // Ensure 'Other' is always available if needed, or stick to API data
        if (breeds.isEmpty) {
             breeds.add('Other');
        } else if (!breeds.contains('Other')) {
             breeds.add('Other');
        }
        
        breedsMap[name] = breeds;
      }

      if (mounted) {
        setState(() {
          _speciesList = speciesList;
          _breedsMap = breedsMap;
          
          // Validate/Reset selections if they don't exist in new data
          if (_selectedSpecies != null && !_speciesList.contains(_selectedSpecies)) {
             // Keep it if it was loaded from existing record, add to list temporarily?
             // Or let it be. For now, valid. 
             if (!_speciesList.contains(_selectedSpecies)) {
               _speciesList.add(_selectedSpecies!);
             }
          }
          
           if (_selectedSpecies != null && _selectedBreed != null) {
             final allowedBreeds = _breedsMap[_selectedSpecies] ?? [];
             if (!allowedBreeds.contains(_selectedBreed)) {
               // If existing breed not in new list, add it
                if (_breedsMap.containsKey(_selectedSpecies)) {
                  _breedsMap[_selectedSpecies]!.add(_selectedBreed!);
                } else {
                  _breedsMap[_selectedSpecies!] = [_selectedBreed!];
                }
             }
           }
          
          _loadingMasterData = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading master data: $e');
      if (mounted) setState(() => _loadingMasterData = false);
    }
  }

  @override
  void dispose() {
    _ownerNameController.dispose();
    _mobileController.dispose();
<<<<<<< HEAD
    _whatsappController.dispose();
=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
    _emailController.dispose();
    _addressController.dispose();
    _animalNameController.dispose();
    _petIdController.dispose();
    _animalIdController.dispose();
    _notesController.dispose();
    _customBreedController.dispose();
    super.dispose();
  }

  Future<void> _loadAllFarmers() async {
    setState(() => _isLoadingFarmers = true);
    try {
      final farmers = await FarmerService().getAllFarmers();
      setState(() {
        _allFarmers = farmers;
        _isLoadingFarmers = false;
      });
    } catch (e) {
      debugPrint('Error loading farmers: $e');
      setState(() => _isLoadingFarmers = false);
    }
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
        controller.text = phone;
        setState(() {});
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

  Future<void> _pickImage(ImageSource source, {bool isFarmer = false}) async {
    try {
      PermissionStatus status;
      if (source == ImageSource.gallery) {
        if (Platform.isAndroid) {
          status = await Permission.photos.request();
          if (!status.isGranted) status = await Permission.storage.request();
        } else {
          status = await Permission.photos.request();
        }
      } else {
        status = await Permission.camera.request();
      }

      if (!status.isGranted) return;

      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          if (isFarmer) {
            _farmerPhoto = pickedFile;
            _farmerPhotoBytes = bytes;
            _isPhotoDeleted = false;
          } else {
            _animalPhoto = pickedFile;
            _animalPhotoBytes = bytes;
            _isPhotoDeleted = false;
          }
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _showImagePickerDialog({bool isFarmer = false}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(isFarmer ? 'Farmer Photo' : 'Animal Photo',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildImageSourceOption(
                      icon: Icons.photo_library,
                      label: 'Gallery',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.gallery, isFarmer: isFarmer);
                      },
                    ),
                    _buildImageSourceOption(
                      icon: Icons.camera_alt,
                      label: 'Camera',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.camera, isFarmer: isFarmer);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageSourceOption({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: const Color(0xFF00BCD4)),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Future<void> _saveFarmer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      String? farmerImageUrl;
      String? animalImageUrl;
      final service = FarmerService();

      if (_farmerPhoto != null) {
        try {
          farmerImageUrl = await service.uploadImage(_farmerPhoto!);
        } catch (e) {
          debugPrint('Failed to upload farmer photo: $e');
        }
      }

      if (_animalPhoto != null) {
        try {
          animalImageUrl = await service.uploadImage(_animalPhoto!);
        } catch (e) {
          debugPrint('Failed to upload animal photo: $e');
        }
      }

      final ownerName = _ownerNameController.text.trim();
      final mobile = _mobileController.text.trim();
      final email = _emailController.text.trim();
      final address = _addressController.text.trim();
      final animalName = _animalNameController.text.trim(); // Added
      final petId = _petIdController.text.trim(); // Re-added
      final animalId = _animalIdController.text.trim();
      final notes = _notesController.text.trim();

      // Get final breed value - use custom breed if "Other" is selected
      final finalBreed = _selectedBreed == 'Other'
          ? _customBreedController.text.trim()
          : _selectedBreed;

        if (widget.isEditing) {
          final farmerId = widget.existingFarmer!['id'];
          await service.updateFarmer(
            id: farmerId,
            ownerName: ownerName,
            mobile: mobile,
            email: email.isNotEmpty ? email : null,
            address: address.isNotEmpty ? address : null,
            whatsappMobile: !_sameWhatsAppNumber && _whatsappController.text.trim().isNotEmpty
                ? _whatsappController.text.trim()
                : null,
            clearWhatsapp: _sameWhatsAppNumber,
            image: farmerImageUrl,
            clearImage: _isPhotoDeleted,
          );
        } else if (_isAddingToExisting) {
          if (widget.existingAnimal != null) {
            // Updating an existing animal
            await service.updateAnimal(
              id: widget.existingAnimal!.id!,
              farmerId: _selectedFarmerId,
              species: _selectedSpecies,
              name: animalName.isNotEmpty ? animalName : null,
              petId: petId.isNotEmpty ? petId : null,
              animalId: animalId.isNotEmpty ? animalId : null,
              milkYield: _selectedMilkYield,
              breed: finalBreed,
              notes: notes.isNotEmpty ? notes : null,
              animalPhoto: animalImageUrl,
              clearImage: _isPhotoDeleted && _animalPhoto == null,
            );
          } else {
            // Adding a new animal
            final farmerId = widget.isGeneralAddAnimal ? _selectedFarmerId : widget.existingFarmer!['id'];
            
            if (widget.isGeneralAddAnimal && farmerId == null) {
              throw 'Please select a farmer';
            }

            await service.addAnimal(
              farmerId: farmerId!,
              species: _selectedSpecies,
              name: animalName.isNotEmpty ? animalName : null,
              petId: petId.isNotEmpty ? petId : null,
              animalId: animalId.isNotEmpty ? animalId : null,
              milkYield: _selectedMilkYield,
              breed: finalBreed,
              notes: notes.isNotEmpty ? notes : null,
              animalPhoto: animalImageUrl,
            );
          }
        } else {
        final animals = <Map<String, dynamic>>[];
        if (_selectedSpecies != null) {
          animals.add({
            'species': _selectedSpecies,
            if (animalName.isNotEmpty) 'name': animalName,
            if (petId.isNotEmpty) 'petId': petId,
            if (_selectedMilkYield != null) 'milk_yield': _selectedMilkYield,
            if (finalBreed != null && finalBreed.isNotEmpty) 'breed': finalBreed,
            if (notes.isNotEmpty) 'notes': notes,
            if (animalId.isNotEmpty) 'animalId': animalId,
            if (animalImageUrl != null) 'animal_photo': animalImageUrl,
          });
        }
        await service.createFarmer(
          ownerName: ownerName,
          mobile: mobile,
          email: email.isNotEmpty ? email : null,
          address: address.isNotEmpty ? address : null,
          whatsappMobile: !_sameWhatsAppNumber && _whatsappController.text.trim().isNotEmpty
              ? _whatsappController.text.trim()
              : null,
          animals: animals.isNotEmpty ? animals : null,
          image: farmerImageUrl,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isEditing 
              ? 'Farmer updated successfully' 
              : (widget.existingAnimal != null 
                  ? 'Animal updated successfully' 
                  : (_isAddingToExisting ? 'Animal added successfully' : 'Farmer created successfully'))),
            backgroundColor: Colors.green,
          ),
        );
        GlobalRefreshNotifier().notifyFarmerUpdate();
        GlobalRefreshNotifier().notifyAnimalUpdate();
        widget.onSave(true);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        
        // Extract clean error message
        String errorMessage = e.toString();
        if (errorMessage.startsWith('Exception: ')) {
          errorMessage = errorMessage.replaceFirst('Exception: ', '');
        }

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red),
                SizedBox(width: 8),
                Text('Error'),
              ],
            ),
            content: Text(errorMessage),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            width: 80,
            height: 6,
            decoration: BoxDecoration(
              color: const Color(0xFF2D3748),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Flexible(
            fit: FlexFit.loose,
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Text(widget.isEditing ? 'Farmer Details' : (_isAddingToExisting ? 'Add Animal' : 'Farmer Details'),
                    //     style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
                    if (!widget.isEditing && _isAddingToExisting && !widget.isGeneralAddAnimal) ...[
                      const SizedBox(height: 8),
                      Text('Adding animal for ${_ownerNameController.text}',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
                    ],
                    if (widget.isGeneralAddAnimal) ...[
                      const Text('Select Farmer',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                      const SizedBox(height: 12),
                      _isLoadingFarmers
                          ? const Center(child: CircularProgressIndicator())
                          : AppDropdownField<String>(
                              label: 'Farmer',
                              hint: 'Select Farmer',
                              isRequired: true,
                              validator: (value) => value == null ? 'Please select any one farmer' : null,
                              value: _allFarmers.any((f) => f.id == _selectedFarmerId) ? _selectedFarmerId : null,
                              items: _allFarmers.map((f) => f.id).toList(),
                      
                              itemLabel: (id) {
                                final farmer = _allFarmers.firstWhere((f) => f.id == id);
                                return '${farmer.ownerName} (${farmer.mobile})';
                              },
                              onChanged: (val) => setState(() => _selectedFarmerId = val),
                            ),
                      const SizedBox(height: 20),
                    ],
                    const SizedBox(height: 20),
                    if (widget.isEditing || (!_isAddingToExisting && !widget.isGeneralAddAnimal && widget.existingAnimal == null)) ...[
                      _buildPhotoUpload(isFarmer: true, initialImageUrl: widget.existingFarmer?['image']),
                      const SizedBox(height: 20),
                      AppTextField(
                        label: 'Owner Name',
                        validator: (val) => (val == null || val.trim().isEmpty) ? 'Farmer Name is Required' : null,
                        controller: _ownerNameController,
                        hintText: 'Enter Owner Name',
                        enabled: true,
                        isRequired: true,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
                      ),
                      const SizedBox(height: 16),
                      AppPhoneField(
                        controller: _mobileController,
                        label: 'Mobile Number',
                        validator: (val) => (val == null || val.trim().isEmpty) ? 'Mobile Number is Required' : null,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        isRequired: true,
                        onTapSuffix: () => _pickContact(_mobileController),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: _sameWhatsAppNumber,
                              activeColor: const Color(0xFF00BCD4),
                              onChanged: (val) => setState(() => _sameWhatsAppNumber = val ?? true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _sameWhatsAppNumber = !_sameWhatsAppNumber),
                              child: const Text(
                                'Same number will be used as WhatsApp number',
                                style: TextStyle(fontSize: 13, color: Colors.black87),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (!_sameWhatsAppNumber) ...[
                        const SizedBox(height: 12),
                        AppPhoneField(
                          controller: _whatsappController,
                          label: 'WhatsApp Number',
                          validator: (val) => (val == null || val.trim().isEmpty) ? 'WhatsApp Number is Required' : null,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          isRequired: true,
                          onTapSuffix: () => _pickContact(_whatsappController),
                        ),
                      ],
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Email',
                        controller: _emailController,
                        hintText: 'Enter an Email',
                        enabled: true,
                        keyboardType: TextInputType.emailAddress,
                        isRequired: false,
                        validator: (val) {
                          if (val != null && val.isNotEmpty) {
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val)) return 'Please Enter a valid Email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Address',
                        controller: _addressController,
                        hintText: 'Address',
                        enabled: true,
                        isRequired: false,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 24),
                    ],
                    if (_isAddingToExisting) ...[
                      const Text('Animal Details',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                      const SizedBox(height: 20),
                      _buildPhotoUpload(isFarmer: false),
                      const SizedBox(height: 20),
                      AppTextField(
                        label: 'Animal Name',
                        validator: (val) => (val == null || val.trim().isEmpty) ? 'Animal Name is Required' : null,
                        controller: _animalNameController,
                        hintText: 'Animal Name',
                        isRequired: true,
                      ),
                      const SizedBox(height: 16),
                      // Species Dropdown
                      AppDropdownField<String>(
                        label: 'Species',
                        hint: _loadingMasterData ? 'Loading...' : 'Select Species',
                        value: _selectedSpecies,
                        items: _speciesList,
                        isRequired: true,
                        validator: (value) => value == null ? 'Species is required' : null,
                        itemLabel: (s) => s,
                        onChanged: _loadingMasterData ? null : (val) {
                          setState(() {
                            _selectedSpecies = val;
                            _selectedBreed = null;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      /* Breed Dropdown (Dynamic)*/
                      if (_selectedSpecies != null) ...[
                        AppDropdownField<String>(
                          label: 'Breed',
                          hint: 'Select Breed',
                          isRequired: true,
                          validator: (value) => value == null ? 'Breed is required' : null,
                          value: _selectedBreed,
                          items: _breedsMap[_selectedSpecies] ?? ['Other'],
                          itemLabel: (s) => s,
                          onChanged: (val) => setState(() {
                            _selectedBreed = val;
                            // Clear custom breed when switching away from "Other"
                            if (val != 'Other') {
                              _customBreedController.clear();
                            }
                          }),
                        ),
                        const SizedBox(height: 16),
                        // Show text field when "Other" is selected
                        if (_selectedBreed == 'Other') ...[
                          AppTextField(
                            label: 'Specify Breed',
                            controller: _customBreedController,
                            hintText: 'Enter breed name',
                            isRequired: true,
                            validator: (val) => val == null || val.isEmpty ? 'Please specify the breed' : null,
                          ),
                          const SizedBox(height: 16),
                        ],
                      ],
                      AppDropdownField<String>(
                        label: 'Milk Yield',
                        hint: 'Select Yield',
                        value: _selectedMilkYield,
                        items: _milkYieldList,
                        itemLabel: (s) => _milkYieldLabels[s] ?? s,
                        onChanged: (val) => setState(() => _selectedMilkYield = val),
                      ),
                      const SizedBox(height: 16),
                      // _buildTextField(
                      //   label: 'Pet ID (Optional)',
                      //   controller: _petIdController,
                      //   hint: 'e.g. P-000112',
                      //   isRequired: false,
                      // ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Animal Tag ID',
                        controller: _animalIdController,
                        hintText: 'Tag Id',
                        isRequired: false,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\-\/]'))],
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Notes',
                        controller: _notesController,
                        hintText: 'Any specific notes...',
                        maxLines: 3,
                        isRequired: false,
                      ),
                      const SizedBox(height: 24),
                    ],
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveFarmer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00BCD4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          disabledBackgroundColor: Colors.grey.shade300,
                        ),
                        child: _isSaving
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(
                                widget.isEditing 
                                  ? 'Update Farmer' 
                                  : (widget.existingAnimal != null 
                                      ? 'Update Animal'
                                      : (_isAddingToExisting ? 'Add Animal' : 'Create Farmer')),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoUpload({required bool isFarmer, String? initialImageUrl}) {
    final photo = isFarmer ? _farmerPhoto : _animalPhoto;
    final String? effectiveInitialImageUrl = isFarmer 
        ? initialImageUrl 
        : (widget.existingAnimal?.animalPhoto ?? initialImageUrl);
    final bool isActuallyDeleted = _isPhotoDeleted && photo == null;
    final hasInitialImage = !isActuallyDeleted && effectiveInitialImageUrl != null && effectiveInitialImageUrl.isNotEmpty;
    final String initials = isFarmer 
        ? (_ownerNameController.text.isNotEmpty ? _ownerNameController.text.substring(0, 1).toUpperCase() : '')
        : ((_animalNameController.text.isNotEmpty 
            ? _animalNameController.text 
            : (_selectedSpecies ?? 'A')).substring(0, 1).toUpperCase());

    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: () => _showPhotoOptionsBottomSheet(isFarmer: isFarmer),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFC5A358), width: 3),
                    color: const Color(0xFFF5E6CA), // Light gold/cream background
                  ),
                  child: photo != null && (isFarmer ? _farmerPhotoBytes : _animalPhotoBytes) != null
                      ? ClipOval(
                          child: Image.memory(
                            isFarmer ? _farmerPhotoBytes! : _animalPhotoBytes!,
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                          ),
                        )
                      : (hasInitialImage 
                         ? ClipOval( 
                              child: Image.network(
                                effectiveInitialImageUrl!,
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => 
                                    Center(child: Text(initials, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFFC5A358)))),
                              ),
                            )
                         : Center(child: Text(initials, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFFC5A358))))),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => _showPhotoOptionsBottomSheet(isFarmer: isFarmer),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(Icons.edit_outlined, size: 18, color: Colors.grey.shade700),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showPhotoOptionsBottomSheet({required bool isFarmer}) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 12),
            _buildOptionTile(
              label: 'Delete Photo',
              textColor: Colors.red,
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  if (isFarmer) {
                    _farmerPhoto = null;
                    _farmerPhotoBytes = null;
                    _isPhotoDeleted = true;
                    if (widget.existingFarmer != null) widget.existingFarmer!['image'] = null;
                  } else {
                    _animalPhoto = null;
                    _animalPhotoBytes = null;
                    _isPhotoDeleted = true;
                  }
                });
              },
            ),
            const Divider(height: 1),
            _buildOptionTile(
              label: 'Choose from gallery',
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery, isFarmer: isFarmer);
              },
            ),
            const Divider(height: 1),
            _buildOptionTile(
              label: 'Take photo',
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera, isFarmer: isFarmer);
              },
            ),
            const Divider(height: 1),
            _buildOptionTile(
              label: 'Cancel',
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({required String label, Color? textColor, required VoidCallback onTap}) {
    return ListTile(
      title: Text(label, style: TextStyle(color: textColor ?? Colors.black87, fontSize: 16, fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }
}
