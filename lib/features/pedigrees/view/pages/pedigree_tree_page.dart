import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pigeon_planet/core/di/injection.dart';
import 'package:pigeon_planet/features/auth/viewmodel/auth_bloc.dart';
import 'package:pigeon_planet/features/profile/model/profile_model.dart';
import 'package:pigeon_planet/features/profile/model/profile_repository.dart';
import 'package:pigeon_planet/features/profile/viewmodel/display_name_cubit.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../model/pedigree_certificate_template.dart';
import '../../model/pedigree_tree_model.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import '../widgets/pedigree_certificate.dart';
import '../widgets/pedigree_node_actions.dart';
import '../widgets/pedigree_tree_canvas.dart';
import '../widgets/pedigree_tree_notes_board.dart';
import 'pedigree_certificate_preview_page.dart';
import 'pedigree_template_picker_page.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

// ── Page ──────────────────────────────────────────────────────────────────────

class PedigreeTreePage extends StatefulWidget {
  final String treeKey;
  final bool isReadOnly;

  const PedigreeTreePage({
    super.key,
    required this.treeKey,
    this.isReadOnly = false,
  });

  @override
  State<PedigreeTreePage> createState() => _PedigreeTreePageState();
}

class _PedigreeTreePageState extends State<PedigreeTreePage> {
  final _repaintKey = GlobalKey();
  late String _currentTreeKey;
  int? _rootBirdId;
  bool _preparingExport = false;

  @override
  void initState() {
    super.initState();
    _currentTreeKey = widget.treeKey;
  }

