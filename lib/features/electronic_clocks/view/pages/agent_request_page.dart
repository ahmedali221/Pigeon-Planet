import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/services/permission_service.dart';
import '../../model/agent_request_model.dart';
import '../../viewmodel/agent_request_bloc.dart';
import '../widgets/localized_country_state_picker.dart';
import 'my_agent_requests_page.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/widgets/in_app_camera_page.dart';

// ── Entry point ───────────────────────────────────────────────────────────────

class AgentRequestPage extends StatelessWidget {
  const AgentRequestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<AgentRequestBloc>()..add(const AgentRequestInitialized()),
      child: const _AgentRequestView(),
    );
  }
}

// ── View ──────────────────────────────────────────────────────────────────────

class _AgentRequestView extends StatefulWidget {
  const _AgentRequestView();

  @override
  State<_AgentRequestView> createState() => _AgentRequestViewState();
}

class _AgentRequestViewState extends State<_AgentRequestView> {
  final _pageController = PageController();
  int _step = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _advanceToForm() {
    setState(() => _step = 1);
    _pageController.animateToPage(
      1,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _goBack() {
    if (_step == 1) {
      setState(() => _step = 0);
      _pageController.animateToPage(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocListener<AgentRequestBloc, AgentRequestState>(
      listenWhen: (p, c) => p.submitStatus != c.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == AgentRequestSubmitStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l.migratedText077),
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.of(context).pop();
        } else if (state.submitStatus == AgentRequestSubmitStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? l.tryAgainError),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
            ),
            onPressed: _goBack,
          ),
          title: Text(
            _step == 0
                ? AppLocalizations.of(context).shrwtAltwkyl
                : AppLocalizations.of(context).tlbTwkyl,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
        ),
        body: BlocBuilder<AgentRequestBloc, AgentRequestState>(
          buildWhen: (p, c) =>
              p.loadingInit != c.loadingInit || p.myRequests != c.myRequests,
          builder: (context, state) {
            final active = state.activeRequest;
            // Only gate on the initial load — a successful submit pops
            // the page, so it never flips to the status view mid-flow.
            if (!state.loadingInit && active != null) {
              return _AlreadyRequestedView(
                request: active,
                requests: state.activeRequests,
              );
            }
            return PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _ConditionsStep(onAgree: _advanceToForm),
                const _FormStep(),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Already requested / already agent ─────────────────────────────────────────

class _AlreadyRequestedView extends StatelessWidget {
  final AgentRequestModel request;
  final List<AgentRequestModel> requests;

  const _AlreadyRequestedView({required this.request, required this.requests});

  /// Governorates of every request in the same state as [request], so an
  /// agent holding two territories sees both named.
  String _governorates(BuildContext context) {
    final sameState = requests
        .where((r) => r.isApproved == request.isApproved)
        .map((r) => r.governorate)
        .where((g) => g.isNotEmpty)
        .toSet()
        .toList();
    if (sameState.isEmpty) return request.governorate;
    final separator = Localizations.localeOf(context).languageCode == 'ar'
        ? '، '
        : ', ';
    return sameState.join(separator);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final approved = request.isApproved;
    final governorates = _governorates(context);
    final color = approved ? Colors.green.shade600 : Colors.orange.shade700;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                approved
                    ? Icons.verified_rounded
                    : Icons.hourglass_top_rounded,
                color: color,
                size: 42,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              approved ? l.alreadyAgentTitle : l.agentRequestAlreadySentTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              approved
                  ? l.alreadyAgentMessage(governorates)
                  : l.agentRequestAlreadySentMessage(governorates),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => const MyAgentRequestsPage(),
                  ),
                ),
                icon: const Icon(Icons.fact_check_outlined, size: 18),
                label: Text(
                  l.myAgencyStatusEntryButton,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Step 1: Conditions ────────────────────────────────────────────────────────

class _ConditionsStep extends StatelessWidget {
  final VoidCallback onAgree;

  const _ConditionsStep({required this.onAgree});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgentRequestBloc, AgentRequestState>(
      buildWhen: (p, c) =>
          p.loadingInit != c.loadingInit || p.conditions != c.conditions,
      builder: (context, state) {
        if (state.loadingInit) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                children: [
                  // Header card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context).migratedText078,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.primary,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (state.conditions.isEmpty)
                    const _EmptyConditionsNote()
                  else
                    ...state.conditions.asMap().entries.map(
                      (e) =>
                          _ConditionItem(index: e.key + 1, condition: e.value),
                    ),
                ],
              ),
            ),

            // Agree button
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onAgree,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(context).migratedText079,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ConditionItem extends StatelessWidget {
  final int index;
  final AgentConditionModel condition;

  const _ConditionItem({required this.index, required this.condition});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              '$index',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                condition.text,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                  height: 1.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyConditionsNote extends StatelessWidget {
  const _EmptyConditionsNote();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        l.migratedText080,
        style: TextStyle(
          fontSize: 14,
          color: AppColors.textSecondary,
          height: 1.5,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// ── Step 2: Submission Form ───────────────────────────────────────────────────

class _FormStep extends StatefulWidget {
  const _FormStep();

  @override
  State<_FormStep> createState() => _FormStepState();
}

class _FormStepState extends State<_FormStep> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _clubNameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String? _selectedCountry;
  String? _selectedGovernorate;

  String? _imagePath;
  String? _imageUrl;
  bool _imageUploading = false;

  String? _docPath;
  String? _docUrl;
  bool _docUploading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _whatsappCtrl.dispose();
    _emailCtrl.dispose();
    _clubNameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await _showSourceDialog();
    if (source == null) return;
    final XFile? pickedOrNull;
    if (source == ImageSource.camera) {
      if (!mounted) return;
      pickedOrNull = await captureFromCamera(context);
    } else {
      final granted = await _ensurePermissionFor(source);
      if (!granted || !mounted) return;
      pickedOrNull = await ImagePicker().pickImage(source: source, imageQuality: 85);
    }
    if (pickedOrNull == null || !mounted) return;
    final picked = pickedOrNull;

    setState(() {
      _imagePath = picked.path;
      _imageUrl = null;
      _imageUploading = true;
    });

    final url = await CloudinaryService.uploadAgentImage(picked.path);
    if (!mounted) return;
    setState(() {
      _imageUploading = false;
      _imageUrl = url;
    });

    if (url == null) {
      _showUploadError();
    }
  }

  Future<void> _pickDocument() async {
    final source = await _showSourceDialog(isDocument: true);
    if (source == null) return;
    final XFile? pickedOrNull;
    if (source == ImageSource.camera) {
      if (!mounted) return;
      pickedOrNull = await captureFromCamera(context);
    } else {
      final granted = await _ensurePermissionFor(source);
      if (!granted || !mounted) return;
      pickedOrNull = await ImagePicker().pickImage(source: source, imageQuality: 90);
    }
    if (pickedOrNull == null || !mounted) return;
    final picked = pickedOrNull;

    setState(() {
      _docPath = picked.path;
      _docUrl = null;
      _docUploading = true;
    });

    final url = await CloudinaryService.uploadAgentDocument(picked.path);
    if (!mounted) return;
    setState(() {
      _docUploading = false;
      _docUrl = url;
    });

    if (url == null) {
      _showUploadError();
    }
  }

  Future<bool> _ensurePermissionFor(ImageSource source) {
    return source == ImageSource.camera
        ? PermissionService.ensureCameraPermission(context)
        : PermissionService.ensureGalleryPermission(context);
  }

  Future<ImageSource?> _showSourceDialog({bool isDocument = false}) async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isDocument)
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded),
                title: Text(AppLocalizations.of(context).takePhoto),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: Text(
                isDocument
                    ? AppLocalizations.of(context).akhtyarMlf
                    : AppLocalizations.of(context).chooseFromGallery,
              ),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  void _showUploadError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).migratedText082),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.red,
      ),
    );
  }

  void _submit() {
    if (_selectedCountry == null || _selectedGovernorate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).fieldRequiredError),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    if (_imageUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).migratedText083),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_docUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).migratedText084),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    context.read<AgentRequestBloc>().add(
      AgentRequestSubmitted(
        name: _nameCtrl.text.trim(),
        imageUrl: _imageUrl!,
        phone: _phoneCtrl.text.trim(),
        whatsappNumber: _whatsappCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        country: _selectedCountry!,
        clubName: _clubNameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        governorate: _selectedGovernorate!,
        documentUrl: _docUrl!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocBuilder<AgentRequestBloc, AgentRequestState>(
      buildWhen: (p, c) => p.submitStatus != c.submitStatus,
      builder: (context, state) {
        final submitting =
            state.submitStatus == AgentRequestSubmitStatus.loading;

        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
            children: [
              // Profile image picker
              _ImagePickerTile(
                label: AppLocalizations.of(context).alswraAlshkhsya,
                imagePath: _imagePath,
                isUploading: _imageUploading,
                isUploaded: _imageUrl != null,
                onTap: _imageUploading ? null : _pickImage,
              ),

              const SizedBox(height: 16),

              _FormField(
                controller: _nameCtrl,
                label: l.fullName,
                hint: AppLocalizations.of(context).asmAlwkyl,
                icon: Icons.person_outline_rounded,
                validator: _required,
              ),

              const SizedBox(height: 12),

              _FormField(
                controller: _phoneCtrl,
                label: l.phoneNumber,
                hint: '01xxxxxxxxx',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: _required,
              ),

              const SizedBox(height: 12),

              _FormField(
                controller: _whatsappCtrl,
                label: AppLocalizations.of(context).rqmWatsab,
                hint: '01xxxxxxxxx',
                icon: Icons.chat_bubble_outline_rounded,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 12),

              _FormField(
                controller: _emailCtrl,
                label: l.email,
                hint: AppLocalizations.of(context).exampleMailCom,
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 12),

              _FormField(
                controller: _clubNameCtrl,
                label: AppLocalizations.of(context).asmAlnadyAltabaLh,
                hint: AppLocalizations.of(
                  context,
                ).mthalJmayaAlabtalAlmhtrfynBasywt,
                icon: Icons.groups_outlined,
              ),

              const SizedBox(height: 12),

              // Cascading country → state/region pickers with bundled data.
              LocalizedCountryStatePicker(
                onCountryChanged: (country) => setState(() {
                  _selectedCountry = country;
                  _selectedGovernorate = null;
                }),
                onStateChanged: (governorate) =>
                    setState(() => _selectedGovernorate = governorate),
                countryLabel: Text(l.aljnsyaAldwla),
                stateLabel: Text(l.almhafza),
                countryHintText: l.akhtrDwltk,
                stateHintText: l.akhtrAlmhafza,
                noStateFoundText: l.no76,
              ),

              const SizedBox(height: 12),

              _FormField(
                controller: _descCtrl,
                label: AppLocalizations.of(context).nbthaTaryfya,
                hint: AppLocalizations.of(context).aktbNbthaMkhtsraAnKhbrtk,
                icon: Icons.description_outlined,
                maxLines: 4,
                validator: _required,
              ),

              const SizedBox(height: 16),

              // Document picker
              _DocumentPickerTile(
                docPath: _docPath,
                isUploading: _docUploading,
                isUploaded: _docUrl != null,
                onTap: _docUploading ? null : _pickDocument,
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: submitting ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          l.submitRequestBtn,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty)
      ? AppLocalizations.of(context).fieldRequiredError
      : null;
}

// ── Form widgets ──────────────────────────────────────────────────────────────

class _FormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  const _FormField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
    );
  }
}

class _ImagePickerTile extends StatelessWidget {
  final String label;
  final String? imagePath;
  final bool isUploading;
  final bool isUploaded;
  final VoidCallback? onTap;

  const _ImagePickerTile({
    required this.label,
    required this.imagePath,
    required this.isUploading,
    required this.isUploaded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isUploaded ? Colors.green.shade300 : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            // Preview
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.pageBackground,
                borderRadius: BorderRadius.circular(8),
                image: imagePath != null
                    ? DecorationImage(
                        image: FileImage(File(imagePath!)),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: imagePath == null
                  ? const Icon(
                      Icons.person_add_alt_1_rounded,
                      color: AppColors.textHint,
                      size: 28,
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (isUploading)
                    Text(
                      l.jaryAlrfa,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    )
                  else if (isUploaded)
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: Colors.green.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l.migratedText086,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green.shade600,
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      l.migratedText087,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (isUploading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            else
              const Icon(
                Icons.camera_alt_outlined,
                color: AppColors.textSecondary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

class _DocumentPickerTile extends StatelessWidget {
  final String? docPath;
  final bool isUploading;
  final bool isUploaded;
  final VoidCallback? onTap;

  const _DocumentPickerTile({
    required this.docPath,
    required this.isUploading,
    required this.isUploaded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isUploaded ? Colors.green.shade300 : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isUploaded
                    ? Icons.task_alt_rounded
                    : Icons.file_upload_outlined,
                color: isUploaded ? Colors.green.shade600 : AppColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.migratedText088,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (isUploading)
                    Text(
                      l.jaryAlrfa,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    )
                  else if (isUploaded)
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: Colors.green.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l.migratedText086,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green.shade600,
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      l.migratedText089,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (isUploading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            else
              const Icon(
                Icons.upload_rounded,
                color: AppColors.textSecondary,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
