import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../models/ai_schedule_model.dart';
import '../../services/admin_service.dart';
import '../../services/farmer_service.dart';
import '../../widgets/ai_status_update_sheet.dart';
import '../../widgets/app_form_widgets.dart';
import '../inventory/inventory_screen.dart';

class AIScheduleScreen extends StatefulWidget {
  final bool showBackButton;
  
  const AIScheduleScreen({super.key, this.showBackButton = false});

  @override
  State<AIScheduleScreen> createState() => _AIScheduleScreenState();
}

class _AIScheduleScreenState extends State<AIScheduleScreen> {
  final AdminService _adminService = AdminService();
  List<AISchedule> _schedules = [];
  bool _isLoading = true;
  String? _errorMessage;
  
  bool _isUpcomingExpanded = true;
  bool _isPendingExpanded = false;
  bool _isSuccessExpanded = false;
  bool _isFailureExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    if (_schedules.isEmpty) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    
    try {
      final schedules = await _adminService.getAISchedules();
      setState(() {
        _schedules = schedules;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('[AIScheduleScreen] Error loading schedules: $e');
      setState(() {
        _errorMessage = 'Failed to load schedules. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleStatusUpdate(String aiId, String status) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final farmerService = FarmerService();
      await farmerService.updateAIStatus(aiId, status);

      // Close loading indicator
      if (mounted) Navigator.pop(context);

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status updated to $status'),
            backgroundColor: Colors.green,
          ),
        );
      }

      // Refresh the list to reflect changes
      _loadSchedules();

    } catch (e) {
      // Close loading indicator
      if (mounted) Navigator.pop(context);

      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showStatusUpdateDialog(AISchedule schedule) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AIStatusUpdateSheet(
        recordId: schedule.id,
        onStatusSelected: (status) {
          // Status selected callback (already pops the sheet inside the widget, but let's be safe)
          // The sheet pops itself, so we just handle the update logic here.
          _handleStatusUpdate(schedule.id, status);
        },
      ),
    );
  }

  List<AISchedule> get _upcomingSchedules {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _schedules.where((s) {
      final isNoStatus = s.resultStatus == null || s.resultStatus!.isEmpty;
      final isFuture = s.dueDate.isAfter(today) || s.dueDate.isAtSameMomentAs(today);
      return isNoStatus && isFuture;
    }).toList();
  }

  List<AISchedule> get _pendingSchedules {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _schedules.where((s) {
      final isNoStatus = s.resultStatus == null || s.resultStatus!.isEmpty;
      final isPast = s.dueDate.isBefore(today);
      return isNoStatus && isPast;
    }).toList();
  }

  List<AISchedule> get _successSchedules {
    return _schedules.where((s) => 
      s.resultStatus?.toLowerCase() == 'success' || 
      s.resultStatus?.toLowerCase() == 'pregnant'
    ).toList();
  }

  List<AISchedule> get _failureSchedules {
    return _schedules.where((s) => 
      s.resultStatus?.toLowerCase() == 'failure' || 
      s.resultStatus?.toLowerCase() == 'failed'
    ).toList();
  }

