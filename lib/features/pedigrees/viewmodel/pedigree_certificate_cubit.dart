import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../subscriptions/model/datasources/subscriptions_remote_datasource.dart';
import '../../subscriptions/model/subscription_model.dart';
import '../model/pedigree_card_style_fields.dart';
import '../model/pedigree_report_background.dart';
import '../model/pedigree_report_template.dart';
import '../model/pedigree_style_parameter.dart';
import '../model/pedigree_text_style.dart';
import '../model/pedigrees_repository.dart';

enum PedigreeCertificateStatus { initial, loading, loaded, error }

/// One template row's preview state. [isSample] is true when this preview
/// was rendered with blank/sample data (the profile isn't entitled to this
/// template yet) and false when it was rendered with the real bird tree at
/// the chosen generation depth (the profile can already generate it for
/// real).
class TemplatePreview extends Equatable {
  final bool loading;
  final Uint8List? bytes;
  final String? error;
  final bool isSample;

  const TemplatePreview({
    this.loading = false,
    this.bytes,
    this.error,
    required this.isSample,
  });

  TemplatePreview copyWith({
    bool? loading,
    Uint8List? bytes,
    String? error,
    bool clearError = false,
  }) {
    return TemplatePreview(
      loading: loading ?? this.loading,
      bytes: bytes ?? this.bytes,
      error: clearError ? null : (error ?? this.error),
      isSample: isSample,
    );
  }

  @override
  List<Object?> get props => [loading, bytes, error, isSample];
}

class PedigreeCertificateState extends Equatable {
  final PedigreeCertificateStatus status;
  final List<PedigreeReportTemplate> templates;
  final SubscriptionModel? subscription;
  final String? loadError;
  final Map<int, TemplatePreview> previews;

  final bool generating;
  final Uint8List? generatedBytes;
  final String? generateError;

  // Style customization for the currently-selected shape/generation, loaded
  // on demand (see `pedigree_card_style_sheet.dart`) — kept separate from
  // `previews`/`generating` since it targets one shape at a time, not the
  // whole catalog.
  final bool styleCatalogLoading;
  final PedigreeStyleCatalog styleCatalog;
  final String? styleCatalogError;
  final Map<String, String> styleValues;

  // Whole-page certificate background of the subject bird, and whether an
  // upload/removal is in flight.
  final PedigreeReportBackground background;
  final bool backgroundBusy;

  const PedigreeCertificateState({
    this.status = PedigreeCertificateStatus.initial,
    this.templates = const [],
    this.subscription,
    this.loadError,
    this.previews = const {},
    this.generating = false,
    this.generatedBytes,
    this.generateError,
    this.styleCatalogLoading = false,
    this.styleCatalog = PedigreeStyleCatalog.empty,
    this.styleCatalogError,
    this.styleValues = const {},
    this.background = PedigreeReportBackground.none,
    this.backgroundBusy = false,
  });

  /// Whether [pdfId] is currently allowed by the loaded subscription —
  /// client-side only, for lock badges/upgrade prompts. The backend still
  /// enforces this for real on every generate call.
  bool allowsTemplate(int pdfId) {
    final sub = subscription;
    if (sub == null) return false;
    return sub.pedigreeUnlimited || sub.selectedTemplateIds.contains(pdfId);
  }

  PedigreeCertificateState copyWith({
    PedigreeCertificateStatus? status,
    List<PedigreeReportTemplate>? templates,
    SubscriptionModel? subscription,
    bool clearSubscription = false,
    String? loadError,
    Map<int, TemplatePreview>? previews,
    bool? generating,
    Uint8List? generatedBytes,
    bool clearGeneratedBytes = false,
    String? generateError,
    bool clearGenerateError = false,
    bool? styleCatalogLoading,
    PedigreeStyleCatalog? styleCatalog,
    String? styleCatalogError,
    bool clearStyleCatalogError = false,
    Map<String, String>? styleValues,
    PedigreeReportBackground? background,
    bool? backgroundBusy,
  }) {
    return PedigreeCertificateState(
      status: status ?? this.status,
      templates: templates ?? this.templates,
      subscription: clearSubscription
          ? null
          : (subscription ?? this.subscription),
      loadError: loadError ?? this.loadError,
      previews: previews ?? this.previews,
      generating: generating ?? this.generating,
      generatedBytes: clearGeneratedBytes
          ? null
          : (generatedBytes ?? this.generatedBytes),
      generateError: clearGenerateError
          ? null
          : (generateError ?? this.generateError),
      styleCatalogLoading: styleCatalogLoading ?? this.styleCatalogLoading,
      styleCatalog: styleCatalog ?? this.styleCatalog,
      styleCatalogError: clearStyleCatalogError
          ? null
          : (styleCatalogError ?? this.styleCatalogError),
      styleValues: styleValues ?? this.styleValues,
      background: background ?? this.background,
      backgroundBusy: backgroundBusy ?? this.backgroundBusy,
    );
  }

