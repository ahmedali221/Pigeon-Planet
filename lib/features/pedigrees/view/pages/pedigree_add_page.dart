import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../viewmodel/pedigrees_bloc.dart';
import '../widgets/pedigree_clean_text_button.dart';
import '../../viewmodel/pedigrees_event.dart';
import '../../viewmodel/pedigrees_state.dart';
import '../../../../l10n/app_localizations.dart';

class PedigreeAddPage extends StatefulWidget {
  final int? prefilledBirdId;

  const PedigreeAddPage({super.key, this.prefilledBirdId});

  @override
  State<PedigreeAddPage> createState() => _PedigreeAddPageState();
}

class _PedigreeAddPageState extends State<PedigreeAddPage> {
  final _ringCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void dispose() {
    _ringCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    final ring = _ringCtrl.text.trim();
    if (ring.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).pedigreeCertRingNumberRequiredError,
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    context.read<PedigreesBloc>().add(
      PedigreeCreateSubmitted(
        ringNumber: ring,
        description: _descCtrl.text.trim(),
        birdId: widget.prefilledBirdId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocConsumer<PedigreesBloc, PedigreesState>(
      listenWhen: (prev, curr) => prev.status == PedigreesStatus.creating,
      listener: (context, state) {
        if (state.status == PedigreesStatus.loaded) {
          Navigator.pop(context);
        } else if (state.status == PedigreesStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? l.pedigreeCertGenericError),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isCreating = state.status == PedigreesStatus.creating;
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(title: l.pedigreeCertAddTitle),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.blueLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.blue.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.blue,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.pedigreeCertInfoBanner,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l.pedigreeCertDataSectionTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _ringCtrl,
                  textAlign: TextAlign.start,
                  enabled: !isCreating,
                  decoration: InputDecoration(
                    labelText: l.pedigreeCertRingNumberLabel,
                    hintText: l.pedigreeCertRingNumberHint,
                    filled: true,
                    fillColor: AppColors.inputBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(
                      Icons.tag_rounded,
                      color: AppColors.purple,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descCtrl,
                  textAlign: TextAlign.start,
                  maxLines: 3,
                  enabled: !isCreating,
                  decoration: InputDecoration(
                    labelText: l.pedigreeCertDescriptionLabel,
                    hintText: l.pedigreeCertDescriptionHint,
                    filled: true,
                    fillColor: AppColors.inputBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(
                      Icons.notes_rounded,
                      color: AppColors.purple,
                    ),
                  ),
                ),
                if (!isCreating) PedigreeCleanTextButton(controller: _descCtrl),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: isCreating ? null : () => _submit(context),
                    icon: isCreating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_rounded, size: 18),
                    label: Text(
                      isCreating
                          ? l.pedigreeCertSavingLabel
                          : l.pedigreeCertSaveButton,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