  void _openInventory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const InventoryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadSchedules,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadSchedules,
                    color: const Color(0xFF00BCD4),
                    backgroundColor: Colors.white,
                    child: _buildScheduleList(),
                  ),
                ),
                _buildAccessInventoryButton(),
              ],
            ),
    );
  }


  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'Pregnancy Diagnosis',
        style: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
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
      centerTitle: true,
      automaticallyImplyLeading: false,
      leading:
          widget.showBackButton ? const BackButton(color: Colors.black) : null,
    );
  }

  Widget _buildScheduleList() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _buildExpandableSection(
            title: 'Upcoming',
            isExpanded: _isUpcomingExpanded,
            onToggle: () => setState(() => _isUpcomingExpanded = !_isUpcomingExpanded),
            items: _upcomingSchedules,
            statusColor: Colors.blue,
            onStatusUpdate: _showStatusUpdateDialog,
          ),
          const SizedBox(height: 8),
          _buildExpandableSection(
            title: 'Pending',
            isExpanded: _isPendingExpanded,
            onToggle: () => setState(() => _isPendingExpanded = !_isPendingExpanded),
            items: _pendingSchedules,
            statusColor: Colors.orange,
            onStatusUpdate: _showStatusUpdateDialog,
          ),
          const SizedBox(height: 8),
          _buildExpandableSection(
            title: 'Success',
            isExpanded: _isSuccessExpanded,
            onToggle: () => setState(() => _isSuccessExpanded = !_isSuccessExpanded),
            items: _successSchedules,
            statusColor: Colors.green,
          ),
          const SizedBox(height: 8),
          _buildExpandableSection(
            title: 'Failure',
            isExpanded: _isFailureExpanded,
            onToggle: () => setState(() => _isFailureExpanded = !_isFailureExpanded),
            items: _failureSchedules,
            statusColor: Colors.red,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildExpandableSection({
    required String title,
    required bool isExpanded,
    required VoidCallback onToggle,
    required List<AISchedule> items,
    required Color statusColor,
    Function(AISchedule)? onStatusUpdate,
  }) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${items.length})',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.black54,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isExpanded)
          items.isEmpty
              ? _buildEmptyState(title)
              : Column(
                  children: items.map((schedule) => _AIScheduleCard(
                    schedule: schedule,
                    onStatusUpdate: onStatusUpdate != null 
                        ? () => onStatusUpdate(schedule) 
                        : null,
                  )).toList(),
                ),
      ],
    );
  }

  Widget _buildEmptyState(String sectionTitle) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline, size: 20, color: Colors.grey.shade400),
          const SizedBox(width: 8),
          Text(
            'No $sectionTitle records',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'upcoming':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      case 'success':
      case 'pregnant':
        return Colors.green;
      case 'failure':
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildAccessInventoryButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: PrimaryButton(
          label: 'Access Inventory',
          onPressed: _openInventory,
        ),
      ),
    );
  }
}

// =============================================================================
// AI SCHEDULE CARD WIDGET
// =============================================================================

class _AIScheduleCard extends StatelessWidget {
  final AISchedule schedule;
  final VoidCallback? onStatusUpdate;

  const _AIScheduleCard({
    required this.schedule,
    this.onStatusUpdate,
  });

  @override
  Widget build(BuildContext context) {
    // Check if status update is allowed (status is null/empty)
    // AND a callback is provided (which we'll do for Upcoming/Pending sections)
    final canUpdateStatus = (schedule.resultStatus == null || schedule.resultStatus!.isEmpty) && onStatusUpdate != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: schedule.farmerImage.isNotEmpty
                    ? NetworkImage(schedule.farmerImage)
                    : null,
                backgroundColor: Colors.grey.shade200,
                child: schedule.farmerImage.isEmpty
                    ? Text(
                        schedule.farmerName.isNotEmpty
                            ? schedule.farmerName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFC5A358), // Premium golden initial
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      schedule.farmerId,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${schedule.farmerName} (${schedule.location})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          schedule.animalName,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primary),
                          ),
                          child: Text(
                            schedule.petId,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        if (schedule.resultStatus != null && schedule.resultStatus!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getStatusTagColor(schedule.resultStatus!).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              schedule.resultStatus!,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: _getStatusTagColor(schedule.resultStatus!),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Due Date',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('dMMM').format(schedule.dueDate),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (canUpdateStatus) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 36,
              child: ElevatedButton(
                onPressed: onStatusUpdate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: EdgeInsets.zero,
                ),
                child: const Text(
                  'Update Pregnancy Status',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusTagColor(String status) {
    status = status.toLowerCase();
    if (status == 'success' || status == 'pregnant') return Colors.green;
    if (status == 'failure' || status == 'failed') return Colors.red;
    return Colors.grey;
  }
}
