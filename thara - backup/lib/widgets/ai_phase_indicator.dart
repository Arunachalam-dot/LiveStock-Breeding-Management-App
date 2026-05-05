import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/farmer_models.dart';
import '../core/constants/app_colors.dart';

class AIPhaseIndicator extends StatelessWidget {
  final AIRecord aiRecord;
  final String? species; // Animal species for dynamic labeling

  const AIPhaseIndicator({
    super.key,
    required this.aiRecord,
    this.species,
  });

  // Get species-specific birth term
  String get _birthTerm {
    final speciesLower = (species ?? 'cow').toLowerCase();
    if (speciesLower.contains('goat')) {
      return 'Kidding';
    } else if (speciesLower.contains('sheep')) {
      return 'Lambing';
    } else if (speciesLower.contains('buffalo')) {
      return 'Calving';
    } else {
      return 'Calving'; // Default for cow and others
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = aiRecord.status.toLowerCase();
    final isSuccess = status == 'pregnant' || status == 'success';
    final isFailed = status == 'failed' || status == 'failure';

    // Don't show for failed AI
    if (isFailed) return const SizedBox.shrink();

    final bool isCompleted = aiRecord.endDate.isBefore(DateTime.now());

    // Show completion message only for successful pregnancies that reached calving
    if (isCompleted && isSuccess) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.green.shade200),
        ),
        width: double.infinity,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.green, size: 20),
            const SizedBox(width: 8),
            Text(
              '$_birthTerm date is completed',
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Calculate diagnosis date based on interval or default
    final diagnosisDate = aiRecord.diagnosisDate ??
        aiRecord.dateOfAI.add(Duration(days: aiRecord.diagnosisInterval ?? 60));

    final phases = [
      {
        'label': 'AI Date',
        'fromDate': aiRecord.dateOfAI,
        'toDate': null,
        'icon': Icons.vaccines_outlined,
      },
      {
        'label': 'Oestrus',
        'fromDate': aiRecord.oestrusFromDate ?? aiRecord.dateOfAI.add(const Duration(days: 18)),
        'toDate': aiRecord.oestrusToDate ?? aiRecord.oestrusEndDate,
        'icon': Icons.calendar_month_outlined,
      },
      {
        'label': 'Diagnosis',
        'fromDate': diagnosisDate,
        'toDate': null,
        'icon': Icons.medical_services_outlined,
      },
      {
        'label': _birthTerm,
        'fromDate': aiRecord.calvingFromDate ?? aiRecord.calvingStartDate,
        'toDate': aiRecord.calvingToDate ?? aiRecord.endDate,
        'icon': Icons.child_care_outlined,
      },
    ];

    // Determine phase statuses (completed/current/upcoming)
    final dAI = DateTime(aiRecord.dateOfAI.year, aiRecord.dateOfAI.month, aiRecord.dateOfAI.day);
    final dOestrusEnd = DateTime(aiRecord.oestrusEndDate.year, aiRecord.oestrusEndDate.month, aiRecord.oestrusEndDate.day);
    final dDiag = DateTime(diagnosisDate.year, diagnosisDate.month, diagnosisDate.day);
    final dCalvingStart = DateTime(
      (aiRecord.calvingFromDate ?? aiRecord.calvingStartDate).year,
      (aiRecord.calvingFromDate ?? aiRecord.calvingStartDate).month,
      (aiRecord.calvingFromDate ?? aiRecord.calvingStartDate).day,
    );

    // Phase statuses: 0=completed, 1=current, 2=upcoming
    List<int> phaseStatuses = [];
    int currentPhaseIndex = -1;

    // Phase 0: AI Date (always completed once AI is done)
    phaseStatuses.add(0);

    // Phase 1: Oestrus Cycle
    // If pregnancy confirmed successful, oestrus is completed (animal didn't return to heat)
    if (isSuccess || today.isAfter(dOestrusEnd)) {
      phaseStatuses.add(0); // Completed
    } else if (today.isAfter(dAI) || today.isAtSameMomentAs(dAI)) {
      phaseStatuses.add(1); // Current
      if (currentPhaseIndex == -1) currentPhaseIndex = 1;
    } else {
      phaseStatuses.add(2); // Upcoming
      if (currentPhaseIndex == -1) currentPhaseIndex = 1;
    }

    // Phase 2: Pregnancy Diagnosis
    if (isSuccess) {
      phaseStatuses.add(0); // Completed (diagnosis confirmed success)
    } else if (today.isAfter(dDiag) || today.isAtSameMomentAs(dDiag)) {
      phaseStatuses.add(1); // Current (diagnosis date reached)
      if (currentPhaseIndex == -1) currentPhaseIndex = 2;
    } else {
      phaseStatuses.add(2); // Upcoming
    }

    // Phase 3: Calving Period
    if (isSuccess && (today.isAfter(dCalvingStart) || today.isAtSameMomentAs(dCalvingStart))) {
      phaseStatuses.add(1); // Current (in calving window)
      if (currentPhaseIndex == -1) currentPhaseIndex = 3;
    } else if (isSuccess) {
      phaseStatuses.add(2); // Upcoming (confirmed pregnant, waiting for calving)
    } else {
      phaseStatuses.add(2); // Upcoming (not confirmed yet)
    }

    // If no current phase detected, default to first non-completed
    if (currentPhaseIndex == -1) {
      currentPhaseIndex = phaseStatuses.indexWhere((s) => s != 0);
      if (currentPhaseIndex == -1) currentPhaseIndex = 0;
    }

    // Calculate days remaining to next phase
    String? countdownText;
    if (currentPhaseIndex == 1) {
      final daysToOestrusEnd = dOestrusEnd.difference(today).inDays;
      if (daysToOestrusEnd > 0) {
        countdownText = '$daysToOestrusEnd day${daysToOestrusEnd > 1 ? 's' : ''} to oestrus end';
      }
    } else if (currentPhaseIndex == 2 && !isSuccess) {
      final daysToDiagnosis = dDiag.difference(today).inDays;
      if (daysToDiagnosis > 0) {
        countdownText = '$daysToDiagnosis day${daysToDiagnosis > 1 ? 's' : ''} until diagnosis';
      } else {
        countdownText = 'Diagnosis date reached';
      }
    } else if (currentPhaseIndex == 3 && isSuccess) {
      final daysToCalving = dCalvingStart.difference(today).inDays;
      if (daysToCalving > 0) {
        countdownText = '$daysToCalving day${daysToCalving > 1 ? 's' : ''} to ${_birthTerm.toLowerCase()} period';
      } else {
        countdownText = 'In ${_birthTerm.toLowerCase()} period';
      }
    }

    return Column(
      children: [
        // Phase Labels with status-based colors
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(phases.length, (index) {
            final phase = phases[index];
            final phaseStatus = phaseStatuses[index];
            final isCompleted = phaseStatus == 0;
            final isCurrent = phaseStatus == 1;
            final isUpcoming = phaseStatus == 2;

            Color bgColor;
            Color textColor;
            if (isCompleted) {
              bgColor = const Color(0xFFE8F5E9); // Light green
              textColor = const Color(0xFF2E7D32); // Dark green
            } else if (isCurrent) {
              bgColor = AppColors.primary;
              textColor = Colors.white;
            } else {
              bgColor = Colors.grey.shade100;
              textColor = Colors.grey.shade600;
            }

            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isCurrent
                        ? AppColors.primary
                        : isCompleted
                            ? const Color(0xFF66BB6A)
                            : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      phase['icon'] as IconData,
                      size: 18,
                      color: textColor,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      phase['label'] as String,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),
<<<<<<< HEAD
        // Timeline bar with phase-aware progress
        SizedBox(
          height: 24,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final totalWidth = constraints.maxWidth;
              final totalPhases = phases.length;

              // Calculate progress that respects both phase completion and time
              double progressFraction = 0.0;

              // Find last completed phase index
              int lastCompletedIdx = -1;
              for (int i = totalPhases - 1; i >= 0; i--) {
                if (phaseStatuses[i] == 0) {
                  lastCompletedIdx = i;
                  break;
                }
              }

              if (lastCompletedIdx >= 0) {
                // Base progress: position of last completed phase
                final baseProgress = lastCompletedIdx / (totalPhases - 1);

                if (lastCompletedIdx < totalPhases - 1) {
                  // Interpolate between last completed phase and next phase
                  final completedDate = phases[lastCompletedIdx]['fromDate'] as DateTime;
                  final nextDate = phases[lastCompletedIdx + 1]['fromDate'] as DateTime;
                  final dCompleted = DateTime(completedDate.year, completedDate.month, completedDate.day);
                  final dNext = DateTime(nextDate.year, nextDate.month, nextDate.day);
                  final segmentDays = dNext.difference(dCompleted).inDays;
                  final daysPastCompleted = today.difference(dCompleted).inDays;

                  if (segmentDays > 0 && daysPastCompleted > 0) {
                    final segmentProgress = (daysPastCompleted / segmentDays).clamp(0.0, 1.0);
                    final segmentWidth = 1.0 / (totalPhases - 1);
                    progressFraction = baseProgress + segmentWidth * segmentProgress;
                  } else {
                    progressFraction = baseProgress;
                  }
                } else {
                  progressFraction = 1.0;
                }
              } else {
                // No completed phases — use pure time-based
                final aiDate = DateTime(aiRecord.dateOfAI.year, aiRecord.dateOfAI.month, aiRecord.dateOfAI.day);
                final calvingEnd = DateTime(aiRecord.endDate.year, aiRecord.endDate.month, aiRecord.endDate.day);
                final totalDays = calvingEnd.difference(aiDate).inDays;
                if (totalDays > 0) {
                  progressFraction = (today.difference(aiDate).inDays / totalDays).clamp(0.0, 1.0);
                }
              }

              return Stack(
                alignment: Alignment.center,
                children: [
                  // Background bar (full width, gray)
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  // Progress bar (green, phase-aware)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      height: 4,
                      width: totalWidth * progressFraction.clamp(0.0, 1.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF66BB6A),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  // Phase dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(phases.length, (index) {
                      final phaseStatus = phaseStatuses[index];
                      final isCompleted = phaseStatus == 0;
                      final isCurrent = phaseStatus == 1;

                      Color dotColor;
                      if (isCompleted) {
                        dotColor = const Color(0xFF66BB6A);
                      } else if (isCurrent) {
                        dotColor = AppColors.primary;
                      } else {
                        dotColor = Colors.grey.shade400;
                      }

                      return Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            if (isCurrent)
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.4),
                                blurRadius: 6,
                                spreadRadius: 2,
                              ),
                          ],
                        ),
                        child: isCompleted
                            ? const Icon(Icons.check, size: 9, color: Colors.white)
                            : null,
                      );
                    }),
                  ),
                ],
              );
            },
