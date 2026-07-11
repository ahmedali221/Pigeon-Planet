import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/auction_bird_draft.dart';

/// Displays one seller-entered past race record with a remove action.
/// Used while building an [AuctionBirdDraft] for a Racing/One Loft Race bird.
class RaceRecordTile extends StatelessWidget {
  const RaceRecordTile({super.key, required this.record, required this.onRemove});

  final AuctionBirdRaceRecordDraft record;
  final VoidCallback onRemove;

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.inputBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.primaryLight,
            child: Text(
              '#${record.rank}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.raceName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  record.distanceKm != null
                      ? '${_fmtDate(record.raceDate)} · ${record.distanceKm} كم'
                      : _fmtDate(record.raceDate),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: Colors.red),
            onPressed: onRemove,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

/// Dialog form to add one [AuctionBirdRaceRecordDraft] entry.
class RaceRecordDialog extends StatefulWidget {
  const RaceRecordDialog({super.key});

  @override
  State<RaceRecordDialog> createState() => _RaceRecordDialogState();
}

class _RaceRecordDialogState extends State<RaceRecordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _raceNameCtrl = TextEditingController();
  final _distanceCtrl = TextEditingController();
  final _rankCtrl = TextEditingController();
  DateTime? _raceDate;

  @override
  void dispose() {
    _raceNameCtrl.dispose();
    _distanceCtrl.dispose();
    _rankCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _raceDate ?? now,
      firstDate: DateTime(now.year - 15),
      lastDate: now,
    );
    if (picked != null) setState(() => _raceDate = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_raceDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار تاريخ السباق')),
      );
      return;
    }
    Navigator.of(context).pop(AuctionBirdRaceRecordDraft(
      raceName: _raceNameCtrl.text.trim(),
      raceDate: _raceDate!,
      distanceKm: double.tryParse(_distanceCtrl.text.trim()),
      rank: int.parse(_rankCtrl.text.trim()),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('سجل سباق سابق'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _raceNameCtrl,
                decoration: const InputDecoration(labelText: 'اسم السباق/المحطة'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'تاريخ السباق'),
                  child: Text(
                    _raceDate != null
                        ? '${_raceDate!.year}-${_raceDate!.month.toString().padLeft(2, '0')}-${_raceDate!.day.toString().padLeft(2, '0')}'
                        : 'اختر التاريخ',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _distanceCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    const InputDecoration(labelText: 'المسافة (كم) - اختياري'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _rankCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'الترتيب/المركز'),
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null || n < 1) return 'أدخل رقمًا صحيحًا أكبر من صفر';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('إضافة'),
        ),
      ],
    );
  }
}