  @override
  List<Object?> get props => [
    status,
    templates,
    subscription,
    loadError,
    previews,
    generating,
    generatedBytes,
    generateError,
    styleCatalogLoading,
    styleCatalog,
    styleCatalogError,
    styleValues,
    background,
    backgroundBusy,
  ];
}

/// Drives both the template picker (real catalog + entitlement lock badges,
/// with every row auto-previewing) and the certificate preview (backend-
/// rendered PDF bytes for a chosen `pdf_id`).
class PedigreeCertificateCubit extends Cubit<PedigreeCertificateState> {
  final PedigreesRepository _pedigreesRepository;
  final SubscriptionsRemoteDataSource _subscriptionsDataSource;

  // Subject bird of the loaded tree — owner of `report_style` for cards with
  // no real bird.
  int? _styleBirdId;
  // Real bird shown at each tree position — owner of that card's colors.
  Map<String, int> _birdIdsByPosition = const {};

  PedigreeCertificateCubit({
    required PedigreesRepository pedigreesRepository,
    required SubscriptionsRemoteDataSource subscriptionsDataSource,
  }) : _pedigreesRepository = pedigreesRepository,
       _subscriptionsDataSource = subscriptionsDataSource,
       super(const PedigreeCertificateState());

  /// Loads the template catalog + subscription. Rows render collapsed —
  /// each template's preview is fetched lazily via [ensurePreviewLoaded]
  /// the first time its row is expanded, not eagerly for the whole catalog.
  Future<void> loadTemplates({
    required int subjectBirdId,
    required int generationDepth,
    Map<String, dynamic>? owner,
    Map<String, dynamic>? customization,
  }) async {
    emit(state.copyWith(status: PedigreeCertificateStatus.loading));
    List<PedigreeReportTemplate> templates = const [];
    SubscriptionModel? subscription;
    String? loadError;

    final templatesEither = await _pedigreesRepository.fetchReportTemplates();
    templatesEither.fold((failure) => loadError = failure.message, (v) {
      templates = v;
    });

    try {
      subscription = await _subscriptionsDataSource.fetchActiveSubscription();
    } catch (_) {
      subscription = null;
    }

    emit(
      state.copyWith(
        status: PedigreeCertificateStatus.loaded,
        templates: templates,
        subscription: subscription,
        clearSubscription: subscription == null,
        loadError: loadError,
      ),
    );
  }

  /// Kicks off one template's preview render the first time its row is
  /// expanded: entitled templates render the real bird tree at
  /// [generationDepth] (same payload shape as [generate]); locked templates
  /// fall back to the free blank/sample-data preview. A no-op if that
  /// template's preview was already requested (loading, loaded, or errored).
  Future<void> ensurePreviewLoaded({
    required PedigreeReportTemplate template,
    required int subjectBirdId,
    required int generationDepth,
    Map<String, dynamic>? owner,
    Map<String, dynamic>? customization,
  }) async {
    if (state.previews.containsKey(template.pdfId)) return;
    emit(
      state.copyWith(
        previews: {
          ...state.previews,
          template.pdfId: TemplatePreview(
            loading: true,
            isSample: !state.allowsTemplate(template.pdfId),
          ),
        },
      ),
    );
    await _loadOnePreview(
      template: template,
      subjectBirdId: subjectBirdId,
      generationDepth: generationDepth,
      owner: owner,
      customization: customization,
    );
  }

  /// Re-runs the preview render for one template row (e.g. after a
  /// transient provider error).
  Future<void> retryPreview({
    required PedigreeReportTemplate template,
    required int subjectBirdId,
    required int generationDepth,
    Map<String, dynamic>? owner,
    Map<String, dynamic>? customization,
  }) async {
    emit(
      state.copyWith(
        previews: {
          ...state.previews,
          template.pdfId: TemplatePreview(
            loading: true,
            isSample: !state.allowsTemplate(template.pdfId),
          ),
        },
      ),
    );
    await _loadOnePreview(
      template: template,
      subjectBirdId: subjectBirdId,
      generationDepth: generationDepth,
      owner: owner,
      customization: customization,
    );
  }