=======
        // Timeline bar with continuous time-based progress
        SizedBox(
          height: 24,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background bar (full width, gray)
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              // Continuous progress bar (fills based on actual time passed)
              FractionallySizedBox(
                widthFactor: () {
                  // Calculate actual time-based progress
                  final aiDate = DateTime(aiRecord.dateOfAI.year, aiRecord.dateOfAI.month, aiRecord.dateOfAI.day);
                  final calvingEnd = DateTime(aiRecord.endDate.year, aiRecord.endDate.month, aiRecord.endDate.day);
                  final totalDays = calvingEnd.difference(aiDate).inDays;

                  if (totalDays <= 0) return 0.0;

                  final daysPassed = today.difference(aiDate).inDays;
                  final progress = (daysPassed / totalDays).clamp(0.0, 1.0);

                  return progress;
                }(),
                alignment: Alignment.centerLeft,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF66BB6A), // Green
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              // Phase dots
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(phases.length, (index) {
                  final phaseStatus = phaseStatuses[index];
                  final isCompleted = phaseStatus == 0;
                  final isCurrent = phaseStatus == 1;

                  Color dotColor;
                  if (isCompleted) {
                    dotColor = const Color(0xFF66BB6A); // Green
                  } else if (isCurrent) {
                    dotColor = AppColors.primary; // Blue
                  } else {
                    dotColor = Colors.grey.shade400; // Gray
                  }

                  return Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [
                        if (isCurrent)
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 6,
                            spreadRadius: 2,
                          ),
                      ],
                    ),
                    child: isCompleted
                        ? const Icon(Icons.check, size: 9, color: Colors.white)
                        : null,
                  );
                }),
              ),
            ],
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
          ),
        ),
        const SizedBox(height: 10),
        // Dates
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(phases.length, (index) {
            final fromDate = phases[index]['fromDate'] as DateTime;
            final toDate = phases[index]['toDate'] as DateTime?;
            final phaseStatus = phaseStatuses[index];

            String dateText = DateFormat('MMM d').format(fromDate);
            if (toDate != null) {
              if (fromDate.month == toDate.month) {
                dateText += ' - ${toDate.day}';
              } else {
                dateText += ' - ${DateFormat('MMM d').format(toDate)}';
              }
            }

            Color dateColor = phaseStatus == 0
<<<<<<< HEAD
                ? const Color(0xFF2E7D32)
                : phaseStatus == 1
                    ? AppColors.primary
                    : Colors.grey.shade600;
=======
                ? const Color(0xFF2E7D32) // Green for completed
                : phaseStatus == 1
                    ? AppColors.primary // Blue for current
                    : Colors.grey.shade600; // Gray for upcoming
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d

            return Expanded(
              child: Column(
                children: [
                  Text(
                    dateText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: dateColor,
                    ),
                  ),
                  Text(
                    DateFormat('yyyy').format(fromDate),
                    style: TextStyle(fontSize: 8, color: Colors.grey.shade500),
                  ),
                ],
              ),
            );
          }),
        ),
        // Countdown text
        if (countdownText != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.schedule, size: 14, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  countdownText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}


