import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/farmer_service.dart';
import '../../models/farmer_models.dart';
import '../../widgets/app_form_widgets.dart';
import '../../core/utils/refresh_notifier.dart';
import '../farmer/farmer_details_screen.dart';
import '../farmer/farmer_list_screen.dart';
import '../../services/admin_service.dart';

class AnimalListPage extends StatefulWidget {
  const AnimalListPage({super.key});

  @override
  State<AnimalListPage> createState() => AnimalListPageState();
}

class AnimalListPageState extends State<AnimalListPage> {
  final TextEditingController _searchController = TextEditingController();
  final FarmerService _farmerService = FarmerService();

  List<Animal> _animals = [];
  bool _isLoading = true;
  String? _error;
  String _selectedFilter = 'All';
  String _sortBy = 'Latest';
  List<String> _speciesOptions = ['All'];

  Future<void> _loadSpecies() async {
    try {
      final speciesList = await AdminService().getSpecies();
      if (mounted) {
        setState(() {
          _speciesOptions = ['All', ...speciesList.map((e) => e['name'].toString()).toList()];
        });
      }
    } catch (e) {
      debugPrint('Error loading species: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSpecies();
    _loadAnimals();
    GlobalRefreshNotifier().addListener(_loadAnimals);
  }

  @override
  void dispose() {
    GlobalRefreshNotifier().removeListener(_loadAnimals);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAnimals() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Map sort value
      String apiSort = 'createdAt:desc';
      if (_sortBy == 'Oldest') {
        apiSort = 'createdAt:asc';
      }

      // Map filter
      String? apiSpecies;
      if (_selectedFilter != 'All') {
        apiSpecies = _selectedFilter;
      }

      final animals = await _farmerService.getAllAnimals(
        sort: apiSort,
        species: apiSpecies,
        search: _searchController.text.isNotEmpty ? _searchController.text : null,
      );

      if (mounted) {
        setState(() {
          _animals = animals;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void showAddForm() {
    _showAddAnimalForm();
  }

  void _showAddAnimalForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddFarmerBottomSheet(
        isGeneralAddAnimal: true,
        onSave: (success) {
          if (success) _loadAnimals();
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
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back, color: Colors.black),
        //   onPressed: () => Navigator.maybePop(context),
        // ),
        title: Text(
          'Animals',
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
          if (!(_searchController.text.isEmpty && _selectedFilter == 'All' && _animals.isEmpty && !_isLoading))
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  FilterDropdown<String>(
                    value: _selectedFilter,
                    items: _speciesOptions,
                    itemLabel: (item) => item,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedFilter = value);
                        _loadAnimals();
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  // Search Field
                  Expanded(
                    child: SearchField(
                      controller: _searchController,
                      hintText: 'Search animal, farmer name or phone...',
                      onChanged: (value) {
                        setState(() {});
                        _loadAnimals();
                      },
                    ),
                  ),
                ],
              ),
            ),
          // Count and Sort Row
          if (!(_searchController.text.isEmpty && _selectedFilter == 'All' && _animals.isEmpty && !_isLoading))
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_animals.length} Items',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2D3748),
                    ),
                  ),
                  FilterDropdown<String>(
                    value: _sortBy,
                    items: const ['Latest', 'Oldest'],
                    itemLabel: (item) => item,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _sortBy = value);
                        _loadAnimals();
                      }
                    },
                  ),
                ],
              ),
            ),
          
          // List Section
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'animal_list_fab',
        onPressed: _showAddAnimalForm,
        backgroundColor: const Color(0xFF00BCD4),
        // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF00BCD4)),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: $_error', style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadAnimals,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00BCD4)),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    final animals = _animals;
    if (animals.isEmpty) {
      return const EmptyStateImage(
        imagePath: 'lib/icons/animal-empty-state.svg',
        title: 'Animal list is empty',
        subtitle: 'Add animal information to maintain accurate records.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAnimals,
      color: const Color(0xFF00BCD4),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: animals.length,
        itemBuilder: (context, index) {
          final animal = animals[index];
          return _AnimalCard(
            animal: animal,
            onEdit: () => _showEditAnimalBottomSheet(animal),
            onDelete: () => _showDeleteAnimalConfirmation(animal),
          );
        },
      ),
    );
  }

  void _showEditAnimalBottomSheet(Animal animal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddFarmerBottomSheet(
        isGeneralAddAnimal: true,
        existingAnimal: animal,
        onSave: (success) {
          if (success) _loadAnimals();
        },
      ),
    );
  }

  void _showDeleteAnimalConfirmation(Animal animal) {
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
              const SizedBox(height: 16),
              Text(
                'Are you sure you want to permanently delete ${animal.name ?? 'this animal'}?',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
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
                        await _farmerService.deleteAnimal(animal.id!);
                        _loadAnimals();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Animal deleted successfully'),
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
}

class _AnimalCard extends StatelessWidget {
  final Animal animal;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AnimalCard({
    required this.animal,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          if (animal.farmerId != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FarmerDetailPage(
                  farmerData: {
                    'id': animal.farmerId,
                    'owner_name': animal.ownerName ?? 'Unknown Owner',
                    'name': animal.ownerName ?? 'Unknown Owner',
                    'animals': [],
                  },
                ),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey.shade100,
                  child: animal.animalPhoto != null
                      ? Image.network(
                          animal.animalPhoto!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => 
                            Center(
                              child: Text(
                                (animal.name ?? animal.species).substring(0, 1).toUpperCase(),
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFC5A358)),
                              ),
                            ),
                        )
                      : Center(
                          child: Text(
                            (animal.name ?? animal.species).substring(0, 1).toUpperCase(),
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFC5A358)),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              
              // Info Sections
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            animal.name ?? animal.breed ?? animal.species,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            animal.species,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (animal.petId.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        animal.petId,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.people, size: 16, color: Colors.grey.shade400),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            animal.ownerName ?? 'Unknown Owner',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                color: Colors.white,
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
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
        ),
      ),
    );
  }
}