  @override
  void didUpdateWidget(covariant PedigreeTreePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.treeKey != widget.treeKey) {
      _currentTreeKey = widget.treeKey;
      _rootBirdId = null;
    }
  }

  PedigreeTree _trimTree(PedigreeTree tree, int maxGeneration) {
    final nodes = {
      for (final entry in tree.nodes.entries)
        if (entry.key.length <= maxGeneration) entry.key: entry.value,
    };
    return PedigreeTree(nodes: nodes);
  }

  List<int> _filledGenerations(PedigreeTree tree) {
    final result = tree.nodes.keys.map((key) => key.length).toSet().toList()
      ..sort();
    return result.isEmpty ? const [0] : result;
  }

  Future<CertificateOwner?> _loadOwnerDetails() async {
    final authUser = authStateUser(context.read<AuthBloc>().state);
    if (authUser == null) return null;

    final fallbackName = context.read<DisplayNameCubit>().state?.trim() ?? '';
    final repository = sl<ProfileRepository>();
    ProfileModel? profile;

    if (authUser.isSeller && authUser.profileId != null) {
      final roomsResult = await repository.fetchAllSellerProfiles();
      profile = roomsResult.fold<ProfileModel?>((_) => null, (rooms) {
        for (final room in rooms) {
          if (room.id == authUser.profileId) return room;
        }
        return rooms.isEmpty ? null : rooms.first;
      });
    }

    if (profile == null) {
      final result = await repository.getProfile(authUser.profileType);
      profile = result.fold<ProfileModel?>((_) => null, (value) => value);
    }

    String valueOrEmpty(String? value) => value?.trim() ?? '';

    // Same fallback as the pedigree bird form: loft name first, then
    // username, then the previous nickname/display-name based fallback.
    final loftName = valueOrEmpty(profile?.loftName);
    final username = valueOrEmpty(profile?.username);
    final resolvedName = loftName.isNotEmpty
        ? loftName
        : username.isNotEmpty
        ? username
        : (valueOrEmpty(profile?.displayName).isNotEmpty
              ? profile!.displayName.trim()
              : fallbackName);

    final countryName = valueOrEmpty(profile?.country).isEmpty
        ? ''
        : profile!.countryName;
    final city = valueOrEmpty(profile?.city);
    final countryAndCity = city.isEmpty
        ? countryName
        : (countryName.isEmpty ? city : '$countryName - $city');

    return CertificateOwner(
      name: resolvedName,
      phone: valueOrEmpty(profile?.phoneNumber).isNotEmpty
          ? profile!.phoneNumber!.trim()
          : authUser.phoneNumber.trim(),
      country: countryAndCity,
      address: valueOrEmpty(profile?.address),
      loftName: valueOrEmpty(profile?.loftName),
      email: valueOrEmpty(profile?.email),
    );
  }

  Future<Uint8List?> _loadBirdImage(String? url) async {
    final uri = Uri.tryParse(url?.trim() ?? '');
    if (uri == null || !uri.hasScheme) return null;

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      // Await the response body before the finally block closes the client.
      // Returning the pending Future here lets `close(force: true)` terminate
      // the stream while it is still being consumed.
      return await consolidateHttpClientResponseBytes(response);
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _openCertificatePreview(
    PedigreeTree tree,
    int maxGeneration,
    PedigreeCertificateTemplate template,
  ) async {
    if (_preparingExport) return;
    setState(() => _preparingExport = true);

    final exportTree = _trimTree(tree, maxGeneration);
    final ownerFuture = _loadOwnerDetails();
    final imageFuture = _loadBirdImage(exportTree.nodes['']?.photo);
    final owner = await ownerFuture;
    var birdImage = await imageFuture;
    if (!mounted) return;
    if (birdImage != null) {
      try {
        await precacheImage(MemoryImage(birdImage), context);
      } catch (_) {
        birdImage = null;
      }
    }
    if (!mounted) return;
    setState(() => _preparingExport = false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PedigreeCertificatePreviewPage(
          template: template,
          tree: exportTree,
          treeKey: _currentTreeKey,
          owner: owner,
          birdImage: birdImage,
          maxGeneration: maxGeneration,
        ),
      ),
    );
  }

  void _openTemplatePicker(PedigreeTree tree, int maxGeneration) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PedigreeTemplatePickerPage(
          onTemplateSelected: (template) {
            Navigator.pop(context);
            _openCertificatePreview(tree, maxGeneration, template);
          },
        ),
      ),
    );
  }

  // All 7 generations (subject + 6 ancestor generations) are always offered
  // — even ones the user hasn't filled in yet — so the exported certificate
  // can show a full, deeper grid on request; empty slots just render as
  // blank placeholder cards. Default selection still lands on the deepest
  // generation actually filled in, so the common case needs no scrolling.
  static const _allGenerations = [0, 1, 2, 3, 4, 5, 6];

  void _showExportSheet(PedigreeTree tree) {
    var selected = _filledGenerations(tree).last;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  AppLocalizations.of(context).migratedText133,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final generation in _allGenerations)
                      ChoiceChip(
                        label: Text(
                          generation == 0
                              ? AppLocalizations.of(context).altayrFqt
                              : AppLocalizations.of(
                                  context,
                                ).hta(PedigreeNode.generationName(generation)),
                        ),
                        selected: selected == generation,
                        selectedColor: AppColors.primaryLight,
                        labelStyle: TextStyle(
                          color: selected == generation
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: selected == generation
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        onSelected: (_) =>
                            setSheetState(() => selected = generation),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.remove_red_eye_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text(AppLocalizations.of(context).migratedText135),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openTemplatePicker(tree, selected);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocBuilder<PedigreeTreeCubit, PedigreeTreeState>(
      builder: (context, state) {
        var treeKey = _currentTreeKey;
        var tree = state.trees[treeKey];
        if (tree == null && _rootBirdId != null) {
          for (final entry in state.trees.entries) {
            if (entry.value.nodes['']?.birdId == _rootBirdId) {
              treeKey = entry.key;
              tree = entry.value;
              _currentTreeKey = entry.key;
              break;
            }
          }
        }
        if (tree != null) {
          _rootBirdId = tree.nodes['']?.birdId ?? _rootBirdId;
        }
        final cubit = context.read<PedigreeTreeCubit>();
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: l.pedigreeViewTreeButton,
            actions: [
              if (tree != null)
                _preparingExport
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.download_rounded),
                        tooltip: l.save,
                        onPressed: () => _showExportSheet(tree!),
                      ),
            ],
          ),
          body: tree == null
              ? const _EmptyTreeState()
              : _TreeBody(
                  tree: tree,
                  treeKey: treeKey,
                  isReadOnly: widget.isReadOnly,
                  cubit: cubit,
                  repaintKey: _repaintKey,
                ),
        );
      },
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyTreeState extends StatelessWidget {
  const _EmptyTreeState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_tree_rounded,
              color: AppColors.textHint,
              size: 52,
            ),
            SizedBox(height: 16),
            Text(
              l.migratedText122,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tree body — responsive layout ────────────────────────────────────────────

class _TreeBody extends StatelessWidget {
  final PedigreeTree tree;
  final String treeKey;
  final bool isReadOnly;
  final PedigreeTreeCubit cubit;
  final GlobalKey repaintKey;

  const _TreeBody({
    required this.tree,
    required this.treeKey,
    required this.isReadOnly,
    required this.cubit,
    required this.repaintKey,
  });

  // Mirrors the previous placeholder rule: every filled position, plus (in
  // edit mode) each filled position's own two direct children if depth
  // allows — not a full combinatorial grid, so a gap doesn't sprout
  // unrelated "add" cards deeper in the tree. Read-only mode shows exactly
  // the filled positions and nothing else.
  Set<String> _positionsToShow() {
    final positions = <String>{...tree.nodes.keys};
    if (!isReadOnly) {
      for (final position in tree.nodes.keys) {
        if (position.length < 6) {
          positions.add('${position}f');
          positions.add('${position}m');
        }
      }
    }
    if (positions.isEmpty) positions.add('');
    return positions;
  }

  static PedigreeTreeCanvasNode _toCanvasNode(PedigreeNode? node) {
    if (node == null) return const PedigreeTreeCanvasNode(ringNumber: '');
    return PedigreeTreeCanvasNode(
      ringNumber: node.ringNumber,
      name: node.name,
      gender: node.gender,
      description: node.breed,
      hasPhoto: node.photo?.trim().isNotEmpty == true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final positionsToShow = _positionsToShow();
    final maxGen = positionsToShow
        .map((position) => position.length)
        .reduce((a, b) => a > b ? a : b);
    final nodes = {
      for (final position in positionsToShow)
        position: _toCanvasNode(tree.nodes[position]),
    };

    return Column(
      children: [
        Expanded(
          child: RepaintBoundary(
            key: repaintKey,
            child: ColoredBox(
              color: AppColors.pageBackground,
              child: PedigreeTreeCanvas(
                nodes: nodes,
                maxGen: maxGen,
                showEmptyPlaceholders: false,
                onNodeTapped: isReadOnly
                    ? null
                    : (position) => openPedigreeTreeNode(
                        context: context,
                        treeKey: treeKey,
                        position: position,
                        node: tree.nodes[position],
                        cubit: cubit,
                        isReadOnly: isReadOnly,
                      ),
              ),
            ),
          ),
        ),
        PedigreeTreeNotesBoard(tree: tree),
      ],
    );
  }
}
