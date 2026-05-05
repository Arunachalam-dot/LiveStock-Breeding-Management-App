import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/admin_service.dart';
import '../../widgets/app_form_widgets.dart';

class MasterDataScreen extends StatefulWidget {
  const MasterDataScreen({super.key});

  @override
  State<MasterDataScreen> createState() => _MasterDataScreenState();
}

class _MasterDataScreenState extends State<MasterDataScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Master Data', style: GoogleFonts.inter(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF00BCD4),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF00BCD4),
          indicatorWeight: 3,
          labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
          unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 14),
          tabs: const [
            Tab(text: 'Animals Data'),
            Tab(text: 'Calving Period'),
            Tab(text: 'Straw Type'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFutureTab<List<Map<String, dynamic>>>(
            AdminService().getSpecies(),
            _buildAnimalsTable,
          ),
          _buildFutureTab<List<Map<String, dynamic>>>(
            AdminService().getCalvingPeriods(),
            _buildCalvingTable,
          ),
          _buildFutureTab<List<Map<String, dynamic>>>(
            AdminService().getStrawTypes(),
            _buildStrawTable,
          ),
        ],
      ),
      bottomNavigationBar: Padding(
         padding: const EdgeInsets.all(16.0),
         child: SizedBox(
           height: 50,
           child: ElevatedButton(
             onPressed: () => _openSheet(_tabController.index),
             style: ElevatedButton.styleFrom(
               backgroundColor: const Color(0xFF00BCD4),
               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
             ),
             child: Text('Add List', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
           ),
         ),
      ),
    );
  }

  Widget _buildFutureTab<T>(Future<T> future, Widget Function(T) builder) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF00BCD4)));
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}', style: GoogleFonts.inter(color: Colors.grey, fontSize: 14)));
        } else if (!snapshot.hasData) {
          return Center(child: Text('No data found', style: GoogleFonts.inter(color: Colors.grey, fontSize: 14)));
        }
        return SingleChildScrollView(padding: const EdgeInsets.all(16), child: builder(snapshot.data!));
      },
    );
  }

  // --- Tables ---

  Widget _buildAnimalsTable(List<Map<String, dynamic>> data) {
    return Table(
      border: TableBorder(
        horizontalInside: BorderSide(color: Colors.grey.shade200),
        verticalInside: BorderSide(color: Colors.grey.shade200),
        bottom: BorderSide(color: Colors.grey.shade200),
      ),
      columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(2), 2: FixedColumnWidth(40)},
      children: [
        _buildTableHeader(['ANIMALS', 'SPECIES', '']),
        ...data.map((item) {
          final breeds = (item['breeds'] as List?)?.map((b) => b).toList() ?? [];
          return _buildAnimalRow(item, breeds);
        }).toList(),
      ],
    );
  }

  TableRow _buildAnimalRow(Map<String, dynamic> item, List<dynamic> breeds) {
    return TableRow(
      children: [
        TableCell(
          verticalAlignment: TableCellVerticalAlignment.top,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(item['name'] ?? '', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Wrap(
            spacing: 8, runSpacing: 8,
            children: breeds.map((b) => _buildChip(b['name'] ?? '')).toList(),
          ),
        ),
        _buildMenuButton(
           onEdit: () => _openSheet(0, existingData: item),
           onDelete: () => _confirmDelete(item['name'], () => AdminService().deleteSpecies(item['id'])),
        )
      ],
    );
  }

  Widget _buildCalvingTable(List<Map<String, dynamic>> data) {
    return Table(
      border: TableBorder(bottom: BorderSide(color: Colors.grey.shade200)),
      columnWidths: const {
        0: FlexColumnWidth(1.0), 
        1: FlexColumnWidth(1.0),  // Oestrus
        2: FlexColumnWidth(1.0),  // 1st Diag
        3: FlexColumnWidth(1.0),  // 2nd Diag
        4: FlexColumnWidth(1.2),  // Duration
        5: FixedColumnWidth(40)
      },
      children: [
        _buildTableHeader(['ANIMAL', 'OESTRUS', '1ST DIAG', '2ND DIAG', 'DURATION', '']),
        ...data.map((item) {
          final oestrusFrom = item['oestrus_from'] ?? 0;
          final oestrusTo = item['oestrus_to'] ?? 0;
          final durationFrom = item['duration_from'] ?? item['duration_days'] ?? 0;
          final durationTo = item['duration_to'] ?? (durationFrom + (item['duration_margin'] ?? 0));
          final diag1 = item['first_diagnosis_from'] ?? item['first_diagnosis_days'] ?? 0;
          final diag2 = item['second_diagnosis_from'] ?? item['second_diagnosis_days'] ?? 0;
          
          return TableRow(children: [
            _buildCell(item['animal_type'] ?? ''),
            _buildCell('$oestrusFrom-$oestrusTo'),
            _buildCell('$diag1 days'),
            _buildCell('$diag2 days'),
            _buildCell('$durationFrom-$durationTo'),
            _buildMenuButton(
               onEdit: () => _openSheet(1, existingData: item),
               onDelete: () => _confirmDelete('this calving period', () => AdminService().deleteCalvingPeriod(item['id'])),
            ),
          ]);
        }).toList(),
      ],
    );
  }




  Widget _buildStrawTable(List<Map<String, dynamic>> data) {
    return Table(
      border: TableBorder(bottom: BorderSide(color: Colors.grey.shade200)),
      columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(2), 2: FixedColumnWidth(40)},
      children: [
        _buildTableHeader(['ANIMALS', 'STRAW', '']),
        ...data.map((item) => TableRow(children: [
          _buildCell(item['animal_type'] ?? ''),
          _buildCell(item['straw_code'] ?? ''),
          _buildMenuButton(
             onEdit: () => _openSheet(2, existingData: item),
             onDelete: () => _confirmDelete(item['straw_code'], () => AdminService().deleteStrawType(item['id'])),
          ),
        ])).toList(),
      ],
    );
  }

  // --- Helpers ---
  TableRow _buildTableHeader(List<String> cells) {
    return TableRow(
      decoration: BoxDecoration(color: Colors.grey.shade50),
      children: cells.map((c) => Padding(padding: const EdgeInsets.all(12), child: Text(c, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12)))).toList(),
    );
  }

  Widget _buildCell(String text) => Padding(padding: const EdgeInsets.all(16), child: Text(text, style: GoogleFonts.inter(fontSize: 13)));

  Widget _buildChip(String label) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
      child: Text(label, style: GoogleFonts.inter(fontSize: 12)),
  );

  Widget _buildMenuButton({required VoidCallback onEdit, required VoidCallback onDelete}) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      color: Colors.white,
      icon: const Icon(Icons.more_vert, color: Colors.grey, size: 20),
      onSelected: (value) {
        if (value == 'edit') onEdit();
        if (value == 'delete') onDelete();
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Edit')])),
        const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))])),
      ],
    );
  }

  void _openSheet(int index, {Map<String, dynamic>? existingData}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: index == 0 
              ? _AddAnimalForm(existingData: existingData) 
              : SingleChildScrollView(
                  child: index == 1 
                      ? _AddCalvingForm(existingData: existingData) 
                      : _AddStrawForm(existingData: existingData),
                ),
        ),
      ),
    ).then((_) => setState(() {})); 
  }

  Future<void> _confirmDelete(String name, Future<void> Function() deleteAction) async {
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
                  Flexible(
                    child: Text('Delete Confirmation', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red), overflow: TextOverflow.ellipsis),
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
              Text('Are you sure you want to permanently delete $name?', style: GoogleFonts.inter(fontSize: 14, color: Colors.black87)),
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
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.inter(color: const Color(0xFF455A64), fontWeight: FontWeight.w600),
                    ),),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      backgroundColor: const Color(0xFFD32F2F),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    onPressed: () async {
                      Navigator.pop(context);
                      try {
                        await deleteAction();
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deleted successfully')));
                      } catch (e) {
                         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                      }
                    },
                    child: Text('Delete', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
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

// --- Reusable Forms (Add/Edit) ---

class _AddAnimalForm extends StatefulWidget {
  final Map<String, dynamic>? existingData;
  const _AddAnimalForm({this.existingData});
  @override
  State<_AddAnimalForm> createState() => _AddAnimalFormState();
}
class _AddAnimalFormState extends State<_AddAnimalForm> {
  final _formKey = GlobalKey<FormState>();
  final _animalCtrl = TextEditingController();
  final List<TextEditingController> _speciesCtrls = []; 
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingData != null) {
      _animalCtrl.text = widget.existingData!['name'] ?? '';
      final breeds = widget.existingData!['breeds'] as List?;
      if (breeds != null && breeds.isNotEmpty) {
        for (var b in breeds) {
          _speciesCtrls.add(TextEditingController(text: b['name']));
        }
      } else {
        _speciesCtrls.add(TextEditingController());
      }
    } else {
      _speciesCtrls.add(TextEditingController());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.existingData != null ? 'Edit Animal Data' : 'Add Animal Data', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF111827))),
          const SizedBox(height: 20),
          _buildLabel('Animal'),
          const SizedBox(height: 8),
          _buildTextField(_animalCtrl, 'Enter Animal Name', isMandatory: true),
          const SizedBox(height: 20),
          _buildLabel('Species'), 
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              itemCount: _speciesCtrls.length,
              separatorBuilder: (c, i) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 12.0),
                      child: Icon(Icons.drag_indicator, color: Colors.grey),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: _buildTextField(_speciesCtrls[index], 'Enter Species Name', isMandatory: true)),
                    IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => setState(() => _speciesCtrls.removeAt(index)))
                  ],
                );
              },
            ),
          ),
        TextButton.icon(
          onPressed: () => setState(() => _speciesCtrls.add(TextEditingController())),
          icon: const Icon(Icons.add),
          label: const Text('Add Row'),
        ),
        const SizedBox(height: 12),
        const SizedBox(height: 12),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00BCD4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : Text('Save', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    ),
  );
}

  Widget _buildTextField(TextEditingController ctrl, String hint, {bool isMandatory = false}) {
    return TextFormField(
      controller: ctrl,
      style: GoogleFonts.inter(fontSize: 14),
      validator: isMandatory ? (value) => (value == null || value.trim().isEmpty) ? 'This field is required' : null : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF00BCD4))),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Colors.red)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Colors.red, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        errorStyle: GoogleFonts.inter(color: Colors.red, fontSize: 12),
      ),
    );
  }

  Widget _buildLabel(String text, {bool isMandatory = true}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
        children: [
          if (isMandatory)
            const TextSpan(text: ' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    try {
      final animalName = _animalCtrl.text.trim();
      final breeds = _speciesCtrls.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
      
      if (breeds.isEmpty) {
        throw Exception('At least one species is required');
      }
      
      if (widget.existingData != null) {
        // Edit Mode: Send preferred payload
        await AdminService().updateSpecies(widget.existingData!['id'], {
          'animal_name': animalName,
          'species': breeds // Sending list of strings as requested
        });
      } else {
        // Add Mode
        final speciesId = await AdminService().addSpecies(animalName);
        for (var breed in breeds) {
           await AdminService().addBreed(speciesId, breed);
        }
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class _AddCalvingForm extends StatefulWidget {
  final Map<String, dynamic>? existingData;
  const _AddCalvingForm({this.existingData});
  @override
  State<_AddCalvingForm> createState() => _AddCalvingFormState();
}
class _AddCalvingFormState extends State<_AddCalvingForm> {
  final _formKey = GlobalKey<FormState>();
  final _animalCtrl = TextEditingController();
  List<String> _availableSpecies = [];
  String? _selectedSpecies;
  bool _isFetchingSpecies = false;
  
  // Oestrus Cycle Range
  final _oestrusFromCtrl = TextEditingController();
  final _oestrusToCtrl = TextEditingController();
  
  // Duration Range
  final _durationFromCtrl = TextEditingController();
  final _durationToCtrl = TextEditingController();
  
  // Diagnosis fields (Single values)
  final _diag1Ctrl = TextEditingController();
  final _diag2Ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchSpecies();
    if (widget.existingData != null) {
      _selectedSpecies = widget.existingData!['animal_type'];
      _animalCtrl.text = _selectedSpecies ?? '';
      _oestrusFromCtrl.text = widget.existingData!['oestrus_from']?.toString() ?? '';
      _oestrusToCtrl.text = widget.existingData!['oestrus_to']?.toString() ?? '';
      _durationFromCtrl.text = widget.existingData!['duration_from']?.toString() ?? widget.existingData!['duration_days']?.toString() ?? '';
      _durationToCtrl.text = widget.existingData!['duration_to']?.toString() ?? '';
      _diag1Ctrl.text = widget.existingData!['first_diagnosis_from']?.toString() ?? widget.existingData!['first_diagnosis_days']?.toString() ?? '';
      _diag2Ctrl.text = widget.existingData!['second_diagnosis_from']?.toString() ?? widget.existingData!['second_diagnosis_days']?.toString() ?? '';
    }
  }

  Future<void> _fetchSpecies() async {
    setState(() => _isFetchingSpecies = true);
    try {
      final species = await AdminService().getSpecies();
      setState(() {
        _availableSpecies = species.map((s) => (s['name'] ?? s['animal_name'] ?? '').toString()).where((s) => s.isNotEmpty).toList();
        
        // Fix Crash: Ensure selected species exists in the new list
        if (_selectedSpecies != null && !_availableSpecies.contains(_selectedSpecies)) {
          _selectedSpecies = null;
          _animalCtrl.clear();
        }
      });
    } catch (e) {
      debugPrint('Error fetching species: $e');
    } finally {
      if (mounted) setState(() => _isFetchingSpecies = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.existingData != null ? 'Edit Calving Period' : 'Calving Period Data', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF111827))),
          const SizedBox(height: 20),
          
          // Animal Name
          _buildLabel('Animal'),
          const SizedBox(height: 8),
          _isFetchingSpecies 
            ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
            : AppDropdownField<String>(
                value: _selectedSpecies,
                items: _availableSpecies,
                itemLabel: (s) => s,
                hint: 'Select Animal',
                onChanged: (val) {
                  setState(() {
                    _selectedSpecies = val;
                    _animalCtrl.text = val ?? '';
                  });
                },
              ),
          const SizedBox(height: 16),
          // Oestrus Cycle Range
          _buildLabel('Oestrus Cycle (days)'),
          const SizedBox(height: 8),
          _buildRangeRow(_oestrusFromCtrl, _oestrusToCtrl),
          const SizedBox(height: 16),
          
          // Duration (Calving Period) Range
          _buildLabel('Duration / Calving Period (days)'),
          const SizedBox(height: 8),
          _buildRangeRow(_durationFromCtrl, _durationToCtrl),
          const SizedBox(height: 16),

          // 1st Diagnosis
          _buildLabel('1st Diagnosis (days)'),
          const SizedBox(height: 8),
          _buildFormField(_diag1Ctrl, 'Enter 1st Diagnosis', isNumber: true),
          const SizedBox(height: 16),
          
          // 2nd Diagnosis
          _buildLabel('2nd Diagnosis (days)', isMandatory: false),
          const SizedBox(height: 8),
          _buildFormField(_diag2Ctrl, 'Enter 2nd Diagnosis', isNumber: true, isMandatory: false),
          const SizedBox(height: 24),
          
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                
                try {
                  final data = {
                    'animal_type': _animalCtrl.text,
                    'oestrus_from': int.tryParse(_oestrusFromCtrl.text) ?? 0,
                    'oestrus_to': int.tryParse(_oestrusToCtrl.text) ?? 0,
                    'duration_from': int.tryParse(_durationFromCtrl.text) ?? 0,
                    'duration_to': int.tryParse(_durationToCtrl.text) ?? 0,
                    'first_diagnosis_days': int.tryParse(_diag1Ctrl.text) ?? 0,
                    'second_diagnosis_days': int.tryParse(_diag2Ctrl.text) ?? 0,
                    'first_diagnosis_from': int.tryParse(_diag1Ctrl.text) ?? 0,
                    'second_diagnosis_from': int.tryParse(_diag2Ctrl.text) ?? 0,
                    'duration_days': int.tryParse(_durationFromCtrl.text) ?? 0,
                    'duration_margin': (int.tryParse(_durationToCtrl.text) ?? 0) - (int.tryParse(_durationFromCtrl.text) ?? 0),
                  };

                  if (_animalCtrl.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter Animal name')));
                    return;
                  }
                  
                  if (widget.existingData != null) {
                    await AdminService().updateCalvingPeriod(widget.existingData!['id'], data);
                  } else {
                    await AdminService().addCalvingPeriod(data);
                  }
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BCD4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text('Save', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRangeRow(TextEditingController fromCtrl, TextEditingController toCtrl, {bool isMandatory = true}) {
    return Row(
      children: [
        Expanded(child: _buildFormField(fromCtrl, 'From', isNumber: true, isMandatory: isMandatory)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('to', style: GoogleFonts.inter(color: Colors.grey)),
        ),
        Expanded(child: _buildFormField(toCtrl, 'To', isNumber: true, isMandatory: isMandatory)),
      ],
    );
  }

  Widget _buildFormField(TextEditingController ctrl, String hint, {bool isNumber = false, bool isMandatory = true}) {
    return TextFormField(
      controller: ctrl,
      style: GoogleFonts.inter(fontSize: 14),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      validator: isMandatory ? (value) => (value == null || value.trim().isEmpty) ? 'Required' : null : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF00BCD4))),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Colors.red)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Colors.red, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        errorStyle: GoogleFonts.inter(color: Colors.red, fontSize: 12),
      ),
    );
  }

  Widget _buildLabel(String text, {bool isMandatory = true}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
        children: [
          if (isMandatory)
            const TextSpan(text: ' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}



class _AddStrawForm extends StatefulWidget {
  final Map<String, dynamic>? existingData;
  const _AddStrawForm({this.existingData});
  @override
  State<_AddStrawForm> createState() => _AddStrawFormState();
}
class _AddStrawFormState extends State<_AddStrawForm> {
  final _formKey = GlobalKey<FormState>();
  final _animalCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _specsCtrl = TextEditingController();
  
  List<String> _availableSpecies = [];
  String? _selectedSpecies;
  bool _isFetchingSpecies = false;

  @override
  void initState() {
     super.initState();
     _fetchSpecies();
     if (widget.existingData != null) {
       _selectedSpecies = widget.existingData!['animal_type'];
       _animalCtrl.text = _selectedSpecies ?? '';
       _codeCtrl.text = widget.existingData!['straw_code'] ?? '';
       _specsCtrl.text = widget.existingData!['specifications'] ?? '';
     }
  }

  Future<void> _fetchSpecies() async {
    setState(() => _isFetchingSpecies = true);
    try {
      final species = await AdminService().getSpecies();
      setState(() {
        _availableSpecies = species.map((s) => (s['name'] ?? s['animal_name'] ?? '').toString()).where((s) => s.isNotEmpty).toList();
        
        // Ensure selected species exists in the new list (Fix consistency)
        if (_selectedSpecies != null && !_availableSpecies.contains(_selectedSpecies)) {
             // If editing and value not in list, maybe keep it or clear it. 
             // To match other form behavior, we'll clear if invalid to prevent crash.
             _selectedSpecies = null;
             _animalCtrl.clear();
        }
      });
    } catch (e) {
      debugPrint('Error fetching species: $e');
    } finally {
      if (mounted) setState(() => _isFetchingSpecies = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
         mainAxisSize: MainAxisSize.min,
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
          Text(widget.existingData != null ? 'Edit Straw Type' : 'Straw Type Data', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF111827))),
          const SizedBox(height: 20),
          _buildLabel('Animal'),
          const SizedBox(height: 8),
          _isFetchingSpecies 
            ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
            : AppDropdownField<String>(
                value: _selectedSpecies,
                items: _availableSpecies,
                itemLabel: (s) => s,
                hint: 'Select Animal',
                onChanged: (val) {
                  setState(() {
                    _selectedSpecies = val;
                    _animalCtrl.text = val ?? '';
                  });
                },
              ),
          const SizedBox(height: 16),
          _buildLabel('Straw Code'),
          const SizedBox(height: 8),
          _buildFormField(_codeCtrl, 'Enter Straw Code'),
          const SizedBox(height: 16),
          _buildLabel('Specifications', isMandatory: false),
          const SizedBox(height: 8),
          _buildFormField(_specsCtrl, 'Enter Specifications', isMandatory: false),
          const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                
                try {
                  final data = {
                    'animal_type': _animalCtrl.text,
                    'straw_code': _codeCtrl.text,
                    'specifications': _specsCtrl.text,
                  };

                  if (_animalCtrl.text.isEmpty || _codeCtrl.text.isEmpty) {
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill Animal and Straw Code')));
                     return;
                  }
                  if (widget.existingData != null) {
                    await AdminService().updateStrawType(widget.existingData!['id'], data);
                  } else {
                    await AdminService().addStrawType(data);
                  }
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00BCD4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Save', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    ),
  );
}

  Widget _buildFormField(TextEditingController ctrl, String hint, {bool isMandatory = true}) {
    return TextFormField(
      controller: ctrl,
      style: GoogleFonts.inter(fontSize: 14),
      validator: isMandatory ? (value) => (value == null || value.trim().isEmpty) ? 'This field is required' : null : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF00BCD4))),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Colors.red)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Colors.red, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        errorStyle: GoogleFonts.inter(color: Colors.red, fontSize: 12),
      ),
    );
  }

  Widget _buildLabel(String text, {bool isMandatory = true}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
        children: [
          if (isMandatory)
            const TextSpan(text: ' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
