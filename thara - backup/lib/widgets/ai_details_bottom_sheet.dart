import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../models/farmer_models.dart';
import '../services/profile_service.dart';
import '../services/admin_service.dart';
import 'app_form_widgets.dart';

class AIDetailsBottomSheet extends StatefulWidget {
  final AIRecord? initialRecord;
  final String animalSpecies;
  final Function(AIRecord) onSave;

  const AIDetailsBottomSheet({
    super.key,
    this.initialRecord,
    required this.animalSpecies,
    required this.onSave,
  });

  @override
  State<AIDetailsBottomSheet> createState() => _AIDetailsBottomSheetState();
}

class _AIDetailsBottomSheetState extends State<AIDetailsBottomSheet> {
  DateTime _aiDate = DateTime.now();
  DateTime? _lastCalvingDate;
  String _isPreviouslyInseminated = 'No';
  Map<String, dynamic>? _speciesSettings;
  bool _isFetchingSettings = false;
  bool _isSaving = false;
  String? _fetchError;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _serviceFeeController = TextEditingController();
  String? _selectedStrawType;
  String? _selectedStrawUsed;
  String _dischargeNature = 'Good';
  String _aiExperience = 'Easy';
  int _selectedInterval = 0;
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _doctorNameController = TextEditingController();

  // Get dynamic labels based on species
  String get _birthEventName {
    final species = widget.animalSpecies.toLowerCase();
    if (species.contains('cow') || species.contains('cattle') || species.contains('bull')) {
      return 'Calving';
    } else if (species.contains('sheep')) {
      return 'Lambing';
    } else if (species.contains('goat')) {
      return 'Kidding';
    }
    return 'Birth';
  }

  String get _lastBirthDateLabel {
    return 'Last $_birthEventName Date';
  }

  String get _expectedBirthDateLabel {
    return 'Expected $_birthEventName Date';
  }

  String get _birthFromLabel {
    return '$_birthEventName From';
  }

  String get _birthToLabel {
    return '$_birthEventName To';
  }

  // Validation error messages
  String? _strawTypeError;
  String? _strawUsedError;