  Future<void> _loadOnePreview({
    required PedigreeReportTemplate template,
    required int subjectBirdId,
    required int generationDepth,
    Map<String, dynamic>? owner,
    Map<String, dynamic>? customization,
  }) async {
    final isSample = !state.allowsTemplate(template.pdfId);
    // [generationDepth] is in this screen's own tree convention (0 = subject,
    // 1 = parents, 2 = grandparents, ...) but the provider's generation_depth
    // counts total levels with the subject at depth 1 (so depth 2 = subject +
    // parents only, no grandparents) — the +1 translates between the two so
    // "up to generation N" here actually renders generation N, not N-1.
    final clampedDepth = template.clampGeneration(generationDepth + 1);

    final result = isSample
        ? await _pedigreesRepository.previewReportTemplate(
            pdfId: template.pdfId,
            generationDepth: clampedDepth,
          )
        : await _pedigreesRepository.generateReport({
            'subject_bird_id': subjectBirdId,
            'pdf_id': template.pdfId,
            'generation_depth': clampedDepth,
            'report': {'parameters': {}},
            'owner': ?owner,
            'customization': ?customization,
          });

    // The picker may have been rebuilt (or the row's entitlement changed)
    // since this request started — only apply the result if the entry is
    // still the one we kicked off.
    final current = state.previews[template.pdfId];
    if (current == null || !current.loading) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          previews: {
            ...state.previews,
            template.pdfId: current.copyWith(
              loading: false,
              error: failure.message,
            ),
          },
        ),
      ),
      (bytes) => emit(
        state.copyWith(
          previews: {
            ...state.previews,
            template.pdfId: current.copyWith(
              loading: false,
              bytes: bytes,
              clearError: true,
            ),
          },
        ),
      ),
    );
  }

  Future<void> generate({
    required int pdfId,
    required int subjectBirdId,
    required int generationDepth,
    required List<int> supportedGenerations,
    Map<String, dynamic>? owner,
    Map<String, dynamic>? customization,
    String? templateName,
    Map<String, String>? styleValues,
  }) async {
    emit(
      state.copyWith(
        generating: true,
        clearGenerateError: true,
        clearGeneratedBytes: true,
      ),
    );
    // [generationDepth] is in this screen's own tree convention (0 = subject,
    // 1 = parents, 2 = grandparents, ...) but the provider's generation_depth
    // counts total levels with the subject at depth 1 (so depth 2 = subject +
    // parents only, no grandparents) — the +1 translates between the two so
    // "up to generation N" here actually renders generation N, not N-1.
    // Then clamped to this specific template's own supported range (same
    // logic the preview uses) rather than just floored to 2 — a template
    // whose real minimum is above 2 would otherwise still reach the
    // provider with an unsupported depth and 400, even though PPW itself
    // now also rejects that server-side with a clearer error.
    final clampedDepth = PedigreeReportTemplate.clampToGenerations(
      supportedGenerations,
      generationDepth + 1,
    );
    final result = await _pedigreesRepository.generateReport({
      'subject_bird_id': subjectBirdId,
      'pdf_id': pdfId,
      'generation_depth': clampedDepth,
      // Style parameters only — bird ring numbers/names/descriptions are
      // authoritative server-side and are never sent from here.
      'report': {'parameters': styleValues ?? const {}},
      'owner': ?owner,
      'customization': ?customization,
      // This is the real preview/download screen (as opposed to the
      // template picker's auto-preview thumbnails), so it's the one call
      // site allowed to log a PedigreeGeneratedCertificate history row.
      'record_history': true,
      'template_name': ?templateName,
    });
    result.fold(
      (failure) => emit(
        state.copyWith(generating: false, generateError: failure.message),
      ),
      (bytes) => emit(state.copyWith(generating: false, generatedBytes: bytes)),
    );
  }

  /// Loads the provider's stylable color/shape parameters for one
  /// shape/generation combo, then the saved card colors as starting values:
  /// every real bird in [birdIdsByPosition] brings its own colors (backend
  /// `card_style`), so a bird colored once looks the same as father,
  /// grandfather or subject in any tree. Cards with no real bird (scanned
  /// ancestors) use the subject [birdId]'s per-position `report_style`.
  Future<void> loadStyleParameters({
    required int shape,
    required int generation,
    int? birdId,
    Map<String, int> birdIdsByPosition = const {},
    Map<String, String> initialValues = const {},
  }) async {
    _styleBirdId = birdId;
    _birdIdsByPosition = birdIdsByPosition;
    emit(
      state.copyWith(
        styleCatalogLoading: true,
        clearStyleCatalogError: true,
        styleValues: initialValues,
      ),
    );
    final reportStyleFuture = birdId == null
        ? null
        : _pedigreesRepository.fetchBirdReportStyle(birdId);
    final cardStylesFuture = _pedigreesRepository.fetchBirdCardStyles(
      birdIdsByPosition.values.toSet().toList(),
    );
    final backgroundFuture = birdId == null
        ? null
        : _pedigreesRepository.fetchBirdReportBackground(birdId);
    final result = await _pedigreesRepository.fetchStyleParameters(
      shape: shape,
      generation: generation,
    );
    // A failed read just starts from the template defaults — the user can
    // still customize and save; it must not block the review.
    final reportStyle = reportStyleFuture == null
        ? const <String, String>{}
        : (await reportStyleFuture).getOrElse(() => const {});
    final cardStyles = (await cardStylesFuture).getOrElse(() => const {});
    final background = backgroundFuture == null
        ? PedigreeReportBackground.none
        : (await backgroundFuture).getOrElse(
            () => PedigreeReportBackground.none,
          );
    if (_styleBirdId == birdId) {
      emit(
        state.copyWith(
          background: background,
          styleValues: {
            ..._withoutBirdPositions(
              PedigreeTextStyleKeys.clampToRanges(reportStyle),
            ),
            for (final entry in birdIdsByPosition.entries)
              ...PedigreeBirdCardStyleMapper.toPositionKeys(
                entry.key,
                cardStyles[entry.value] ?? const {},
              ),
            ...initialValues,
          },
        ),
      );
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          styleCatalogLoading: false,
          styleCatalog: PedigreeStyleCatalog.empty,
          styleCatalogError: failure.message,
        ),
      ),
      (catalog) => emit(
        state.copyWith(styleCatalogLoading: false, styleCatalog: catalog),
      ),
    );
  }

  /// Persists the colors of the card at [position]. A real bird saves them
  /// as its own `card_style`, and every other card of the same bird in this
  /// tree updates to match. A card with no real bird saves into the subject's
  /// per-position `report_style`. Returns the failure message, or null.
  Future<String?> saveStyleValues(String position) async {
    final cardBirdId = _birdIdsByPosition[position];
    if (cardBirdId != null) {
      final cardStyle = PedigreeBirdCardStyleMapper.fromPositionKeys(
        position,
        state.styleValues,
      );
      final result = await _pedigreesRepository.saveBirdCardStyle(
        cardBirdId,
        cardStyle,
      );
      final cardError = result.fold((failure) => failure.message, (saved) {
        _applyBirdCardStyle(cardBirdId, saved);
        return null;
      });
      if (cardError != null) return cardError;
      // The text styling (font, size, alignment...) of a card is not part of
      // the bird's own colors; it rides on the subject's per-position style.
      final subjectId = _styleBirdId;
      if (subjectId == null) return null;
      final textResult = await _pedigreesRepository.saveBirdReportStyle(
        subjectId,
        _withoutBirdPositions(state.styleValues),
      );
      return textResult.fold((failure) => failure.message, (_) => null);
    }
    final subjectBirdId = _styleBirdId;
    if (subjectBirdId == null) return null;
    final result = await _pedigreesRepository.saveBirdReportStyle(
      subjectBirdId,
      _withoutBirdPositions(state.styleValues),
    );
    return result.fold((failure) => failure.message, (_) => null);
  }

  // Re-applies one bird's saved colors to every position it holds in the
  // tree (a bird can appear twice, e.g. in line breeding).
  void _applyBirdCardStyle(int birdId, Map<String, String> cardStyle) {
    final next = {...state.styleValues};
    _birdIdsByPosition.forEach((position, id) {
      if (id != birdId) return;
      next.removeWhere(
        (key, _) =>
            PedigreeBirdCardStyleMapper.positionKeys(position).contains(key),
      );
      next.addAll(
        PedigreeBirdCardStyleMapper.toPositionKeys(position, cardStyle),
      );
    });
    emit(state.copyWith(styleValues: next));
  }

  // Keys of cards held by a real bird are owned by that bird's own
  // `card_style`, never by the subject's per-position `report_style`.
  Map<String, String> _withoutBirdPositions(Map<String, String> values) {
    final birdKeys = {
      for (final position in _birdIdsByPosition.keys)
        ...PedigreeBirdCardStyleMapper.positionKeys(position),
    };
    return {
      for (final entry in values.entries)
        if (!birdKeys.contains(entry.key)) entry.key: entry.value,
    };
  }

  /// Points the cubit at [birdId]'s certificate without loading a template's
  /// style catalog — for screens (like the preview) that only manage the page
  /// background. [initialValues] are the style values already in use.
  Future<void> bindSubject({
    required int birdId,
    Map<String, String> initialValues = const {},
  }) async {
    _styleBirdId = birdId;
    _birdIdsByPosition = const {};
    emit(state.copyWith(styleValues: initialValues));
    final result = await _pedigreesRepository.fetchBirdReportBackground(birdId);
    if (_styleBirdId != birdId) return;
    result.fold(
      (_) {},
      (background) => emit(state.copyWith(background: background)),
    );
  }

  /// Saves the page background opacity currently in [PedigreeCertificateState
  /// .styleValues] on the subject bird. Reads the saved style first and only
  /// touches the opacity key, because saving replaces the whole style map.
  /// Returns the failure message, or null.
  Future<String?> saveBackgroundOpacity() async {
    final subjectBirdId = _styleBirdId;
    if (subjectBirdId == null) return null;
    final saved = await _pedigreesRepository.fetchBirdReportStyle(
      subjectBirdId,
    );
    final current = saved.fold<Map<String, String>?>((_) => null, (v) => v);
    if (current == null) {
      return saved.fold((failure) => failure.message, (_) => null);
    }
    final next = {...current};
    final opacity = state.styleValues[kPedigreeBackgroundOpacityKey];
    if (opacity == null) {
      next.remove(kPedigreeBackgroundOpacityKey);
    } else {
      next[kPedigreeBackgroundOpacityKey] = opacity;
    }
    final result = await _pedigreesRepository.saveBirdReportStyle(
      subjectBirdId,
      next,
    );
    return result.fold((failure) => failure.message, (_) => null);
  }

  /// Uploads [file] as the subject's page background. Returns the failure
  /// message, or null.
  Future<String?> uploadBackground(XFile file) async {
    final subjectBirdId = _styleBirdId;
    if (subjectBirdId == null || state.backgroundBusy) return null;
    emit(state.copyWith(backgroundBusy: true));
    final result = await _pedigreesRepository.uploadBirdReportBackground(
      subjectBirdId,
      file,
    );
    return result.fold(
      (failure) {
        emit(state.copyWith(backgroundBusy: false));
        return failure.message;
      },
      (background) {
        emit(state.copyWith(backgroundBusy: false, background: background));
        return null;
      },
    );
  }

  /// Removes the subject's page background and its saved opacity. Returns the
  /// failure message, or null.
  Future<String?> removeBackground() async {
    final subjectBirdId = _styleBirdId;
    if (subjectBirdId == null || state.backgroundBusy) return null;
    emit(state.copyWith(backgroundBusy: true));
    final result = await _pedigreesRepository.deleteBirdReportBackground(
      subjectBirdId,
    );
    return result.fold(
      (failure) {
        emit(state.copyWith(backgroundBusy: false));
        return failure.message;
      },
      (background) {
        final next = {...state.styleValues}
          ..remove(kPedigreeBackgroundOpacityKey);
        emit(
          state.copyWith(
            backgroundBusy: false,
            background: background,
            styleValues: next,
          ),
        );
        return null;
      },
    );
  }

  /// Sets [key] to [value], or — if [value] is empty — removes it, which
  /// means "use the provider template's default", not "send an empty
  /// string" (an unset key is simply never sent in the generate payload).
  void updateStyleValue(String key, String value) {
    final next = {...state.styleValues};
    if (value.isEmpty) {
      next.remove(key);
    } else {
      next[key] = value;
    }
    emit(state.copyWith(styleValues: next));
  }

  /// Simple-mode "apply to all" — sets (or, for an empty [value], clears)
  /// every field's [role] key (e.g. every text color) in one action.
  void applyRoleToAll(PedigreeStyleRole role, String value) {
    final keys = state.styleCatalog.keysForRole(role);
    if (keys.isEmpty) return;
    final next = {...state.styleValues};
    for (final key in keys) {
      if (value.isEmpty) {
        next.remove(key);
      } else {
        next[key] = value;
      }
    }
    emit(state.copyWith(styleValues: next));
  }
}
