import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/plant_model.dart';
import '../../services/plant_service.dart';
import 'plant_camera_screen.dart';
import 'plant_health_report_screen.dart';

class PlantCalendarScreen extends StatefulWidget {
  final String plantId;
  final String cropName;

  const PlantCalendarScreen({
    super.key,
    required this.plantId,
    required this.cropName,
  });

  @override
  State<PlantCalendarScreen> createState() => _PlantCalendarScreenState();
}

class _PlantCalendarScreenState extends State<PlantCalendarScreen> {
  PlantCalendarData? _calendar;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCalendar();
  }

  Future<void> _loadCalendar() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await PlantService.getPlantCalendar(widget.plantId);
      if (mounted) {
        setState(() {
          _calendar = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  void _openDayDetails(CalendarDayEntry entry) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Day ${entry.cropDay} • ${entry.date}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Chip(
                      label: Text(entry.status.toUpperCase(), style: const TextStyle(fontSize: 11)),
                      backgroundColor: entry.status == 'today'
                          ? AppColors.primaryGreen.withOpacity(0.2)
                          : (entry.status == 'completed'
                              ? Colors.grey.withOpacity(0.2)
                              : Colors.amber.withOpacity(0.2)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Stage: ${entry.growthStage}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryGreen,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 10),
                const Text('Expected Growth', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                Text(entry.expectedDevelopment, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 12),
                const Text('Monitoring Instructions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                Text(entry.monitoringInstructions, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 12),
                const Text('Recommended Activities', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                ...entry.activities.map(
                  (act) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          entry.status == 'completed' ? Icons.check_circle : Icons.radio_button_unchecked,
                          size: 16,
                          color: AppColors.primaryGreen,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(act, style: const TextStyle(fontSize: 13))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (entry.observations.isNotEmpty) ...[
                  const Text('Uploaded Photographs', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 110,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: entry.observations.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final obs = entry.observations[idx];
                        return GestureDetector(
                          onTap: () async {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Analyzing photograph with Gemini Vision...')),
                            );
                            try {
                              final report = await PlantService.analyzePlant(
                                widget.plantId,
                                observationId: obs.id,
                              );
                              if (!mounted) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PlantHealthReportScreen(report: report),
                                ),
                              );
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(e.toString().replaceFirst('Exception: ', '')),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                              }
                            }
                          },
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: obs.imageUrl != null
                                    ? Image.network(obs.imageUrl!, width: 110, height: 110, fit: BoxFit.cover)
                                    : Container(
                                        width: 110,
                                        height: 110,
                                        color: Colors.grey.shade300,
                                        child: const Icon(Icons.image),
                                      ),
                              ),
                              Positioned(
                                bottom: 4,
                                right: 4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.black87,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Analyze',
                                    style: TextStyle(color: Colors.white, fontSize: 10),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  'Source: ${entry.sourceReference}',
                  style: TextStyle(
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.cropName} Calendar',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textCharcoal,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                        const SizedBox(height: 12),
                        Text(_errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _loadCalendar, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : _calendar == null || !_calendar!.supported
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _calendar?.message ??
                              'Smart lifecycle monitoring is not yet supported for this plant.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.all(20),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              // Current Crop Day & Stage Card
                              Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [AppColors.weatherTop, AppColors.weatherBottom],
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'DAY ${_calendar!.cropAgeDays} OF ${_calendar!.totalCycleDays}',
                                      style: const TextStyle(
                                        color: Color(0xFFC8E6C9),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _calendar!.currentStageName ?? 'Active Growth',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (_calendar!.currentStageDescription != null) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        _calendar!.currentStageDescription!,
                                        style: const TextStyle(color: Color(0xFFE8F5E9), fontSize: 13),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => PlantCameraScreen(
                                          plantId: widget.plantId,
                                          cropName: widget.cropName,
                                        ),
                                      ),
                                    );
                                    if (result != null) {
                                      _loadCalendar();
                                    }
                                  },
                                  icon: const Icon(Icons.camera_alt),
                                  label: const Text("Capture Today's Plant"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryGreen,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (_calendar!.upcomingMilestones.isNotEmpty) ...[
                                const Text(
                                  'Upcoming Milestones',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 10),
                                ..._calendar!.upcomingMilestones.map(
                                  (m) => Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: isDark ? AppColors.darkCard : Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.flag_outlined, color: AppColors.primaryGreen, size: 20),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${m.growthStage} (Days ${m.startDay}-${m.endDay})',
                                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                                              ),
                                              Text(
                                                m.expectedDevelopment,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: isDark ? AppColors.darkTextSecondary : AppColors.textMuted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                              const Text(
                                'Daily Crop Calendar (Tap any day)',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),
                            ]),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final entry = _calendar!.entries[index];
                                final isToday = entry.status == 'today';
                                final isCompleted = entry.status == 'completed';

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    onTap: () => _openDayDetails(entry),
                                    tileColor: isToday
                                        ? AppColors.primaryGreen.withOpacity(0.12)
                                        : (isDark ? AppColors.darkCard : Colors.white),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                        color: isToday
                                            ? AppColors.primaryGreen
                                            : (isDark ? AppColors.darkBorder : AppColors.borderSubtle),
                                      ),
                                    ),
                                    leading: entry.photographed && entry.observations.first.imageUrl != null
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: Image.network(
                                              entry.observations.first.imageUrl!,
                                              width: 36,
                                              height: 36,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(Icons.photo, color: AppColors.primaryGreen),
                                            ),
                                          )
                                        : CircleAvatar(
                                            radius: 18,
                                            backgroundColor: isCompleted
                                                ? AppColors.primaryGreen
                                                : (isToday ? Colors.amber : Colors.grey.shade300),
                                            child: Text(
                                              'D${entry.cropDay}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: isCompleted ? Colors.white : Colors.black87,
                                              ),
                                            ),
                                          ),
                                    title: Text(
                                      '${entry.growthStage} • ${entry.date}',
                                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                                    ),
                                    subtitle: Text(
                                      entry.activities.isNotEmpty ? entry.activities.first : entry.expectedDevelopment,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    trailing: Icon(
                                      isCompleted ? Icons.check_circle : Icons.chevron_right,
                                      color: isCompleted ? AppColors.primaryGreen : Colors.grey,
                                    ),
                                  ),
                                );
                              },
                              childCount: _calendar!.entries.length,
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }
}