  // Master Data
  List<String> _strawTypes = []; // Dynamic list
  final List<String> _strawUsedItems = ['1', '2', '3'];
  bool _loadingStraws = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isFetchingSettings = true;
      _loadingStraws = true;
      _fetchError = null;
    });

    try {
      // 1. Fetch Master Data in parallel
      final results = await Future.wait([
        AdminService().getCalvingPeriods(),
        AdminService().getStrawTypes(),
      ]);

      final periods = results[0] as List<Map<String, dynamic>>;
      final allStraws = results[1] as List<Map<String, dynamic>>;

      // 2. Process Calving Periods (Existing Logic)
      String targetSpecies = widget.animalSpecies.trim().toLowerCase();
      if (targetSpecies.endsWith('s')) {
        targetSpecies = targetSpecies.substring(0, targetSpecies.length - 1);
      }

      _speciesSettings = periods.firstWhere(
        (p) {
          String pType = p['animal_type'].toString().toLowerCase().trim();
          if (pType.endsWith('s')) pType = pType.substring(0, pType.length - 1);
          return pType == targetSpecies;
        },
        orElse: () => {},
      );

      if (_speciesSettings == null || _speciesSettings!.isEmpty) {
         _fetchError = "No AI settings found for ${widget.animalSpecies}";
      }

      // 3. Process Straw Types
      // Filter straws by the current animal species (case-insensitive check)
      // The API returns 'animal_type' field in straw objects.
      final filteredStraws = allStraws.where((s) {
        String sType = s['animal_type'].toString().toLowerCase().trim();
        if (sType.endsWith('s')) sType = sType.substring(0, sType.length - 1);
        return sType == targetSpecies; // Match normalized species
      }).toList();

      // Extract straw names/codes for the dropdown. 
      // Assuming 'straw_code' or a specific name field is what we want to display.
      // Based on prompt: "straw_code": "code"
      // Let's use straw_code as the value.
      _strawTypes = filteredStraws
          .map((s) => s['straw_code']?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();

      // If no specific matches found, maybe fallback or show empty? 
      // For now, if empty, we might show all or keep it empty. 
      // Let's keep strict filtering for correctness.

      if (widget.initialRecord != null) {
        final r = widget.initialRecord!;
        setState(() {
          _isPreviouslyInseminated = (r.isPreviouslyInseminated ?? false) ? 'Yes' : 'No';
          _lastCalvingDate = r.lastCalvingDate;
          _aiDate = r.dateOfAI;
          _serviceFeeController.text = r.serviceFee?.toString() ?? '';
          
          // Ensure selected value is valid in the new list, else keep it (custom/legacy value)
          _selectedStrawType = r.strawType;
          if (_selectedStrawType != null && _selectedStrawType!.isNotEmpty && !_strawTypes.contains(_selectedStrawType)) {
             _strawTypes.add(_selectedStrawType!); // Add legacy value to list so it displays
          }

          _selectedStrawUsed = r.strawUsed;
          _dischargeNature = r.dischargeNature ?? 'Good';
          _aiExperience = r.aiExperience ?? 'Easy';
          _selectedInterval = r.diagnosisInterval ?? 0;
          _notesController.text = r.notes ?? '';
          _doctorNameController.text = r.doctorName ?? r.veterinarianName ?? '';
        });
      } else {
        final profile = await ProfileService().getProfile();
        setState(() {
          _doctorNameController.text = profile.displayName ?? '';
        });
      }
    } catch (e) {
      debugPrint('Error loading AI details master data: $e');
      setState(() => _fetchError = 'Failed to load settings: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingSettings = false;
          _loadingStraws = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _serviceFeeController.dispose();
    _notesController.dispose();
    _doctorNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.initialRecord != null ? 'Edit AI Details' : 'Add AI Details',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
              child: Form(
                key: _formKey,
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('Previously Inseminated', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildSegmentedControl(['Yes', 'No'], _isPreviouslyInseminated, (val) {
                    setState(() => _isPreviouslyInseminated = val);
                  }),
                  const SizedBox(height: 16),

                  Text(_lastBirthDateLabel, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  _buildDatePicker(context, _lastCalvingDate, (date) {
                    setState(() => _lastCalvingDate = date);
                  }, lastDate: DateTime.now()),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Text('AI Date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildDatePicker(context, _aiDate, (date) {
                    setState(() => _aiDate = date);
                  }),
                  const SizedBox(height: 24),

                  if (_isFetchingSettings)
                    const Center(child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ))
                  else if (_fetchError != null)
                    Center(child: Text(_fetchError!, style: const TextStyle(color: Colors.red, fontSize: 12)))
                  else if (_speciesSettings != null && _speciesSettings!.isNotEmpty) ...[
                    _buildCalculatedSection(),
                  ],

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  const Text('Service Fee', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _serviceFeeController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixText: '₹ ',
                      hintText: 'Enter Amount',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Text('Select Straw Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildLargeDropdown<String>(
                    value: _selectedStrawType,
                    items: _strawTypes,
                    hint: _loadingStraws ? 'Loading...' : 'Select Straw Type',
                    onChanged: _loadingStraws ? null : (val) => setState(() {
                      _selectedStrawType = val;
                      _strawTypeError = null;
                    }),
                  ),
                  if (_strawTypeError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 12),
                      child: Text(_strawTypeError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                    ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Text('Straw Used', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildLargeDropdown<String>(
                    value: _selectedStrawUsed,
                    items: _strawUsedItems,
                    hint: 'Select number of straws',
                    onChanged: (val) => setState(() {
                      _selectedStrawUsed = val;
                      _strawUsedError = null;
                    }),
                  ),
                  if (_strawUsedError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 12),
                      child: Text(_strawUsedError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                    ),
                  const SizedBox(height: 16),

                  const Text('Nature of Vaginal discharge', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  _buildSegmentedControl(['Scanty', 'Good', 'Excess'], _dischargeNature, (val) {
                    setState(() => _dischargeNature = val);
                  }),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Text('AI Experience', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildSegmentedControl(['Easy', 'Difficult'], _aiExperience, (val) {
                    setState(() => _aiExperience = val);
                  }),
                  const SizedBox(height: 24),

                  const Text('Notes', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _notesController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Write a message...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    'Doctor Details',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  const Text('Doctor Name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _doctorNameController,
                    decoration: const InputDecoration(
                      hintText: 'Enter Doctor Name',
                      border: UnderlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _onSavePressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.primary.withOpacity(0.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(_isSaving ? 'Saving...' : 'Save', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLargeDropdown<T>({T? value, required List<T> items, required String hint, required ValueChanged<T?>? onChanged}) {
    return AppDropdownField<T>(
      value: value,
      items: items,
      itemLabel: (i) => i.toString(),
      onChanged: onChanged,
      hint: hint,
    );
  }

  Widget _buildCalculatedSection() {
    final s = _speciesSettings!;
    final oestrusFrom = _aiDate.add(Duration(days: s['oestrus_from'] ?? 18));
    final oestrusTo = _aiDate.add(Duration(days: s['oestrus_to'] ?? 24));
    final diagDate = _aiDate.add(Duration(days: s['first_diagnosis_days'] ?? 60));
    final calvingFrom = _aiDate.add(Duration(days: s['duration_from'] ?? 280));
    final calvingTo = _aiDate.add(Duration(days: s['duration_to'] ?? 290));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Expected Oestrus Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        _buildReadonlyDate('Oestrus Cycle From', oestrusFrom),
        const SizedBox(height: 12),
        _buildReadonlyDate('Oestrus Cycle To', oestrusTo),
        const SizedBox(height: 20),
        
        Text('Pregnancy Diagnosis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        _buildReadonlyDate('Pregnancy Diagnosis Date', diagDate),
        const SizedBox(height: 20),
        
        Text(_expectedBirthDateLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        _buildReadonlyDate(_birthFromLabel, calvingFrom),
        const SizedBox(height: 12),
        _buildReadonlyDate(_birthToLabel, calvingTo),
      ],
    );
  }

  Widget _buildReadonlyDate(String label, DateTime date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 18, color: Colors.grey),
              const SizedBox(width: 12),
              Text(
                DateFormat('dd-MMM-yyyy').format(date),
                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToggleRow(String label, bool value, Function(bool) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        Row(
          children: [
            _buildToggleButton('No', !value, () => onChanged(false)),
            _buildToggleButton('Yes', value, () => onChanged(true)),
          ],
        ),
      ],
    );
  }

  Widget _buildToggleButton(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey.shade200 : Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: label == 'No' 
              ? const BorderRadius.horizontal(left: Radius.circular(4))
              : const BorderRadius.horizontal(right: Radius.circular(4)),
        ),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.black : Colors.grey)),
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context, DateTime? date, Function(DateTime) onSelected, {DateTime? lastDate}) {
    return InkWell(
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: lastDate ?? DateTime(2100),
        );
        if (d != null) onSelected(d);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              date != null ? DateFormat('dd-MM-yyyy').format(date) : 'Choose date',
              style: TextStyle(color: date != null ? Colors.black : Colors.grey),
            ),
            const Icon(Icons.calendar_today_outlined, size: 20, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedControl(List<String> items, String current, Function(String) onChanged) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = item == current;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(item),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.grey.shade200 : Colors.white,
                  borderRadius: BorderRadius.circular(7),
                ),
                alignment: Alignment.center,
                child: Text(
                  item,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.black : Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _onSavePressed() {
<<<<<<< HEAD
    if (_isSaving) return; // Prevent double-tap

=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
    bool hasError = false;

    if (_selectedStrawType == null || _selectedStrawType!.isEmpty) {
      setState(() => _strawTypeError = 'Please select a straw type');
      hasError = true;
    }
    if (_selectedStrawUsed == null || _selectedStrawUsed!.isEmpty) {
      setState(() => _strawUsedError = 'Please select straw used');
      hasError = true;
    }

    if (hasError) return;

<<<<<<< HEAD
    setState(() => _isSaving = true);

=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
    final s = _speciesSettings ?? {};
    final oestrusFrom = _aiDate.add(Duration(days: s['oestrus_from'] ?? 18));
    final oestrusTo = _aiDate.add(Duration(days: s['oestrus_to'] ?? 24));
    final diagDate = _aiDate.add(Duration(days: s['first_diagnosis_days'] ?? 60));
    final calvingFrom = _aiDate.add(Duration(days: s['duration_from'] ?? 280));
    final calvingTo = _aiDate.add(Duration(days: s['duration_to'] ?? 290));

    final newRecord = AIRecord(
      aiId: widget.initialRecord?.aiId ?? 'AI-${DateTime.now().millisecondsSinceEpoch}',
      veterinarianName: _doctorNameController.text.isNotEmpty ? _doctorNameController.text : 'Unknown',
      veterinarianImage: widget.initialRecord?.veterinarianImage ?? '',
      dateOfAI: _aiDate,
      oestrusEndDate: oestrusFrom, // Keep existing field for compatibility
      calvingStartDate: calvingFrom, // Keep existing field for compatibility
      endDate: calvingTo, // Keep existing field for compatibility
      status: widget.initialRecord?.status ?? 'Inseminated',
      isPreviouslyInseminated: _isPreviouslyInseminated == 'Yes',
      lastCalvingDate: _lastCalvingDate,
      serviceFee: double.tryParse(_serviceFeeController.text),
      strawType: _selectedStrawType,
      strawUsed: _selectedStrawUsed,
      dischargeNature: _dischargeNature,
      aiExperience: _aiExperience,
      diagnosisInterval: _selectedInterval,
      notes: _notesController.text,
      doctorName: _doctorNameController.text,
      oestrusFromDate: oestrusFrom,
      oestrusToDate: oestrusTo,
      calvingFromDate: calvingFrom,
      calvingToDate: calvingTo,
      diagnosisDate: diagDate,
    );
    widget.onSave(newRecord);
    Navigator.pop(context);
  }
}
