import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/farmer_models.dart';
import 'ai_phase_indicator.dart';
import 'ai_status_update_sheet.dart';

class AITimelineWidget extends StatelessWidget {
  final List<AIRecord> records;
  final Function(AIRecord, String)? onStatusUpdate;
  final String? species; // Animal species for dynamic labeling

  const AITimelineWidget({
    super.key,
    required this.records,
    this.onStatusUpdate,
    this.species,
  });

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) return const SizedBox.shrink();

    final sortedRecords = List<AIRecord>.from(records)
      ..sort((a, b) => a.aiId.compareTo(b.aiId));

    AIRecord? activeSuccessRecord;
    if (sortedRecords.isNotEmpty) {
      final latest = sortedRecords.last;
      final status = latest.status.toLowerCase();
      final isSuccess = status == 'success' || status == 'pregnant';
      final isNotPast = latest.endDate.isAfter(DateTime.now());
      if (isSuccess && isNotPast) {
        activeSuccessRecord = latest;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (activeSuccessRecord != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: AIPhaseIndicator(
              aiRecord: activeSuccessRecord,
              species: species,
            ),
          ),
        if (activeSuccessRecord != null) const SizedBox(height: 24),
        _buildVerticalTimeline(context, sortedRecords),
      ],
    );
  }

  Widget _buildVerticalTimeline(
      BuildContext context, List<AIRecord> sortedRecords) {
    // Calculate attempt labels
    final Map<String, int> attemptCounts = {};
    int currentAttemptCount = 1;
    for (var record in sortedRecords) {
      attemptCounts[record.aiId] = currentAttemptCount;
      final status = record.status.toLowerCase();
      if (status == 'success' || status == 'pregnant') {
        currentAttemptCount = 1;
      } else if (status == 'failed' || status == 'failure') {
        currentAttemptCount++;
      }
    }

    // Build event list
    final List<Map<String, dynamic>> events = [];
    final displayRecords = sortedRecords.reversed.toList();

    for (var i = 0; i < displayRecords.length; i++) {
      final record = displayRecords[i];
      final attempt = attemptCounts[record.aiId] ?? 1;
      final status = record.status.toLowerCase();

<<<<<<< HEAD
      // Update Pregnancy Status button for latest pending record
=======
      // Update Status button for latest pending record
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
      if (i == 0 && status == 'inseminated') {
        // Check if diagnosis date has been reached
        final diagnosisDate = record.diagnosisDate ?? record.dateOfAI.add(Duration(days: record.diagnosisInterval ?? 60));

        // Normalize to date-only (ignore time component)
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final diagnosisDay = DateTime(diagnosisDate.year, diagnosisDate.month, diagnosisDate.day);

        final canUpdate = today.isAfter(diagnosisDay) || today.isAtSameMomentAs(diagnosisDay);
        final daysUntilDiagnosis = diagnosisDay.difference(today).inDays;

        // Debug logging
        debugPrint('═══ AI Timeline Date Debug ═══');
        debugPrint('AI Date: ${record.dateOfAI}');
        debugPrint('Diagnosis Interval: ${record.diagnosisInterval}');
        debugPrint('Record Diagnosis Date: ${record.diagnosisDate}');
        debugPrint('Calculated Diagnosis Date: $diagnosisDate');
        debugPrint('Today (normalized): $today');
        debugPrint('Diagnosis Day (normalized): $diagnosisDay');
        debugPrint('Days Until Diagnosis: $daysUntilDiagnosis');
        debugPrint('Can Update: $canUpdate');
        debugPrint('═══════════════════════════');

        events.add({
          'type': 'header_action',
          'record': record,
          'color': Colors.grey.shade400,
          'canUpdate': canUpdate,
          'daysUntilDiagnosis': daysUntilDiagnosis,
          'diagnosisDate': diagnosisDate,
        });
      }

      // Status banner
      if (status == 'failed' || status == 'failure') {
        events.add({
          'title': record.doctorName ?? record.veterinarianName,
          'date': DateFormat('dd MMM yyyy').format(
              record.statusUpdateDate ??
                  record.dateOfAI.add(const Duration(days: 21))),
          'type': 'status_banner',
          'status': 'Failed',
          'color': const Color(0xFFEF5350),
          'doctorImage': record.veterinarianImage,
        });
      } else if (status == 'success' || status == 'pregnant') {
        events.add({
          'title': record.doctorName ?? record.veterinarianName,
          'date': DateFormat('dd MMM yyyy').format(
              record.statusUpdateDate ??
                  record.dateOfAI.add(const Duration(days: 90))),
          'type': 'status_banner',
          'status': 'Success',
          'color': const Color(0xFF66BB6A),
          'doctorImage': record.veterinarianImage,
        });
      }

      // Insemination event
      String attemptLabel = 'Inseminated';
      if (attempt == 2) attemptLabel = '2nd Attempt';
      if (attempt == 3) attemptLabel = '3rd Attempt';
      if (attempt > 3) attemptLabel = '${attempt}th Attempt';

      events.add({
        'title': record.doctorName ?? record.veterinarianName,
        'date': DateFormat('dd MMM yyyy').format(record.dateOfAI),
        'status': record.status,
        'attemptLabel': attemptLabel,
        'type': 'info_with_tag',
        'doctorImage': record.veterinarianImage,
        'color': (status == 'failed' || status == 'failure')
            ? const Color(0xFFEF5350)
            : const Color(0xFF66BB6A),
      });
    }

    const double dotSize = 14.0;
    const double railWidth = 32.0;
    const double lineWidth = 3.0;
    const double itemSpacing = 8.0;

    return Column(
      children: List.generate(events.length, (index) {
        final event = events[index];
        final isFirst = index == 0;
        final isLast = index == events.length - 1;
        final color = event['color'] as Color;
        final isHeaderAction = event['type'] == 'header_action';
        final nextColor =
            isLast ? Colors.transparent : (events[index + 1]['color'] as Color);

        // Dot aligns with the vertical center of the card top area
        final double dotTopOffset = isHeaderAction ? 16.0 : 18.0;

        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : itemSpacing),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Timeline rail
                SizedBox(
                  width: railWidth,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Top line
                      if (!isFirst)
                        Positioned(
                          top: 0,
                          left: (railWidth - lineWidth) / 2,
                          child: Container(
                            width: lineWidth,
                            height: dotTopOffset + dotSize / 2,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(lineWidth / 2),
                            ),
                          ),
                        ),
                      // Bottom line (extends into spacing gap)
                      if (!isLast)
                        Positioned(
                          top: dotTopOffset + dotSize / 2,
                          bottom: -itemSpacing,
                          left: (railWidth - lineWidth) / 2,
                          child: Container(
                            width: lineWidth,
                            decoration: BoxDecoration(
                              color: nextColor,
                              borderRadius: BorderRadius.circular(lineWidth / 2),
                            ),
                          ),
                        ),
                      // Dot
                      Positioned(
                        top: dotTopOffset,
                        left: (railWidth - dotSize) / 2,
                        child: Container(
                          width: dotSize,
                          height: dotSize,
                          decoration: BoxDecoration(
                            color: isHeaderAction ? Colors.white : color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isHeaderAction
                                  ? Colors.grey.shade400
                                  : color,
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(child: _buildEventCard(context, event)),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ── Card builders ──────────────────────────────────────────────────────

  Widget _buildEventCard(BuildContext context, Map<String, dynamic> event) {
    final type = event['type'] as String;

    if (type == 'header_action') {
      return _buildUpdateStatusCard(context, event);
    }
    if (type == 'status_banner') {
      return _buildStatusBannerCard(event);
    }
    return _buildInjectionCard(event);
  }

<<<<<<< HEAD
  /// Small, compact "Update Pregnancy Status" row
=======
  /// Small, compact "Update Status" row
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
  Widget _buildUpdateStatusCard(
      BuildContext context, Map<String, dynamic> event) {
    final canUpdate = event['canUpdate'] as bool;
    final daysUntilDiagnosis = event['daysUntilDiagnosis'] as int;
    final diagnosisDate = event['diagnosisDate'] as DateTime;

    return GestureDetector(
      onTap: canUpdate ? () => _openStatusUpdate(context, event['record'] as AIRecord) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: canUpdate ? Colors.white : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: canUpdate ? Colors.grey.shade300 : Colors.grey.shade200,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.update,
                  size: 16,
                  color: canUpdate ? Colors.grey.shade700 : Colors.grey.shade400,
                ),
                const SizedBox(width: 8),
                Text(
<<<<<<< HEAD
                  'Update Pregnancy Status',
=======
                  'Update Status',
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: canUpdate ? Colors.grey.shade800 : Colors.grey.shade400,
                  ),
                ),
                const Spacer(),
                if (canUpdate)
                  Icon(Icons.chevron_right, size: 18, color: Colors.grey.shade400),
              ],
            ),
            if (!canUpdate) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.schedule, size: 12, color: Colors.orange.shade700),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      daysUntilDiagnosis > 0
                          ? 'Available in $daysUntilDiagnosis day${daysUntilDiagnosis > 1 ? 's' : ''} (on ${DateFormat('dd MMM yyyy').format(diagnosisDate)})'
                          : daysUntilDiagnosis == 0
                              ? 'Available today (${DateFormat('dd MMM yyyy').format(diagnosisDate)})'
                              : 'Available on ${DateFormat('dd MMM yyyy').format(diagnosisDate)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Success / Failed banner card
  Widget _buildStatusBannerCard(Map<String, dynamic> event) {
    final color = event['color'] as Color;
    final isFailed = (event['status'] as String) == 'Failed';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                _buildAvatar(event),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    event['title'].toString(),
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
                Text(
                  event['date'].toString(),
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          // Status strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: color,
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(9)),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isFailed ? Icons.close_rounded : Icons.check_rounded,
                  color: Colors.white,
                  size: 15,
                ),
                const SizedBox(width: 4),
                Text(
                  event['status'] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Injection event card
  Widget _buildInjectionCard(Map<String, dynamic> event) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tags
          Row(
            children: [
              if (event['attemptLabel'] != null)
                _buildTag(
                  event['attemptLabel'].toString(),
                  const Color(0xFFE8F5E9),
                  const Color(0xFF388E3C),
                ),
              if (event['status'] != null &&
                  event['status'].toString().toLowerCase() != 'inseminated') ...[
                const SizedBox(width: 6),
                _buildTag(
                  event['status'].toString(),
                  _isFailedStatus(event['status'].toString())
                      ? const Color(0xFFFFEBEE)
                      : const Color(0xFFE8F5E9),
                  _isFailedStatus(event['status'].toString())
                      ? const Color(0xFFD32F2F)
                      : const Color(0xFF388E3C),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          // Doctor row
          Row(
            children: [
              _buildAvatar(event),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  event['title'].toString(),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
              Text(
                event['date'].toString(),
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────

  Widget _buildAvatar(Map<String, dynamic> event) {
    final initial = (event['title'] ?? '').toString().isNotEmpty
        ? (event['title'] ?? '').toString().substring(0, 1).toUpperCase()
        : 'D';

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFF5E6CA),
      ),
      child: ClipOval(
        child: (event['doctorImage'] != null &&
                event['doctorImage'].toString().isNotEmpty)
            ? Image.network(
                event['doctorImage'].toString(),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: Text(initial,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFC5A358))),
                ),
              )
            : Center(
                child: Text(initial,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFC5A358))),
              ),
      ),
    );
  }

  Widget _buildTag(String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  bool _isFailedStatus(String status) {
    final s = status.toLowerCase();
    return s.contains('failed') || s.contains('failure');
  }

  void _openStatusUpdate(BuildContext context, AIRecord record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AIStatusUpdateSheet(
        recordId: record.aiId,
        onStatusSelected: (status) {
          if (onStatusUpdate != null) {
            onStatusUpdate!(record, status);
          }
        },
      ),
    );
  }
}
