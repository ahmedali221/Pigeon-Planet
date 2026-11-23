import 'dart:convert';

import 'package:country_state_picker/models/country.dart' as csp;
import 'package:country_state_picker/models/state.dart' as csp;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_countries.dart';
import '../../../../core/locale/locale_service.dart';
import '../../../../l10n/app_localizations.dart';

/// Country + governorate picker for the agent-request form.
///
/// Wraps the `country_state_picker` package's bundled country/state data —
/// it has the full governorate list for every country, which [AppCountries]
/// doesn't — but the package itself only ever renders English country and
/// state names, regardless of app locale. This widget keeps that full
/// dataset and only swaps the *displayed* labels for Arabic when the app is
/// in Arabic: country names from [AppCountries], governorate/state names
/// from the bundled `governorate_translations_ar.json` (sourced from the
/// dr5hn/countries-states-cities-database project, ODbL-licensed — keyed by
/// country ISO2 + the package's exact English state name so lookups are a
/// direct map hit).
///
/// The values handed to [onCountryChanged]/[onStateChanged] stay the
/// package's canonical English strings no matter the locale, so
/// `AgentRequest.country`/`governorate` on the backend always match on the
/// same string regardless of which language the submitter's app was in —
/// the territory de-duplication in `AgentRequestCreateSerializer.validate`
/// relies on this.
class LocalizedCountryStatePicker extends StatefulWidget {
  final ValueChanged<String> onCountryChanged;
  final ValueChanged<String> onStateChanged;
  final Widget? countryLabel;
  final Widget? stateLabel;
  final String? countryHintText;
  final String? stateHintText;
  final String? noStateFoundText;

  const LocalizedCountryStatePicker({
    super.key,
    required this.onCountryChanged,
    required this.onStateChanged,
    this.countryLabel,
    this.stateLabel,
    this.countryHintText,
    this.stateHintText,
    this.noStateFoundText,
  });

  @override
  State<LocalizedCountryStatePicker> createState() =>
      _LocalizedCountryStatePickerState();
}

class _LocalizedCountryStatePickerState
    extends State<LocalizedCountryStatePicker> {
  // Cache across widget instances — the bundled JSON only needs decoding once.
  static List<csp.Country>? _cachedCountries;

  List<csp.Country> _countries = [];
  csp.Country? _selectedCountry;
  String? _selectedGovernorate;

  // Cache across widget instances — the bundled JSON only needs decoding once.
  static Map<String, Map<String, String>>? _cachedGovernorateTranslations;

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    if (_cachedCountries == null) {
      final raw = await rootBundle.loadString(
        'packages/country_state_picker/lib/utils/country-state.json',
      );
      final list = jsonDecode(raw) as List;
      _cachedCountries = list.map((c) => csp.Country.fromJson(c)).toList();
    }
    if (_cachedGovernorateTranslations == null) {
      final raw = await rootBundle.loadString(
        'assets/data/governorate_translations_ar.json',
      );
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _cachedGovernorateTranslations = decoded.map(
        (countryCode, names) => MapEntry(
          countryCode,
          Map<String, String>.from(names as Map),
        ),
      );
    }
    if (!mounted) return;
    setState(() => _countries = _cachedCountries!);
  }

  String _displayNameFor(csp.Country country) {
    if (!LocaleService.isArabic) return country.name;
    return AppCountries.byCode(country.iso2)?.name ?? country.name;
  }

  String _displayGovernorateNameFor(csp.State state) {
    if (!LocaleService.isArabic || _selectedCountry == null) return state.name;
    final countryNames =
        _cachedGovernorateTranslations?[_selectedCountry!.iso2];
    return countryNames?[state.name] ?? state.name;
  }

  Future<void> _pickCountry() async {
    final picked = await showModalBottomSheet<csp.Country>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CountrySearchSheet(
        countries: _countries,
        displayNameFor: _displayNameFor,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedCountry = picked;
        _selectedGovernorate = null;
      });
      widget.onCountryChanged(picked.name);
    }
  }

  static final _decoration = InputDecoration(
    filled: true,
    contentPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 20),
    fillColor: Colors.grey.shade200,
    enabledBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: Colors.white, width: 2),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.6)),
    ),
    border: InputBorder.none,
  );

  @override
  Widget build(BuildContext context) {
    final governorates = _selectedCountry?.states ?? const <csp.State>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.countryLabel ?? const SizedBox.shrink(),
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: _countries.isEmpty ? null : _pickCountry,
          child: InputDecorator(
            decoration: _decoration,
            child: Row(
              children: [
                if (_selectedCountry != null) ...[
                  Text(_selectedCountry!.emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    _selectedCountry != null
                        ? _displayNameFor(_selectedCountry!)
                        : (widget.countryHintText ?? 'Choose Country'),
                    style: TextStyle(
                      color: _selectedCountry != null ? Colors.black : Colors.grey.shade600,
                      fontSize: 16,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        widget.stateLabel ?? const SizedBox.shrink(),
        DropdownButtonFormField<String>(
          key: ValueKey(_selectedCountry?.iso2),
          initialValue: _selectedGovernorate,
          decoration: _decoration,
          isExpanded: true,
          dropdownColor: Colors.grey.shade100,
          elevation: 0,
          hint: _selectedCountry != null && governorates.isEmpty
              ? Text(widget.noStateFoundText ?? 'No States Found')
              : Text(widget.stateHintText ?? 'Choose State'),
          items: governorates
              .map(
                (s) => DropdownMenuItem(
                  value: s.name,
                  child: Text(
                    _displayGovernorateNameFor(s),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              )
              .toList(),
          onChanged: _selectedCountry == null
              ? null
              : (value) {
                  setState(() => _selectedGovernorate = value);
                  if (value != null) widget.onStateChanged(value);
                },
        ),
      ],
    );
  }
}

class _CountrySearchSheet extends StatefulWidget {
  final List<csp.Country> countries;
  final String Function(csp.Country) displayNameFor;

  const _CountrySearchSheet({required this.countries, required this.displayNameFor});

  @override
  State<_CountrySearchSheet> createState() => _CountrySearchSheetState();
}

class _CountrySearchSheetState extends State<_CountrySearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.countries
        : widget.countries
            .where((c) =>
                widget.displayNameFor(c).toLowerCase().contains(q) ||
                c.name.toLowerCase().contains(q) ||
                c.iso2.toLowerCase().contains(q))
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
                    leading: Text(c.emoji, style: const TextStyle(fontSize: 22)),
                    title: Text(
                      widget.displayNameFor(c),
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
