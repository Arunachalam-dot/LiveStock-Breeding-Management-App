import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants/app_colors.dart';
import '../models/farmer_models.dart';
import 'app_form_widgets.dart';

/// Bottom sheet widget for entering treatment details.
class VaccineDetailsBottomSheet extends StatefulWidget {
  final String animalId;
  final Future<void> Function(Map<String, dynamic> data) onSave;
  final TreatmentRecord? editRecord;

  const VaccineDetailsBottomSheet({
    super.key,
    required this.animalId,
    required this.onSave,
    this.editRecord,
  });

  @override
  State<VaccineDetailsBottomSheet> createState() =>
      _VaccineDetailsBottomSheetState();
}

const List<String> _unitOptions = ['ml', 'mg', 'g', 'tablet', 'capsule', 'drops'];

class _DrugEntryControllers {
  final TextEditingController drugController;
  final TextEditingController quantityController;
  String unit;

  _DrugEntryControllers()
      : drugController = TextEditingController(),
        quantityController = TextEditingController(),
        unit = 'ml';

  void dispose() {
    drugController.dispose();
    quantityController.dispose();
  }
}

class _VaccineDetailsBottomSheetState extends State<VaccineDetailsBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _diagnosisController = TextEditingController();
  final _notesController = TextEditingController();
  final List<_DrugEntryControllers> _drugEntries = [];
  bool _isLoading = false;
  late DateTime _selectedDate;

  bool get _isEditMode => widget.editRecord != null;

  @override
  void initState() {
    super.initState();
    final record = widget.editRecord;
    if (record != null) {
      _selectedDate = record.treatmentDate;
      _diagnosisController.text = record.tentativeDiagnosis;
      _notesController.text = record.notes;
      if (record.drugs.isNotEmpty) {
        for (final drug in record.drugs) {
          final entry = _DrugEntryControllers();
          entry.drugController.text = drug.drugName;
          entry.quantityController.text =
              drug.quantity > 0 ? drug.quantity.toString() : '';
          entry.unit = _unitOptions.contains(drug.unit) ? drug.unit : 'ml';
          _drugEntries.add(entry);
        }
      } else {
        _drugEntries.add(_DrugEntryControllers());
      }
    } else {
      _selectedDate = DateTime.now();
      _drugEntries.add(_DrugEntryControllers());
    }
  }

  @override
  void dispose() {
    _diagnosisController.dispose();
    _notesController.dispose();
    for (final entry in _drugEntries) {
      entry.dispose();
    }
    super.dispose();
  }

  void _addDrugEntry() {
    setState(() {
      _drugEntries.add(_DrugEntryControllers());
    });
  }

  void _removeDrugEntry(int index) {
    if (_drugEntries.length <= 1) return;
    setState(() {
      _drugEntries[index].dispose();
      _drugEntries.removeAt(index);
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _handleSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // Build drugs array
    final drugs = <Map<String, dynamic>>[];
    for (final entry in _drugEntries) {
      final drugName = entry.drugController.text.trim();
      final quantityText = entry.quantityController.text.trim();
      if (drugName.isNotEmpty) {
        drugs.add({
          'drug_name': drugName,
          'quantity': double.tryParse(quantityText) ?? 0,
          'unit': entry.unit,
        });
      }
    }

    final data = {
      'tentative_diagnosis': _diagnosisController.text.trim(),
      'drugs': drugs,
      'notes': _notesController.text.trim(),
      'treatment_date': _selectedDate.toIso8601String(),
    };

    setState(() => _isLoading = true);

    try {
      await widget.onSave(data);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDragHandle(),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    _buildTitle(),
                    const SizedBox(height: 20),
                    _buildDateField(),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _diagnosisController,
                      label: 'Tentative Diagnosis',
                      hintText: 'Enter diagnosis',
                      isRequired: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Diagnosis is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildDrugSection(),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _notesController,
                      label: 'Notes',
                      hintText: 'Write a message...',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          _buildSaveButton(),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildTitle() {
    return Center(
      child: Text(
        _isEditMode ? 'Edit Treatment Details' : 'Treatment Details',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Date',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickDate,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('dd MMM yyyy').format(_selectedDate),
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
                Icon(Icons.calendar_today_outlined, size: 18, color: Colors.grey.shade600),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDrugSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text: const TextSpan(
                text: 'Prescription Drugs',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
                children: [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: _addDrugEntry,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, size: 16, color: AppColors.primary),
                  SizedBox(width: 4),
                  Text(
                    'Add New Drug',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...List.generate(_drugEntries.length, (index) {
          return _buildDrugRow(index);
        }),
      ],
    );
  }

  Widget _buildDrugRow(int index) {
    final entry = _drugEntries[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: AppTextField(
              controller: entry.drugController,
              hintText: 'Drug Name',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: AppTextField(
              controller: entry.quantityController,
              hintText: 'Qty',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: AppDropdownField<String>(
              value: entry.unit,
              items: _unitOptions,
              itemLabel: (item) => item,
              hint: 'Unit',
              onChanged: (val) {
                if (val != null) {
                  setState(() => entry.unit = val);
                }
              },
            ),
          ),
          if (_drugEntries.length > 1) ...[
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: InkWell(
                onTap: () => _removeDrugEntry(index),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.red.shade50,
                  ),
                  child: Icon(Icons.close, size: 16, color: Colors.red.shade400),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    _isEditMode ? 'Update' : 'Save',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
