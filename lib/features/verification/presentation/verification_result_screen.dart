import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/tts_audio_service.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../expiry/presentation/inventory_medicine_form_screen.dart';
import '../../ocr/domain/ocr_scan_result.dart';
import '../domain/verification_models.dart';
import 'widgets/audio_playback_bar.dart';

/// Detailed verification result screen with multilingual UI (English, Hindi,
/// Marathi), offline Text-to-Speech controls (Play/Pause/Stop/Replay), and
/// role-based guidance for Pharmacists, ASHA Workers, and Shopkeepers.
class VerificationResultScreen extends ConsumerStatefulWidget {
  const VerificationResultScreen({
    super.key,
    required this.result,
    this.detailsOnlyNote,
    this.audioService,
    this.autoPlayOverride,
  });

  final MedicineVerificationResult result;
  final String? detailsOnlyNote;

  /// Optional injectable service for deterministic widget testing.
  final TtsAudioService? audioService;

  /// Optional override controlling auto-read on screen open.
  final bool? autoPlayOverride;

  @override
  ConsumerState<VerificationResultScreen> createState() =>
      _VerificationResultScreenState();
}

class _VerificationResultScreenState
    extends ConsumerState<VerificationResultScreen> {
  late final TtsAudioService _audioService;
  late final bool _ownsAudioService;

  @override
  void initState() {
    super.initState();
    if (widget.audioService != null) {
      _audioService = widget.audioService!;
      _ownsAudioService = false;
    } else {
      _audioService = TtsAudioService();
      _ownsAudioService = true;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final shouldAutoRead =
          widget.autoPlayOverride ?? ref.read(autoReadAudioProvider) == true;
      if (shouldAutoRead) {
        _playCurrentResult();
      }
    });
  }

  @override
  void dispose() {
    if (_ownsAudioService) {
      _audioService.dispose();
    } else {
      _audioService.stop();
    }
    super.dispose();
  }

  Future<void> _playCurrentResult() async {
    final language = ref.read(appLanguageProvider);
    final role = ref.read(guidanceRoleProvider);
    final strings = AppStrings.forLanguage(language);
    final enStrings = AppStrings.forLanguage(AppLanguage.english);

    final primarySpeech = TtsAudioService.buildVerificationSpeech(
      result: widget.result,
      strings: strings,
      role: role,
    );
    final englishFallbackSpeech = TtsAudioService.buildVerificationSpeech(
      result: widget.result,
      strings: enStrings,
      role: role,
    );

    await _audioService.play(
      text: primarySpeech,
      language: language,
      fallbackText: englishFallbackSpeech,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final result = widget.result;
    final candidate = result.primaryCandidate;
    final language = ref.watch(appLanguageProvider);
    final role = ref.watch(guidanceRoleProvider);
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.verificationResultTitle),
        actions: [
          PopupMenuButton<AppLanguage>(
            tooltip: strings.selectLanguage,
            initialValue: language,
            icon: const Icon(Icons.translate_rounded, size: 22),
            onSelected: (selected) async {
              await ref.read(appLanguageProvider.notifier).setLanguage(selected);
              if (mounted &&
                  _audioService.status.playbackState ==
                      AudioPlaybackState.playing) {
                await _playCurrentResult();
              }
            },
            itemBuilder: (_) => AppLanguage.values
                .map(
                  (lang) => PopupMenuItem(
                    value: lang,
                    child: Text(
                      lang == AppLanguage.english
                          ? lang.nativeName
                          : '${lang.nativeName} (${lang.englishName})',
                      style: TextStyle(
                        fontWeight: lang == language
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatusHero(textTheme, result, strings),
                    const SizedBox(height: 12),
                    ValueListenableBuilder<AudioServiceStatus>(
                      valueListenable: _audioService.statusNotifier,
                      builder: (_, status, _) => AudioPlaybackBar(
                        status: status,
                        strings: strings,
                        onPlay: _playCurrentResult,
                        onPause: _audioService.pause,
                        onStop: _audioService.stop,
                        onReplay: _audioService.replay,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildExplanationCard(textTheme, result, strings),
                    const SizedBox(height: 14),
                    _buildRoleGuidanceCard(textTheme, result, role, strings),
                    const SizedBox(height: 14),
                    _buildMedicineDetailsCard(textTheme, result.query, strings),
                    if (candidate != null) ...[
                      const SizedBox(height: 14),
                      _buildMatchingBreakdownCard(
                        textTheme,
                        candidate,
                        strings,
                      ),
                      const SizedBox(height: 14),
                      _buildAlertSourceCard(
                        textTheme,
                        candidate.record,
                        strings,
                      ),
                    ],
                    if (result.otherCandidates.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _buildOtherCandidatesCard(
                        textTheme,
                        result.otherCandidates,
                        strings,
                      ),
                    ],
                    const SizedBox(height: 14),
                    _buildDatasetFooter(textTheme, result),
                    if (widget.detailsOnlyNote != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        widget.detailsOnlyNote!,
                        style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _audioService.stop();
                        final q = result.query;
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => InventoryMedicineFormScreen(
                              initialScan: VerifiedMedicineScan(
                                medicineName: q.medicineName,
                                batchNumber: q.batchNumber,
                                manufacturer: q.manufacturer,
                                mfgDateText: q.mfgDateText,
                                expDateText: q.expiryDateText,
                                expDate: q.expiryDate,
                              ),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.inventory_2_outlined, size: 18),
                      label: Text(context.l10n.expirySaveToInventory),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        _audioService.stop();
                        Navigator.of(context).pop();
                      },
                      child: Text(strings.doneScanAgain),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHero(
    TextTheme textTheme,
    MedicineVerificationResult result,
    AppStrings strings,
  ) {
    final (bg, fg, icon) = switch (result.status) {
      VerificationStatus.match => (
          AppColors.errorBackground,
          AppColors.error,
          Icons.gpp_bad_outlined,
        ),
      VerificationStatus.nearMatch => (
          AppColors.warningBackground,
          AppColors.warning,
          Icons.warning_amber_rounded,
        ),
      VerificationStatus.notListed => (
          AppColors.surface,
          AppColors.textPrimary,
          Icons.help_outline_rounded,
        ),
    };

    final borderColor = result.status == VerificationStatus.notListed
        ? AppColors.border
        : fg.withValues(alpha: 0.45);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1.4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.statusLabel(result.status),
                  style: textTheme.headlineSmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  strings.statusSubtitle(result.status),
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: result.status == VerificationStatus.notListed
                        ? AppColors.textPrimary
                        : fg,
                  ),
                ),
                if (result.isSampleDataset) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warningBackground,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      strings.sampleDatasetWarningBadge,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExplanationCard(
    TextTheme textTheme,
    MedicineVerificationResult result,
    AppStrings strings,
  ) {
    final localizedSummary = strings.resultSummaryGuidance(
      result.status,
      isSample: result.isSampleDataset,
    );

    return _SectionCard(
      title: strings.whyResultProduced,
      icon: Icons.info_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizedSummary,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 13.5,
              height: 1.45,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (strings.language == AppLanguage.english &&
              result.explanation.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              result.explanation,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 12.5,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRoleGuidanceCard(
    TextTheme textTheme,
    MedicineVerificationResult result,
    GuidanceRole activeRole,
    AppStrings strings,
  ) {
    final steps = strings.roleSpecificSteps(result.status, activeRole);

    return _SectionCard(
      title: strings.roleGuidanceTitle,
      icon: Icons.checklist_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: GuidanceRole.values.map((role) {
              final selected = role == activeRole;
              return ChoiceChip(
                label: Text(strings.roleLabel(role)),
                selected: selected,
                visualDensity: VisualDensity.compact,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.background,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
                side: BorderSide(
                  color: selected ? AppColors.primary : AppColors.border,
                ),
                onSelected: (_) {
                  ref.read(guidanceRoleProvider.notifier).setRole(role);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Text(
            strings.recommendedNextSteps,
            style: textTheme.titleMedium?.copyWith(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          for (final step in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 5),
                    child: Icon(
                      Icons.circle,
                      size: 6,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      step,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 13.5,
                        height: 1.4,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMedicineDetailsCard(
    TextTheme textTheme,
    MedicineVerificationQuery query,
    AppStrings strings,
  ) {
    return _SectionCard(
      title: strings.medicineDetailsChecked,
      icon: Icons.medication_outlined,
      child: Column(
        children: [
          _KeyValueRow(
            label: strings.medicineNameLabel,
            value: query.medicineName.trim().isEmpty
                ? strings.notProvided
                : query.medicineName.trim(),
          ),
          _KeyValueRow(
            label: strings.batchNumberLabel,
            value: query.batchNumber.trim().isEmpty
                ? strings.notProvided
                : query.batchNumber.trim().toUpperCase(),
            boldValue: true,
          ),
          _KeyValueRow(
            label: strings.manufacturerLabel,
            value: query.manufacturer.trim().isEmpty
                ? strings.notProvided
                : query.manufacturer.trim(),
          ),
          if (query.mfgDateText.trim().isNotEmpty)
            _KeyValueRow(
              label: strings.mfgDateLabel,
              value: query.mfgDateText.trim(),
            ),
          _KeyValueRow(
            label: strings.expDateLabel,
            value: query.expiryDateText.trim().isEmpty
                ? strings.notProvided
                : query.expiryDateText.trim(),
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildMatchingBreakdownCard(
    TextTheme textTheme,
    AlertMatchCandidate candidate,
    AppStrings strings,
  ) {
    return _SectionCard(
      title: strings.matchingInformation,
      icon: Icons.compare_arrows_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < candidate.fieldDetails.length; i++) ...[
            _FieldMatchTile(detail: candidate.fieldDetails[i]),
            if (i < candidate.fieldDetails.length - 1)
              const Divider(height: 18, thickness: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }

  Widget _buildAlertSourceCard(
    TextTheme textTheme,
    MedicineAlertRecord record,
    AppStrings strings,
  ) {
    return _SectionCard(
      title: strings.alertRecordSource,
      icon: Icons.source_outlined,
      child: Column(
        children: [
          _KeyValueRow(label: context.l10n.vrAlertType, value: record.alertType),
          _KeyValueRow(label: context.l10n.vrAlertDate, value: record.alertDate),
          _KeyValueRow(
            label: context.l10n.pdfSourceOrgLabel,
            value: record.sourceOrganisation,
          ),
          _KeyValueRow(label: context.l10n.alertSourceDocLabel, value: record.sourceDocument),
          if (record.sourceDocumentUrl != null &&
              record.sourceDocumentUrl!.trim().isNotEmpty)
            _KeyValueRow(
              label: context.l10n.pdfSummarySourceUrl,
              value: record.sourceDocumentUrl!,
            ),
          if (record.state != null && record.state!.trim().isNotEmpty)
            _KeyValueRow(label: context.l10n.pdfStateLabel, value: record.state!),
          _KeyValueRow(
            label: context.l10n.vrRecordBatch,
            value: record.batchNumber,
            boldValue: true,
          ),
          _KeyValueRow(
            label: context.l10n.vrRecordMedicine,
            value: record.medicineName,
          ),
          _KeyValueRow(
            label: context.l10n.vrRecordManufacturer,
            value: record.manufacturer.isEmpty
                ? context.l10n.vrNotListedInRecord
                : record.manufacturer,
          ),
          if (record.mfgDate != null && record.mfgDate!.trim().isNotEmpty)
            _KeyValueRow(label: context.l10n.vrRecordMfg, value: record.mfgDate!),
          if (record.expiryDate != null && record.expiryDate!.trim().isNotEmpty)
            _KeyValueRow(label: context.l10n.vrRecordExp, value: record.expiryDate!),
          if (record.recordStatus == 'incomplete_review')
            _KeyValueRow(
              label: context.l10n.vrRecordStatus,
              value: context.l10n.vrIncompleteStatus,
              valueColor: AppColors.warning,
            ),
          if (record.allergyFlag.isNotEmpty && record.allergyFlag != 'None')
            _KeyValueRow(
              label: context.l10n.vrAllergyFlag,
              value: record.allergyFlag,
              valueColor: AppColors.warning,
            ),
          _KeyValueRow(
            label: context.l10n.vrAdditionalInfo,
            value: record.additionalInfo ?? context.l10n.commonNoneProvided,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildOtherCandidatesCard(
    TextTheme textTheme,
    List<AlertMatchCandidate> others,
    AppStrings strings,
  ) {
    return _SectionCard(
      title: strings.otherPotentialMatches,
      icon: Icons.list_alt_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < others.length; i++) ...[
            Text(
              '${others[i].record.medicineName} · ${others[i].record.batchNumber}',
              style: textTheme.titleMedium?.copyWith(fontSize: 13.5),
            ),
            const SizedBox(height: 2),
            Text(
              others[i].summaryReason,
              style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
            ),
            if (i < others.length - 1)
              const Divider(height: 16, thickness: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }

  Widget _buildDatasetFooter(
    TextTheme textTheme,
    MedicineVerificationResult result,
  ) {
    return Row(
      children: [
        const Icon(
          Icons.wifi_off_rounded,
          size: 14,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            context.l10n.vrDatasetFooter(
              result.totalRecordsChecked,
              result.datasetVersion,
            ),
            style: textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.label,
    required this.value,
    this.boldValue = false,
    this.valueColor,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool boldValue;
  final Color? valueColor;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 122,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: boldValue ? FontWeight.w700 : FontWeight.w500,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldMatchTile extends StatelessWidget {
  const _FieldMatchTile({required this.detail});

  final FieldMatchDetail detail;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (detail.quality) {
      FieldMatchQuality.exact ||
      FieldMatchQuality.normalizedExact => (
          AppColors.primaryLight,
          AppColors.primary,
        ),
      FieldMatchQuality.ocrConfused ||
      FieldMatchQuality.fuzzy => (
          AppColors.warningBackground,
          AppColors.warning,
        ),
      FieldMatchQuality.mismatch => (
          AppColors.errorBackground,
          AppColors.error,
        ),
      FieldMatchQuality.missingInput ||
      FieldMatchQuality.missingRecord => (
          AppColors.background,
          AppColors.textSecondary,
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                detail.fieldName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                detail.quality.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.vrScannedVsRecord(
            detail.inputValue.isEmpty ? '—' : detail.inputValue,
            detail.recordValue.isEmpty ? '—' : detail.recordValue,
          ),
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          detail.explanation,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
