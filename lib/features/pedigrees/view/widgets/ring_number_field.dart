import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/pigeon_ring_country.dart';
import '../../../../l10n/app_localizations.dart';

/// Ring input = country/federation dropdown + N segment fields driven by the
/// country's `ring_fields` (default `year`,`serial`; Germany adds `verband`).
/// Emits the country code and the composed `CODE-seg-seg…` ring number.
class RingNumberField extends StatefulWidget {
  final String initialCode;
  final String initialRingNumber;
  final void Function(String ringCode, String ringNumber) onChanged;

  const RingNumberField({
    super.key,
    this.initialCode = '',
    this.initialRingNumber = '',
    required this.onChanged,
  });

  @override
  State<RingNumberField> createState() => _RingNumberFieldState();
}

class _RingNumberFieldState extends State<RingNumberField> {
  Map<String, String> get _segmentLabels {
    final l = AppLocalizations.of(context);
    return {'verband': l.no100, 'year': l.alsna, 'serial': l.alrqm};
  }

  final Map<String, TextEditingController> _controllers = {};
  List<PigeonRingCountry> _countries = const [];
  String _code = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _code = widget.initialCode.trim().toUpperCase();
    _load();
  }

  // Resolve the effective country code (including the fallback-to-EG
  // default below) BEFORE seeding the segment fields — seeding with a
  // not-yet-resolved code let the initial "CODE-" prefix slip through
  // unstripped, then get prepended a second time once the code resolved,
  // producing doubled prefixes like "EG-EG-PED-005" on save.
  Future<void> _load() async {
    final countries = await PigeonRingCountries.load();
    if (!mounted) return;
    setState(() {
      _countries = countries;
      if (_code.isEmpty || PigeonRingCountries.byCode(_code) == null) {
        _code = PigeonRingCountries.byCode('EG') != null
            ? 'EG'
            : (countries.isNotEmpty ? countries.first.code : '');
      }
      _seedSegmentsFromInitial();
      _loading = false;
    });
    _emit();
  }

  // Pre-fill segment fields by stripping "CODE-" and splitting the rest.
  void _seedSegmentsFromInitial() {
    final fields = PigeonRingCountries.ringFieldsFor(_code);
    var remainder = widget.initialRingNumber.trim();
    final prefix = '$_code-';
    if (_code.isNotEmpty &&
        remainder.toUpperCase().startsWith(prefix.toUpperCase())) {
      remainder = remainder.substring(prefix.length);
    }
    final parts = remainder.isEmpty ? <String>[] : remainder.split('-');
    for (var i = 0; i < fields.length; i++) {
      final value = i < fields.length - 1
          ? (i < parts.length ? parts[i] : '')
          : parts.skip(i).join('-'); // last field soaks up extras
      _controllerFor(fields[i]).text = value;
    }
  }

  TextEditingController _controllerFor(String field) {
    return _controllers.putIfAbsent(field, () {
      final c = TextEditingController();
      c.addListener(_emit);
      return c;
    });
  }

  List<String> get _fields => PigeonRingCountries.ringFieldsFor(_code);

  void _emit() {
    final segments = _fields.map((f) => _controllerFor(f).text.trim()).toList();
    final ringNumber = [
      _code,
      ...segments,
    ].where((s) => s.isNotEmpty).join('-');
    widget.onChanged(_code, ringNumber);
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickCountry() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CountryPickerSheet(countries: _countries),
    );
    if (picked != null && mounted) {
      setState(() => _code = picked);
      _emit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final country = PigeonRingCountries.byCode(_code);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Country selector (rightmost in RTL).
        InkWell(
          onTap: _loading ? null : _pickCountry,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 48,
            constraints: const BoxConstraints(minWidth: 92),
            padding: const EdgeInsetsDirectional.only(start: 10, end: 6),
            decoration: BoxDecoration(
              color: AppColors.inputBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  country != null
                      ? '${country.flagEmoji} ${country.code}'
                      : '—',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Icon(
                  Icons.arrow_drop_down,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Segment fields.
        for (final field in _fields) ...[
          Expanded(
            child: TextField(
              controller: _controllerFor(field),
              textAlign: TextAlign.center,
              keyboardType: field == 'year'
                  ? TextInputType.number
                  : TextInputType.text,
              decoration: InputDecoration(
                hintText: _segmentLabels[field] ?? field,
                isDense: true,
                filled: true,
                fillColor: AppColors.inputBg,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),
          if (field != _fields.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  final List<PigeonRingCountry> countries;

  const _CountryPickerSheet({required this.countries});

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.countries
        : widget.countries
              .where(
                (c) =>
                    c.code.toLowerCase().contains(q) ||
                    c.displayName.toLowerCase().contains(q),
              )
              .toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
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
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).search10,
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
                    leading: Text(
                      c.flagEmoji,
                      style: const TextStyle(fontSize: 22),
                    ),
                    title: Text(
                      c.displayName,
                      style: const TextStyle(fontSize: 14),
                      textAlign: TextAlign.start,
                    ),
                    trailing: Text(
                      c.code,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    onTap: () => Navigator.pop(context, c.code),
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
