import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_countries.dart';
import '../../../../l10n/app_localizations.dart';

class CountryCityPicker extends StatefulWidget {
  /// [countryCode] is the ISO 3166-1 alpha-2 code (e.g. 'EG', 'FR') — what
  /// the backend expects, not the display name.
  final void Function(String countryCode, String city) onChanged;

  const CountryCityPicker({super.key, required this.onChanged});

  @override
  State<CountryCityPicker> createState() => _CountryCityPickerState();
}

/// Shared country-picker bottom sheet — reused by [CountryCityPicker] and
/// by the phone-number field's country-prefix chip.
Future<AppCountry?> pickCountrySheet(BuildContext context) {
  return showModalBottomSheet<AppCountry>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _CountryPickerSheet(),
  );
}

class _CountryCityPickerState extends State<CountryCityPicker> {
  AppCountry? _selectedCountry;
  String? _selectedCity;
  final _cityController = TextEditingController();

  List<String> get _cities =>
      _selectedCountry != null
          ? AppCountries.citiesFor(_selectedCountry!.name)
          : [];

  bool get _hasCityList => _cities.isNotEmpty;

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _notify() {
    if (_selectedCountry != null) {
      final city = _hasCityList ? (_selectedCity ?? '') : _cityController.text;
      widget.onChanged(_selectedCountry!.code, city);
    }
  }

  Future<void> _pickCountry(BuildContext context) async {
    final picked = await pickCountrySheet(context);
    if (picked != null && mounted) {
      setState(() {
        _selectedCountry = picked;
        _selectedCity = null;
        _cityController.clear();
      });
      _notify();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        // Country picker — search sheet (list is 250+ countries long)
        _PickerLabel(
          label: l.country,
          icon: Icons.language_rounded,
          iconColor: AppColors.primary,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _pickCountry(context),
            child: InputDecorator(
              decoration: const InputDecoration(),
              child: Row(
                children: [
                  Expanded(
                    child: _selectedCountry == null
                        ? Text(
                            l.countryHint,
                            style: const TextStyle(color: AppColors.textHint),
                          )
                        : Text(
                            '${_selectedCountry!.flag}  ${_selectedCountry!.displayName}',
                            textDirection: TextDirection.rtl,
                          ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // City — dropdown if list exists, free text otherwise
        _PickerLabel(
          label: l.city,
          icon: Icons.location_on_outlined,
          iconColor: AppColors.orange,
          child: _selectedCountry == null
              // Disabled placeholder
              ? TextFormField(
                  enabled: false,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: l.cityHint,
                  ),
                )
              : _hasCityList
                  ? DropdownButtonFormField<String>(
                      value: _selectedCity, // ignore: deprecated_member_use
                      isExpanded: true,
                      hint: Text(l.cityHintActive),
                      decoration: const InputDecoration(),
                      items: _cities
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text(c,
                                    textDirection: TextDirection.rtl),
                              ))
                          .toList(),
                      onChanged: (v) {
                        setState(() => _selectedCity = v);
                        _notify();
                      },
                    )
                  : TextFormField(
                      controller: _cityController,
                      textAlign: TextAlign.right,
                      decoration: InputDecoration(
                        hintText: l.cityHintActive,
                      ),
                      onChanged: (_) => _notify(),
                    ),
        ),
      ],
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  const _CountryPickerSheet();

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? AppCountries.all
        : AppCountries.all
            .where((c) =>
                c.name.toLowerCase().contains(q) ||
                c.nameEn.toLowerCase().contains(q) ||
                c.code.toLowerCase().contains(q))
            .toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                textAlign: TextAlign.start,
                decoration: InputDecoration(
                  hintText: l.search10,
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: AppColors.inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final c = filtered[i];
                  return ListTile(
                    leading: Text(c.flag, style: const TextStyle(fontSize: 22)),
                    title: Text(
                      c.displayName,
                      style: const TextStyle(fontSize: 14),
                      textAlign: TextAlign.start,
                    ),
                    onTap: () => Navigator.pop(context, c),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerLabel extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final Widget child;

  const _PickerLabel({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const Text(' *',
                style: TextStyle(color: AppColors.error, fontSize: 14)),
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}
