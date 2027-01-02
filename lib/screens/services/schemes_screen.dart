import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_translations.dart';
import '../../models/scheme.dart';
import '../../providers/app_state_provider.dart';
import '../../services/scheme_service.dart';

class SchemesScreen extends StatefulWidget {
  const SchemesScreen({super.key});

  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Scheme> _schemes = [];
  bool _isLoading = true;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedState = 'All';
  String _selectedCategory = 'All';
  String _selectedGender = 'All';
  bool _onlyBpl = false;
  bool _onlyDisability = false;

  @override
  void initState() {
    super.initState();
    _loadSchemes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSchemes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await SchemeService.getSchemes();
      if (mounted) {
        setState(() {
          _schemes = data;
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

  List<String> get _availableStates {
    final states = _schemes
        .map((s) => s.state?.trim())
        .where((s) => s != null && s.isNotEmpty)
        .cast<String>()
        .toSet()
        .toList()
      ..sort();
    return ['All', ...states];
  }

  List<String> get _availableCategories {
    final cats = <String>{};
    for (final s in _schemes) {
      if (s.category != null && s.category!.trim().isNotEmpty) {
        for (final part in s.category!.split(',')) {
          final trimmed = part.trim();
          if (trimmed.isNotEmpty) cats.add(trimmed);
        }
      }
    }
    final sorted = cats.toList()..sort();
    return ['All', ...sorted];
  }

  int get _activeFilterCount {
    int count = 0;
    if (_selectedState != 'All') count++;
    if (_selectedCategory != 'All') count++;
    if (_selectedGender != 'All') count++;
    if (_onlyBpl) count++;
    if (_onlyDisability) count++;
    return count;
  }

  List<Scheme> get _filteredSchemes {
    final q = _searchQuery.trim().toLowerCase();
    return _schemes.where((s) {
      if (q.isNotEmpty) {
        final matchesSearch = s.title.toLowerCase().contains(q) ||
            s.description.toLowerCase().contains(q) ||
            (s.benefits?.toLowerCase().contains(q) ?? false) ||
            (s.eligibility?.toLowerCase().contains(q) ?? false) ||
            (s.category?.toLowerCase().contains(q) ?? false) ||
            (s.state?.toLowerCase().contains(q) ?? false);
        if (!matchesSearch) return false;
      }

      if (_selectedState != 'All') {
        if ((s.state ?? '').trim() != _selectedState) return false;
      }

      if (_selectedCategory != 'All') {
        final cat = (s.category ?? '').toLowerCase();
        if (!cat.contains(_selectedCategory.toLowerCase())) return false;
      }

      if (_selectedGender != 'All') {
        final g = (s.gender ?? 'all').toLowerCase();
        if (g != 'all' && g != _selectedGender.toLowerCase()) return false;
      }

      if (_onlyBpl && !s.isBpl) return false;
      if (_onlyDisability && !s.isDisability) return false;

      return true;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedState = 'All';
      _selectedCategory = 'All';
      _selectedGender = 'All';
      _onlyBpl = false;
      _onlyDisability = false;
    });
  }

  void _openFilterSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String tempState = _selectedState;
    String tempCategory = _selectedCategory;
    String tempGender = _selectedGender;
    bool tempBpl = _onlyBpl;
    bool tempDisability = _onlyDisability;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter Schemes',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.textCharcoal,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              tempState = 'All';
                              tempCategory = 'All';
                              tempGender = 'All';
                              tempBpl = false;
                              tempDisability = false;
                            });
                          },
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('State / UT', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _availableStates.contains(tempState) ? tempState : 'All',
                      isExpanded: true,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      items: _availableStates
                          .map((st) => DropdownMenuItem(value: st, child: Text(st, overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (val) => setModalState(() => tempState = val ?? 'All'),
                    ),
                    const SizedBox(height: 14),
                    const Text('Category', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _availableCategories.contains(tempCategory) ? tempCategory : 'All',
                      isExpanded: true,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      items: _availableCategories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (val) => setModalState(() => tempCategory = val ?? 'All'),
                    ),
                    const SizedBox(height: 14),
                    const Text('Gender Eligibility', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: ['All', 'Female', 'Male'].map((g) {
                        final selected = tempGender == g;
                        return ChoiceChip(
                          label: Text(g),
                          selected: selected,
                          selectedColor: AppColors.primaryGreen.withOpacity(0.2),
                          onSelected: (_) => setModalState(() => tempGender = g),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('BPL (Below Poverty Line) Only', style: TextStyle(fontSize: 14)),
                      value: tempBpl,
                      activeColor: AppColors.primaryGreen,
                      onChanged: (v) => setModalState(() => tempBpl = v ?? false),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Disability Support', style: TextStyle(fontSize: 14)),
                      value: tempDisability,
                      activeColor: AppColors.primaryGreen,
                      onChanged: (v) => setModalState(() => tempDisability = v ?? false),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedState = tempState;
                            _selectedCategory = tempCategory;
                            _selectedGender = tempGender;
                            _onlyBpl = tempBpl;
                            _onlyDisability = tempDisability;
                          });
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Apply Filters', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _cleanText(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    var text = raw;

    for (var i = 0; i < 2; i++) {
      text = text
          .replaceAll('&amp;', '&')
          .replaceAll('&gt;', '>')
          .replaceAll('&lt;', '<')
          .replaceAll('&quot;', '"')
          .replaceAll('&#39;', "'")
          .replaceAll('&apos;', "'")
          .replaceAll('&nbsp;', ' ');
    }

    text = text
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</(p|div|li|tr)>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '');

    text = text
        .replaceAll('**', '')
        .replaceAll(RegExp(r'^\s*>\s*', multiLine: true), '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n');

    return text.trim();
  }

  Future<void> _openApplyUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = Provider.of<AppStateProvider>(context).currentLanguage;
    final filtered = _filteredSchemes;
    final filterCount = _activeFilterCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppTranslations.text(lang, 'gov_schemes'),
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
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isDark ? AppColors.darkTextSecondary : AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadSchemes,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    // Search Bar + Filter Button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (val) => setState(() => _searchQuery = val),
                              decoration: InputDecoration(
                                hintText: 'Search schemes, crops, benefits...',
                                prefixIcon: const Icon(Icons.search, size: 20),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.close, size: 18),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _searchQuery = '');
                                        },
                                      )
                                    : null,
                                filled: true,
                                fillColor: isDark ? AppColors.darkCard : Colors.white,
                                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: _openFilterSheet,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: filterCount > 0
                                    ? AppColors.primaryGreen
                                    : (isDark ? AppColors.darkCard : Colors.white),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: filterCount > 0
                                      ? AppColors.primaryGreen
                                      : (isDark ? AppColors.darkBorder : AppColors.borderSubtle),
                                ),
                              ),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    Icons.tune,
                                    size: 22,
                                    color: filterCount > 0
                                        ? Colors.white
                                        : (isDark ? AppColors.darkTextPrimary : AppColors.textCharcoal),
                                  ),
                                  if (filterCount > 0)
                                    Positioned(
                                      right: -6,
                                      top: -6,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: AppColors.sunYellow,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          '$filterCount',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Result count
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Showing ${filtered.length} of ${_schemes.length} schemes',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.textMuted,
                            ),
                          ),
                          if (filterCount > 0 || _searchQuery.isNotEmpty)
                            GestureDetector(
                              onTap: _clearFilters,
                              child: const Text(
                                'Clear all',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryGreen,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 48,
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.textMuted,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'No schemes match your search or filters.',
                                    style: TextStyle(
                                      color: isDark ? AppColors.darkTextSecondary : AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  OutlinedButton(
                                    onPressed: _clearFilters,
                                    child: const Text('Clear Filters'),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 16),
                              itemBuilder: (context, index) {
                                final scheme = filtered[index];
                                final cleanBenefits = _cleanText(scheme.benefits);
                                final cleanEligibility = _cleanText(scheme.eligibility);
                                final cleanDescription = _cleanText(scheme.description);
                                final applyUrl = scheme.officialUrl?.trim();

                                return Container(
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.darkCard : Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.borderSubtle),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: isDark ? AppColors.primaryGreen.withOpacity(0.2) : AppColors.lightMint,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                scheme.category ?? 'Welfare',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: isDark ? const Color(0xFF81C784) : AppColors.primaryGreen,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(Icons.verified_outlined, size: 18, color: isDark ? const Color(0xFF81C784) : AppColors.primaryGreen),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        scheme.title,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? AppColors.darkTextPrimary : AppColors.textCharcoal,
                                        ),
                                      ),
                                      if (cleanDescription.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          cleanDescription,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: isDark ? AppColors.darkTextSecondary : AppColors.textMuted,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                      if (cleanBenefits.isNotEmpty) ...[
                                        const SizedBox(height: 12),
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: isDark ? AppColors.darkSurface : const Color(0xFFF9FBF8),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.borderSubtle),
                                          ),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Icon(Icons.monetization_on_outlined, size: 16, color: isDark ? const Color(0xFF81C784) : AppColors.primaryGreen),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  'Benefits: $cleanBenefits',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: isDark ? AppColors.darkTextPrimary : AppColors.textCharcoal,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                      if (cleanEligibility.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          'Eligibility: $cleanEligibility',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isDark ? AppColors.darkTextSecondary : AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                      if (applyUrl != null && applyUrl.isNotEmpty) ...[
                                        const SizedBox(height: 12),
                                        SizedBox(
                                          width: double.infinity,
                                          child: OutlinedButton.icon(
                                            onPressed: () => _openApplyUrl(applyUrl),
                                            icon: const Icon(Icons.open_in_new, size: 16),
                                            label: const Text('Apply / Official Portal'),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: isDark ? const Color(0xFF81C784) : AppColors.primaryGreen,
                                              side: BorderSide(
                                                color: isDark ? const Color(0xFF81C784) : AppColors.primaryGreen,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
