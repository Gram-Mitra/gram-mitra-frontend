import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/plant_model.dart';
import '../../services/plant_service.dart';
import 'plant_calendar_screen.dart';

class PlantRegistrationScreen extends StatefulWidget {
  const PlantRegistrationScreen({super.key});

  @override
  State<PlantRegistrationScreen> createState() => _PlantRegistrationScreenState();
}

class _PlantRegistrationScreenState extends State<PlantRegistrationScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _varietyController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  Timer? _debounce;
  bool _isSearching = false;
  bool _isSubmitting = false;
  String? _searchError;
  List<PlantSearchResult> _searchResults = [];
  PlantSearchResult? _selectedPlant;

  DateTime _sowingDate = DateTime.now();
  String _growingMethod = 'Pot';
  String _locationType = 'Outdoor';
  String _sunlightExposure = 'Full Sun (6+ hrs)';
  String _wateringFrequency = 'Daily';

  final List<String> _suggestions = ['Coriander', 'Tomato', 'Rice', 'Wheat', 'Mango', 'Basil'];
  final List<String> _growingMethods = ['Pot', 'Grow Bag', 'Container'];
  final List<String> _locationTypes = ['Indoor', 'Balcony', 'Outdoor'];
  final List<String> _sunlightOptions = [
    'Full Sun (6+ hrs)',
    'Partial Sun (3-6 hrs)',
    'Shade / Indirect Light',
  ];
  final List<String> _wateringOptions = [
    'Daily',
    'Every 2 Days',
    'Twice a Week',
    'Weekly',
  ];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _varietyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      setState(() {
        _searchResults = [];
        _searchError = null;
        _isSearching = false;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 450), () {
      _performSearch(trimmed);
    });
  }

  Future<void> _performSearch(String query) async {
    setState(() {
      _isSearching = true;
      _searchError = null;
    });
    try {
      final results = await PlantService.searchPlants(query);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _searchError = e.toString().replaceFirst('Exception: ', '');
          _searchResults = [];
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _pickSowingDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _sowingDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() => _sowingDate = picked);
    }
  }

  Future<void> _submitRegistration() async {
    if (_selectedPlant == null) return;
    setState(() => _isSubmitting = true);

    try {
      final formattedDate =
          '${_sowingDate.year}-${_sowingDate.month.toString().padLeft(2, '0')}-${_sowingDate.day.toString().padLeft(2, '0')}';

      final saved = await PlantService.registerPlant(
        cropName: _selectedPlant!.displayName,
        scientificName: _selectedPlant!.scientificName,
        botanicalSource: _selectedPlant!.source,
        botanicalExternalId: _selectedPlant!.id.toString(),
        variety: _varietyController.text,
        sowingDate: formattedDate,
        growingMethod: _growingMethod,
        locationType: _locationType,
        sunlightExposure: _sunlightExposure,
        wateringFrequency: _wateringFrequency,
        notes: _notesController.text,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            saved.lifecycleNotice ??
                'Plant registered! Smart lifecycle monitoring is not yet supported for this plant.',
          ),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
      if (saved.lifecycleSupported) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PlantCalendarScreen(
              plantId: saved.id,
              cropName: saved.cropName,
            ),
          ),
        );
      } else {
        Navigator.pop(context, saved);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Register Plant',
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
            Text(
              'Search your plant',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTextPrimary : AppColors.textCharcoal,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'e.g. Coriander, Solanum lycopersicum...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: isDark ? AppColors.darkCard : Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _suggestions.map((s) {
                return ActionChip(
                  label: Text(s, style: const TextStyle(fontSize: 12)),
                  onPressed: () {
                    _searchController.text = s;
                    _performSearch(s);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            if (_isSearching)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator(color: AppColors.primaryGreen)),
              )
            else if (_searchError != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.wifi_off, color: Colors.redAccent),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_searchError!, style: const TextStyle(fontSize: 13))),
                  ],
                ),
              )
            else if (_searchController.text.trim().length >= 2 && _searchResults.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No matching plants found for "${_searchController.text.trim()}".',
                  style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.textMuted),
                ),
              )
            else if (_searchResults.isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxHeight: 240),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.borderSubtle),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _searchResults.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = _searchResults[index];
                    return ListTile(
                      leading: item.imageUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item.imageUrl!,
                                width: 42,
                                height: 42,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(Icons.eco, color: AppColors.primaryGreen),
                              ),
                            )
                          : const Icon(Icons.eco, color: AppColors.primaryGreen),
                      title: Text(item.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '${item.scientificName} • ID: ${item.id}',
                        style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                      ),
                      onTap: () {
                        setState(() {
                          _selectedPlant = item;
                          _searchResults = [];
                        });
                      },
                    );
                  },
                ),
              ),

            if (_selectedPlant != null) ...[
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.primaryGreen.withOpacity(0.15) : AppColors.lightMint,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primaryGreen.withOpacity(0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected: ${_selectedPlant!.displayName}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text('Scientific Name: ${_selectedPlant!.scientificName}', style: const TextStyle(fontSize: 12.5)),
                    Text('Source: ${_selectedPlant!.source.toUpperCase()} • ID: ${_selectedPlant!.id}', style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 6),
                    const Text(
                      'Note: Smart lifecycle monitoring is not yet supported for all botanical species.',
                      style: TextStyle(fontSize: 11.5, color: Colors.deepOrange),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _varietyController,
                decoration: InputDecoration(
                  labelText: 'Variety (Optional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.borderSubtle),
                ),
                title: const Text('Sowing Date', style: TextStyle(fontSize: 13)),
                subtitle: Text('${_sowingDate.day}/${_sowingDate.month}/${_sowingDate.year}'),
                trailing: const Icon(Icons.calendar_today, size: 18),
                onTap: _pickSowingDate,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _growingMethod,
                decoration: InputDecoration(
                  labelText: 'Growing Method',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: _growingMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                onChanged: (v) => setState(() => _growingMethod = v ?? 'Pot'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _locationType,
                decoration: InputDecoration(
                  labelText: 'Location',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: _locationTypes.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
                onChanged: (v) => setState(() => _locationType = v ?? 'Outdoor'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _sunlightExposure,
                decoration: InputDecoration(
                  labelText: 'Sunlight Exposure',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: _sunlightOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _sunlightExposure = v ?? _sunlightOptions.first),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _wateringFrequency,
                decoration: InputDecoration(
                  labelText: 'Watering Frequency',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: _wateringOptions.map((w) => DropdownMenuItem(value: w, child: Text(w))).toList(),
                onChanged: (v) => setState(() => _wateringFrequency = v ?? 'Daily'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Notes (Optional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitRegistration,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Save Plant Registration', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
