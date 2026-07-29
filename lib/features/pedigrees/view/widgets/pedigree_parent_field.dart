import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/pedigree_bird_model.dart';
import '../../../../l10n/app_localizations.dart';

/// Picks an EXISTING bird as a parent (sire/dam). Selecting one sets the
/// father/mother FK — the new bird then inherits that parent's whole ancestor
/// tree automatically. Searches via [onSearch] (backed by the birds repo).
class PedigreeParentField extends StatelessWidget {
  final String label;
  final String selectedLabel; // empty when none chosen
  final Future<List<PedigreeBirdModel>> Function(String query) onSearch;
  final ValueChanged<PedigreeBirdModel> onSelected;
  final VoidCallback onCleared;

  const PedigreeParentField({
    super.key,
    required this.label,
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
      builder: (_) => _BirdSearchSheet(onSearch: onSearch),
    );
    if (picked != null) onSelected(picked);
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
                    hasValue ? selectedLabel : AppLocalizations.of(context).akhtrMnTywrk,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: hasValue
                          ? AppColors.textPrimary
                          : AppColors.textHint,
                    ),
                  ),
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

  const _BirdSearchSheet({required this.onSearch});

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

  @override
  Widget build(BuildContext context) {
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
