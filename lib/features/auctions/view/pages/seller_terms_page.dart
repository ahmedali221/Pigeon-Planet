import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/seller_term_model.dart';
import '../../viewmodel/auctions_bloc.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

class SellerTermsPage extends StatelessWidget {
  const SellerTermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuctionsBloc, AuctionsState>(
      listenWhen: (prev, curr) => prev.termError != curr.termError,
      listener: (context, state) {
        if (state.termError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.termError!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      buildWhen: (prev, curr) =>
          prev.sellerTerms != curr.sellerTerms ||
          prev.sellerTermsLoading != curr.sellerTermsLoading ||
          prev.isManagingTerm != curr.isManagingTerm,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: AppLocalizations.of(context).shrwtAlbaya,
            showCartAction: false,
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showTermSheet(context, null),
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.add, color: Colors.white),
          ),
          body: state.sellerTermsLoading
              ? const Center(child: CircularProgressIndicator.adaptive())
              : state.sellerTerms.isEmpty
              ? _EmptyTermsState(onAdd: () => _showTermSheet(context, null))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.sellerTerms.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _TermCard(
                    term: state.sellerTerms[i],
                    isLoading: state.isManagingTerm,
                    onEdit: () => _showTermSheet(context, state.sellerTerms[i]),
                    onDelete: () => context.read<AuctionsBloc>().add(
                      SellerTermDeleteRequested(state.sellerTerms[i].id),
                    ),
                  ),
                ),
        );
      },
    );
  }

  void _showTermSheet(BuildContext context, SellerTermModel? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => BlocProvider.value(
        value: context.read<AuctionsBloc>(),
        child: _TermFormSheet(existing: existing),
      ),
    );
  }
}

class _EmptyTermsState extends StatelessWidget {
  const _EmptyTermsState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.article_outlined,
              size: 64,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text(
              l.migratedText053,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.migratedText054,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(l.migratedText055),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TermCard extends StatelessWidget {
  const _TermCard({
    required this.term,
    required this.isLoading,
    required this.onEdit,
    required this.onDelete,
  });

  final SellerTermModel term;
  final bool isLoading;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    term.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: isLoading ? null : onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  tooltip: l.edit,
                ),
                IconButton(
                  onPressed: isLoading ? null : onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppColors.error,
                  ),
                  tooltip: l.delete,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              term.body,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TermFormSheet extends StatefulWidget {
  const _TermFormSheet({this.existing});

  final SellerTermModel? existing;

  @override
  State<_TermFormSheet> createState() => _TermFormSheetState();
}

class _TermFormSheetState extends State<_TermFormSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.existing?.body ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();
    if (widget.existing != null) {
      context.read<AuctionsBloc>().add(
        SellerTermUpdateRequested(
          id: widget.existing!.id,
          title: title,
          body: body,
        ),
      );
    } else {
      context.read<AuctionsBloc>().add(
        SellerTermCreateRequested(title: title, body: body),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isEdit = widget.existing != null;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isEdit
                    ? AppLocalizations.of(context).edit4
                    : AppLocalizations.of(context).add15,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              _Label(AppLocalizations.of(context).alanwan),
              TextFormField(
                controller: _titleCtrl,
                textInputAction: TextInputAction.next,
                validator: (v) => v == null || v.trim().isEmpty
                    ? AppLocalizations.of(context).mtlwb5
                    : null,
                decoration: _inputDec(
                  AppLocalizations.of(context).mthalSyasaAlirjaa,
                ),
              ),
              const SizedBox(height: 14),
              _Label(l.details),
              TextFormField(
                controller: _bodyCtrl,
                maxLines: 4,
                validator: (v) => v == null || v.trim().isEmpty
                    ? AppLocalizations.of(context).mtlwb6
                    : null,
                decoration: _inputDec(
                  AppLocalizations.of(context).aktbTfasylAlshrtHna,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => _submit(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isEdit
                        ? l.pedigreeSaveChangesButton
                        : AppLocalizations.of(context).add16,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDec(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
    filled: true,
    fillColor: AppColors.pageBackground,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.error),
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      ),
    );
  }
}
