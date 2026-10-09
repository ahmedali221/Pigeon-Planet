import 'dart:convert';

import 'package:country_state_picker/models/country.dart' as csp;
import 'package:country_state_picker/models/state.dart' as csp;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../../../core/constants/app_countries.dart';
import '../../../../core/locale/locale_service.dart';

/// Country + governorate picker for the agent-request form.
///
/// Wraps the `country_state_picker` package's bundled country/state data —
/// it has the full governorate list for every country, which [AppCountries]
/// doesn't — but the package itself only ever renders English country
/// names, regardless of app locale. This widget keeps that full dataset and
/// only swaps the *displayed* country label for the [AppCountries] Arabic
/// name when the app is in Arabic.
///
/// The value handed to [onCountryChanged] stays the package's canonical
/// English country name no matter the locale, so `AgentRequest.country` /
/// `ClockAgent.country` on the backend always matches on the same string
/// regardless of which language the submitter's app was in — the territory
/// de-duplication in `AgentRequestCreateSerializer.validate` relies on this.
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
    if (!mounted) return;
    setState(() => _countries = _cachedCountries!);
  }

  String _displayNameFor(csp.Country country) {
    if (!LocaleService.isArabic) return country.name;
    return AppCountries.byCode(country.iso2)?.name ?? country.name;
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
        DropdownButtonFormField<String>(
          initialValue: _selectedCountry?.iso2,
          decoration: _decoration,
          isExpanded: true,
          dropdownColor: Colors.grey.shade100,
          elevation: 0,
          hint: Text(widget.countryHintText ?? 'Choose Country'),
          items: _countries
              .map(
                (country) => DropdownMenuItem(
                  value: country.iso2,
                  child: Row(
                    children: [
                      Text(country.emoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 10),
                      Text(
                        _displayNameFor(country),
                        style: const TextStyle(color: Colors.black, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
          onChanged: (iso2) {
            final country = _countries.firstWhere((c) => c.iso2 == iso2);
            setState(() {
              _selectedCountry = country;
              _selectedGovernorate = null;
            });
            widget.onCountryChanged(country.name);
          },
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
                  child: Text(s.name, style: const TextStyle(fontSize: 16)),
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
