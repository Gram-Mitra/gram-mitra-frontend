import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/plant_model.dart';

class PlantHealthReportScreen extends StatelessWidget {
  final PlantHealthReport report;

  const PlantHealthReportScreen({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${report.cropName ?? 'Plant'} Health Report',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textCharcoal,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (report.imageUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  report.imageUrl!,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
            ],

            if (report.additionalPhotoRequired)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.camera_enhance, color: Colors.orange),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Image quality is insufficient for reliable assessment. Please capture a clearer, well-lit close-up photograph.',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),

            Row(
              children: [
                Expanded(
                  child: _InfoBadge(
                    label: 'Image Quality',
                    value: report.imageQuality.toUpperCase(),
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _InfoBadge(
                    label: 'Confidence',
                    value: report.confidence.toUpperCase(),
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            const Text(
              'Visible Symptoms (Observed Evidence)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (report.observedSymptoms.isEmpty)
              const Text('No abnormal visual symptoms observed.')
            else
              ...report.observedSymptoms.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.visibility_outlined, size: 18, color: AppColors.primaryGreen),
                      const SizedBox(width: 8),
                      Expanded(child: Text(s, style: const TextStyle(fontSize: 13.5))),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            const Text(
              'Possible Health Concerns (Not a Confirmed Diagnosis)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (report.possibleHealthConcerns.isEmpty)
              const Text('None identified from this photograph.')
            else
              ...report.possibleHealthConcerns.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline, size: 18, color: Colors.amber),
                      const SizedBox(width: 8),
                      Expanded(child: Text(c, style: const TextStyle(fontSize: 13.5))),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            const Text(
              'Lifecycle Comparison',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Status:', style: TextStyle(fontWeight: FontWeight.w600)),
                      Chip(
                        label: Text(
                          report.lifecycleComparison.replaceAll('_', ' '),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        backgroundColor: report.lifecycleComparison == 'ON_TRACK'
                            ? AppColors.primaryGreen.withOpacity(0.18)
                            : (report.lifecycleComparison == 'UNCERTAIN'
                                ? Colors.grey.withOpacity(0.2)
                                : Colors.amber.withOpacity(0.2)),
                      ),
                    ],
                  ),
                  if (report.expectedGrowthStage != null)
                    Text('Expected Stage: ${report.expectedGrowthStage}', style: const TextStyle(fontSize: 13)),
                  if (report.observedGrowthStage != null)
                    Text('Observed Stage: ${report.observedGrowthStage}', style: const TextStyle(fontSize: 13)),
                  if (report.comparisonReason != null) ...[
                    const SizedBox(height: 6),
                    Text(report.comparisonReason!, style: const TextStyle(fontSize: 12.5, color: Colors.grey)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),

            if (report.recommendations.isNotEmpty) ...[
              const Text(
                'Actionable Recommendations',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...report.recommendations.map(
                (rec) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(rec.action, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                          ),
                          Text(
                            rec.priority.toUpperCase(),
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
                          ),
                        ],
                      ),
                      if (rec.reason.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text('Reason: ${rec.reason}', style: const TextStyle(fontSize: 12.5)),
                      ],
                      Text('When: ${rec.whenToPerform}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      if (rec.whatToObserveNext.isNotEmpty)
                        Text('Observe next: ${rec.whatToObserveNext}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],

            if (report.nextMonitoringActivity != null) ...[
              const Text(
                'Next Monitoring Activity',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(report.nextMonitoringActivity!, style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 16),
            ],

            const Text(
              'Limitations',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              report.limitations,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.darkTextSecondary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _InfoBadge({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
