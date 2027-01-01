import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/ocr_scan_result.dart';

/// Editable verification form displayed after on-device OCR extracts fields
/// from a captured or selected medicine package image.
///
/// Pops with a [VerifiedMedicineScan] when the user taps **Verify medicine**,
/// or `null` when the user taps **Rescan** / back.
class VerifyScanScreen extends StatefulWidget {
  const VerifyScanScreen({
    super.key,
    required this.extractedData,
    this.imagePath,
    this.strings,
  });

  final OcrExtractedData extractedData;
  final String? imagePath;
  final AppStrings? strings;

  @override
  State<VerifyScanScreen> createState() => _VerifyScanScreenState();
}

class _VerifyScanScreenState extends State<VerifyScanScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _medicineNameController;
  late final TextEditingController _batchController;
  late final TextEditingController _mfgController;
  late final TextEditingController _expController;
  late final TextEditingController _manufacturerController;

  DateTime? _mfgDate;
  DateTime? _expDate;

  @override
  void initState() {
    super.initState();
    final data = widget.extractedData;
    _medicineNameController =
        TextEditingController(text: data.medicineName.value ?? '');
    _batchController =
        TextEditingController(text: data.batchNumber.value ?? '');
    _mfgController =
        TextEditingController(text: data.mfgDate.value?.displayText ?? '');
    _expController =
        TextEditingController(text: data.expDate.value?.displayText ?? '');
    _manufacturerController =
        TextEditingController(text: data.manufacturer.value ?? '');
    _mfgDate = data.mfgDate.value?.date;
    _expDate = data.expDate.value?.date;
  }

  @override
  void dispose() {
    _medicineNameController.dispose();
    _batchController.dispose();
    _mfgController.dispose();
    _expController.dispose();
    _manufacturerController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isExpiry}) async {
    final now = DateTime.now();
    final current = isExpiry ? _expDate : _mfgDate;
    final initial = current ??
        (isExpiry
            ? now.add(const Duration(days: 365))
            : now.subtract(const Duration(days: 180)));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(DateTime(2000))
          ? DateTime(2000)
          : (initial.isAfter(DateTime(2045)) ? DateTime(2045) : initial),
      firstDate: DateTime(2000),
      lastDate: DateTime(2045),
      helpText: isExpiry ? 'Select expiry date' : 'Select manufacturing date',
    );
    if (picked == null || !mounted) return;

    final dd = picked.day.toString().padLeft(2, '0');
    final mm = picked.month.toString().padLeft(2, '0');
    final formatted = '$dd/$mm/${picked.year}';

    setState(() {
      if (isExpiry) {
        _expDate = picked;
        _expController.text = formatted;
      } else {
        _mfgDate = picked;
        _mfgController.text = formatted;
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final mfgText = _mfgController.text.trim();
    final expText = _expController.text.trim();

    Navigator.of(context).pop(
      VerifiedMedicineScan(
        medicineName: _medicineNameController.text.trim(),
        batchNumber: _batchController.text.trim().toUpperCase(),
        mfgDateText: mfgText,
        expDateText: expText,
        manufacturer: _manufacturerController.text.trim(),
        mfgDate: _tryParseUserDate(mfgText, isExpiry: false) ?? _mfgDate,
        expDate: _tryParseUserDate(expText, isExpiry: true) ?? _expDate,
        rawOcrText: widget.extractedData.rawText,
      ),
    );
  }

  /// Parses manually typed `MM/YYYY` or `DD/MM/YYYY` text so edits stay synced
  /// with date objects without rejecting flexible formats.
  DateTime? _tryParseUserDate(String text, {required bool isExpiry}) {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return null;

    final dmy = RegExp(r'^(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{4})$').firstMatch(cleaned);
    if (dmy != null) {
      final d = int.tryParse(dmy.group(1)!);
      final m = int.tryParse(dmy.group(2)!);
      final y = int.tryParse(dmy.group(3)!);
      if (d != null && m != null && y != null && m >= 1 && m <= 12) {
        final maxDay = DateTime(y, m + 1, 0).day;
        if (d >= 1 && d <= maxDay) return DateTime(y, m, d);
      }
    }

    final my = RegExp(r'^(\d{1,2})[/\-.](\d{4})$').firstMatch(cleaned);
    if (my != null) {
      final m = int.tryParse(my.group(1)!);
      final y = int.tryParse(my.group(2)!);
      if (m != null && y != null && m >= 1 && m <= 12) {
        final day = isExpiry ? DateTime(y, m + 1, 0).day : 1;
        return DateTime(y, m, day);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final data = widget.extractedData;
    final reviewCount = data.fieldsNeedingReviewCount;
    final strings =
        widget.strings ?? AppStrings.forLanguage(AppLanguage.english);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.reviewScannedTitle),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildScanHeader(textTheme, data),
                      const SizedBox(height: 12),
                      _buildSummaryBanner(textTheme, reviewCount, data.warnings),
                      const SizedBox(height: 18),
                      _buildEditableField(
                        textTheme: textTheme,
                        label: strings.medicineNameLabel,
                        field: data.medicineName,
                        controller: _medicineNameController,
                        hintText: 'e.g. Ceftrilax 250',
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _buildEditableField(
                        textTheme: textTheme,
                        label: '${strings.batchNumberLabel} *',
                        field: data.batchNumber,
                        controller: _batchController,
                        hintText: 'e.g. KVR-2409A',
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.next,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Batch number is required for verification.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _buildEditableField(
                        textTheme: textTheme,
                        label: strings.mfgDateLabel,
                        field: data.mfgDate,
                        controller: _mfgController,
                        hintText: 'MM/YYYY or DD/MM/YYYY',
                        textInputAction: TextInputAction.next,
                        suffixIcon: IconButton(
                          tooltip: 'Pick manufacturing date',
                          icon: const Icon(Icons.calendar_today_outlined, size: 20),
                          onPressed: () => _pickDate(isExpiry: false),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildEditableField(
                        textTheme: textTheme,
                        label: strings.expDateLabel,
                        field: data.expDate,
                        controller: _expController,
                        hintText: 'MM/YYYY or DD/MM/YYYY',
                        textInputAction: TextInputAction.next,
                        suffixIcon: IconButton(
                          tooltip: 'Pick expiry date',
                          icon: const Icon(Icons.calendar_today_outlined, size: 20),
                          onPressed: () => _pickDate(isExpiry: true),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildEditableField(
                        textTheme: textTheme,
                        label: strings.manufacturerLabel,
                        field: data.manufacturer,
                        controller: _manufacturerController,
                        hintText: 'e.g. Kaveri Formulations',
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                      ),
                      const SizedBox(height: 18),
                      _buildRawTextSection(textTheme, data.rawText),
                    ],
                  ),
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
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(strings.rescan),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: Text(strings.verifyMedicine),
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

  Widget _buildScanHeader(TextTheme textTheme, OcrExtractedData data) {
    final imageFile =
        widget.imagePath != null ? File(widget.imagePath!) : null;
    final hasImage = imageFile != null && imageFile.existsSync();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          if (hasImage)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.file(
                imageFile,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
              ),
            )
          else
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.document_scanner_outlined,
                color: AppColors.primary,
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'On-device OCR complete',
                  style: textTheme.titleMedium?.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _MetaChip(
                      icon: Icons.wifi_off_rounded,
                      label: 'Offline',
                    ),
                    _MetaChip(
                      icon: Icons.inventory_2_outlined,
                      label: data.packagingFormat.label,
                    ),
                    if (data.processingMs > 0)
                      _MetaChip(
                        icon: Icons.speed_rounded,
                        label: '${(data.processingMs / 1000).toStringAsFixed(1)}s',
                      ),
                    if (data.appliedRotationDegrees != 0)
                      _MetaChip(
                        icon: Icons.rotate_right_rounded,
                        label: '${data.appliedRotationDegrees}°',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBanner(
    TextTheme textTheme,
    int reviewCount,
    List<String> warnings,
  ) {
    final needsAttention = reviewCount > 0 || warnings.isNotEmpty;
    final bgColor =
        needsAttention ? AppColors.warningBackground : AppColors.primaryLight;
    final accentColor = needsAttention ? AppColors.warning : AppColors.primary;
    final icon = needsAttention
        ? Icons.warning_amber_rounded
        : Icons.verified_outlined;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  needsAttention
                      ? '$reviewCount ${reviewCount == 1 ? 'field needs' : 'fields need'} manual review before verifying'
                      : 'All fields read with high confidence — please confirm',
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 13,
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (warnings.isNotEmpty) ...[
            const SizedBox(height: 6),
            for (final warning in warnings)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '• $warning',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildEditableField<T>({
    required TextTheme textTheme,
    required String label,
    required ExtractedField<T> field,
    required TextEditingController controller,
    required String hintText,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextInputAction textInputAction = TextInputAction.next,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    final badge = _ConfidenceBadge(field: field);
    final isLowOrMissing = field.needsManualVerification;
    final fillColor = switch (field.level) {
      OcrConfidenceLevel.missing => AppColors.errorBackground.withValues(alpha: 0.35),
      OcrConfidenceLevel.low => AppColors.warningBackground.withValues(alpha: 0.55),
      OcrConfidenceLevel.medium when isLowOrMissing =>
        AppColors.warningBackground.withValues(alpha: 0.40),
      _ => AppColors.surface,
    };
    final borderColor = switch (field.level) {
      OcrConfidenceLevel.missing => AppColors.error.withValues(alpha: 0.55),
      OcrConfidenceLevel.low => AppColors.warning.withValues(alpha: 0.70),
      OcrConfidenceLevel.medium when isLowOrMissing =>
        AppColors.warning.withValues(alpha: 0.55),
      _ => AppColors.border,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            badge,
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          textCapitalization: textCapitalization,
          textInputAction: textInputAction,
          validator: validator,
          decoration: InputDecoration(
            hintText: hintText,
            fillColor: fillColor,
            suffixIcon: suffixIcon,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: borderColor,
                width: isLowOrMissing ? 1.3 : 1.0,
              ),
            ),
          ),
        ),
        if (field.reason != null) ...[
          const SizedBox(height: 4),
          Text(
            field.reason!,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 12,
              color: field.level == OcrConfidenceLevel.missing
                  ? AppColors.error
                  : AppColors.warning,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRawTextSection(TextTheme textTheme, String rawText) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          title: Text(
            'View raw OCR text',
            style: textTheme.titleMedium?.copyWith(fontSize: 13),
          ),
          subtitle: Text(
            rawText.isEmpty
                ? 'No text captured'
                : '${rawText.split('\n').length} lines recognized',
            style: textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.border),
              ),
              child: SelectableText(
                rawText.isEmpty ? '(empty)' : rawText,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfidenceBadge<T> extends StatelessWidget {
  const _ConfidenceBadge({required this.field});

  final ExtractedField<T> field;

  @override
  Widget build(BuildContext context) {
    final pct = (field.confidence * 100).round();
    final (label, bg, fg) = switch (field.level) {
      OcrConfidenceLevel.high => (
          'High ($pct%)',
          AppColors.primaryLight,
          AppColors.primary,
        ),
      OcrConfidenceLevel.medium => (
          field.needsManualVerification ? 'Verify ($pct%)' : 'Medium ($pct%)',
          AppColors.warningBackground,
          AppColors.warning,
        ),
      OcrConfidenceLevel.low => (
          'Low — Verify ($pct%)',
          AppColors.warningBackground,
          AppColors.warning,
        ),
      OcrConfidenceLevel.missing => (
          'Manual entry',
          AppColors.errorBackground,
          AppColors.error,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
