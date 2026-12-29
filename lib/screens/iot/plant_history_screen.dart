import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/plant_model.dart';
import '../../services/plant_service.dart';
import 'plant_health_report_screen.dart';

class PlantHistoryScreen extends StatefulWidget {
  final String plantId;
  final String cropName;

  const PlantHistoryScreen({
    super.key,
    required this.plantId,
    required this.cropName,
  });

  @override
  State<PlantHistoryScreen> createState() => _PlantHistoryScreenState();
}

class _PlantHistoryScreenState extends State<PlantHistoryScreen> {
  PlantHistoryData? _history;
  bool _isLoading = true;
  String? _error;
  bool _compareMode = false;
  final List<PlantHistoryEntry> _selectedForCompare = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await PlantService.getPlantHistory(widget.plantId);
      if (mounted) {
        setState(() {
          _history = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  void _toggleCompareSelection(PlantHistoryEntry entry) {
    setState(() {
      if (_selectedForCompare.contains(entry)) {
        _selectedForCompare.remove(entry);
      } else if (_selectedForCompare.length < 2) {
        _selectedForCompare.add(entry);
      } else {
        _selectedForCompare.removeAt(0);
        _selectedForCompare.add(entry);
      }
    });
  }

  void _showComparisonDialog() {
    if (_selectedForCompare.length != 2) return;
    final first = _selectedForCompare[0];
    final second = _selectedForCompare[1];

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Growth Comparison',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _CompareColumn(entry: first)),
                    const SizedBox(width: 10),
                    Expanded(child: _CompareColumn(entry: second)),
                  ],
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.cropName} History',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textCharcoal,
          ),
        ),
        actions: [
          if ((_history?.timeline.length ?? 0) >= 2)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _compareMode = !_compareMode;
                  _selectedForCompare.clear();
                });
              },
              icon: Icon(_compareMode ? Icons.close : Icons.compare, size: 18),
              label: Text(_compareMode ? 'Cancel' : 'Compare'),
            ),
        ],
      ),
      floatingActionButton: _compareMode && _selectedForCompare.length == 2
          ? FloatingActionButton.extended(
              onPressed: _showComparisonDialog,
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.compare_arrows),
              label: const Text('Compare Selected (2)'),
            )
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(onPressed: _loadHistory, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : (_history == null || _history!.timeline.isEmpty)
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No observations recorded yet. Capture daily photos from the Calendar or Plant Monitor.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: _history!.timeline.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final entry = _history!.timeline[index];
                        final isSelected = _selectedForCompare.contains(entry);

                        return GestureDetector(
                          onTap: _compareMode
                              ? () => _toggleCompareSelection(entry)
                              : () {
                                  if (entry.aiReport != null) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => PlantHealthReportScreen(report: entry.aiReport!),
                                      ),
                                    );
                                  }
                                },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryGreen.withOpacity(0.12)
                                  : (isDark ? AppColors.darkCard : Colors.white),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryGreen
                                    : (isDark ? AppColors.darkBorder : AppColors.borderSubtle),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: entry.imageUrl != null
                                      ? Image.network(
                                          entry.imageUrl!,
                                          width: 72,
                                          height: 72,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          width: 72,
                                          height: 72,
                                          color: Colors.grey.shade300,
                                          child: const Icon(Icons.image),
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Day ${entry.cropAgeDays} • ${entry.observationDate}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                      if (entry.notes != null && entry.notes!.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text('Note: ${entry.notes}', style: const TextStyle(fontSize: 12)),
                                      ],
                                      const SizedBox(height: 4),
                                      Text(
                                        entry.aiReport != null
                                            ? 'AI: ${entry.aiReport!.lifecycleComparison.replaceAll('_', ' ')} (${entry.aiReport!.imageQuality})'
                                            : 'Not analyzed yet',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: entry.aiReport != null ? AppColors.primaryGreen : Colors.grey,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_compareMode)
                                  Icon(
                                    isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                                    color: AppColors.primaryGreen,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}

class _CompareColumn extends StatelessWidget {
  final PlantHistoryEntry entry;

  const _CompareColumn({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Day ${entry.cropAgeDays}\n${entry.observationDate}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: entry.imageUrl != null
              ? Image.network(entry.imageUrl!, height: 120, width: double.infinity, fit: BoxFit.cover)
              : Container(height: 120, color: Colors.grey.shade300, child: const Icon(Icons.image)),
        ),
        const SizedBox(height: 6),
        if (entry.aiReport != null) ...[
          Text(
            'Status: ${entry.aiReport!.lifecycleComparison}',
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
          Text(
            'Stage: ${entry.aiReport!.observedGrowthStage ?? 'N/A'}',
            style: const TextStyle(fontSize: 11),
          ),
          Text(
            'Quality: ${entry.aiReport!.imageQuality}',
            style: const TextStyle(fontSize: 11),
          ),
        ] else
          const Text('No AI report', style: TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
