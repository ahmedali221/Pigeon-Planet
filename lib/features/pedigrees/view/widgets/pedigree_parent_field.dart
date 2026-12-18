import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/locale/localized_text.dart';
import '../../model/pedigree_bird_model.dart';
import '../../model/pedigree_birds_repository.dart';
import '../pages/pedigree_bird_form_page.dart';
import '../../../../l10n/app_localizations.dart';

/// Picks a parent (sire/dam) — either an EXISTING bird via search, or a
/// brand-new one created on the spot via the full [PedigreeBirdFormPage]
/// (same form, same fields, as adding any other bird — just returned to the
/// caller instead of going through the shared bird-list bloc). Selecting or
/// creating one sets the father/mother FK — the new bird then inherits that
/// parent's whole ancestor tree automatically. Searches via [onSearch]
/// (backed by the birds repo).
class PedigreeParentField extends StatelessWidget {
  final String label;

  /// 'male' for father, 'female' for mother — drives the quick-add sex.
  final String sex;
  final int? selectedId; // null when none chosen
  final String selectedLabel; // empty when none chosen
  final Future<List<PedigreeBirdModel>> Function(String query) onSearch;
  final ValueChanged<PedigreeBirdModel> onSelected;
  final VoidCallback onCleared;

  const PedigreeParentField({
    super.key,
    required this.label,
    required this.sex,
    required this.selectedId,
    required this.selectedLabel,
    required this.onSearch,
    required this.onSelected,
    required this.onCleared,
  });

  Future<void> _open(BuildContext context) async {
    final picked = await showModalBottomSheet<PedigreeBirdModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          _BirdSearchSheet(onSearch: onSearch, sex: sex, label: label),
    );
    if (picked != null) onSelected(picked);
  }

  // Lets the user fix up a parent right here — most useful right after
  // creating one manually, but works for an existing selected bird too —
  // without clearing the field and searching/re-creating it from scratch.
  Future<void> _editSelected(BuildContext context) async {
    final id = selectedId;
    if (id == null) return;
    final repo = sl<PedigreeBirdsRepository>();
    final result = await repo.getBird(id);
    if (!context.mounted) return;
    result.fold(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure.message),
          backgroundColor: AppColors.error,
        ),
      ),
      (bird) async {
        final updated = await Navigator.push<PedigreeBirdModel>(
          context,
          MaterialPageRoute(
            builder: (_) =>
                PedigreeBirdFormPage(initial: bird, onSaved: (_) async {}),
          ),
        );
        if (updated != null) onSelected(updated);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = selectedLabel.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => _open(context),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 48,
            padding: EdgeInsetsDirectional.only(start: 12, end: 6),
            decoration: BoxDecoration(
              color: AppColors.inputBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.account_tree_outlined,
                  size: 18,
                  color: hasValue ? AppColors.primary : AppColors.textHint,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hasValue
                        ? selectedLabel
                        : AppLocalizations.of(context).akhtrMnTywrk,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: hasValue
                          ? AppColors.textPrimary
                          : AppColors.textHint,
                    ),
                  ),
                ),
                if (hasValue && selectedId != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    color: AppColors.primary,
                    onPressed: () => _editSelected(context),
                  ),
                if (hasValue)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    color: AppColors.textSecondary,
                    onPressed: onCleared,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BirdSearchSheet extends StatefulWidget {
  final Future<List<PedigreeBirdModel>> Function(String query) onSearch;
  final String sex;
  final String label;

  const _BirdSearchSheet({
    required this.onSearch,
    required this.sex,
    required this.label,
  });

  @override
  State<_BirdSearchSheet> createState() => _BirdSearchSheetState();
}

class _BirdSearchSheetState extends State<_BirdSearchSheet> {
  Timer? _debounce;
  List<PedigreeBirdModel> _results = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  void _onQueryChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(q));
  }

  Future<void> _search(String q) async {
    setState(() => _loading = true);
    final results = await widget.onSearch(q);
    if (!mounted) return;
    setState(() {
      _results = results;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _openQuickAdd() async {
    final created = await Navigator.push<PedigreeBirdModel>(
      context,
      MaterialPageRoute(
        builder: (_) => PedigreeBirdFormPage(
          initialSex: widget.sex,
          titleOverride: localizedText(
            ar: 'تسجيل ${widget.label}',
            en: 'Register ${widget.label}',
          ),
          hideParentSection: true,
          onSaved: (_) async {},
        ),
      ),
    );
    if (created != null && mounted) Navigator.pop(context, created);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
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
                onChanged: _onQueryChanged,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).no99,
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: InkWell(
                onTap: _openQuickAdd,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.add_circle_outline,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l.pedigreeAddNewBirdOption,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _results.isEmpty
                  ? Center(
                      child: Text(
                        AppLocalizations.of(context).no93,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _results.length,
                      itemBuilder: (context, i) {
                        final b = _results[i];
                        return ListTile(
                          title: Text(
                            b.ringNumber,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.start,
                          ),
                          subtitle: b.name.isEmpty
                              ? null
                              : Text(b.name, textAlign: TextAlign.start),
                          onTap: () => Navigator.pop(context, b),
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
