import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../auth/data/app_database.dart';

/// Generated PDF bytes paired with metadata indicating whether English fallback
/// labels were used (when no Devanagari TTF font is bundled).
class GeneratedVerificationPdf {
  const GeneratedVerificationPdf({
    required this.bytes,
    required this.fileName,
    required this.usedEnglishFallback,
  });

  final Uint8List bytes;
  final String fileName;
  final bool usedEnglishFallback;
}

/// Pure-Dart offline PDF report generator using the existing
/// `syncfusion_flutter_pdf` package.
///
/// Rules:
/// - Does NOT invent official logos, approvals, seals, or certifications.
/// - Clearly states the report is informational only, NOT a safety certificate.
/// - If a Devanagari TrueType font is supplied via [unicodeFontBytes], renders
///   Hindi/Marathi labels directly; otherwise falls back cleanly to English
///   labels so no broken glyph boxes are produced.
class VerificationReportPdfGenerator {
  const VerificationReportPdfGenerator();

  Future<GeneratedVerificationPdf> generateReportPdf({
    required VerificationHistoryData entry,
    required AppLocalizations l10n,
    required String localeCode,
    AppLocalizations? englishFallback,
    Uint8List? unicodeFontBytes,
  }) async {
    final isDevanagariLocale = localeCode == 'hi' || localeCode == 'mr';
    final useFallback = isDevanagariLocale && unicodeFontBytes == null;

    final effectiveL10n = useFallback
        ? (englishFallback ??
            await AppLocalizations.delegate.load(const Locale('en')))
        : l10n;

    final document = PdfDocument();
    try {
      final page = document.pages.add();
      final g = page.graphics;
      final pageSize = page.getClientSize();
      final maxW = pageSize.width;

      final PdfFont titleFont;
      final PdfFont sectionFont;
      final PdfFont labelFont;
      final PdfFont bodyFont;
      final PdfFont smallFont;

      if (unicodeFontBytes != null && isDevanagariLocale) {
        titleFont = PdfTrueTypeFont(
          unicodeFontBytes,
          17,
          style: PdfFontStyle.bold,
        );
        sectionFont = PdfTrueTypeFont(
          unicodeFontBytes,
          12,
          style: PdfFontStyle.bold,
        );
        labelFont = PdfTrueTypeFont(
          unicodeFontBytes,
          10,
          style: PdfFontStyle.bold,
        );
        bodyFont = PdfTrueTypeFont(unicodeFontBytes, 10);
        smallFont = PdfTrueTypeFont(unicodeFontBytes, 8.5);
      } else {
        titleFont = PdfStandardFont(
          PdfFontFamily.helvetica,
          17,
          style: PdfFontStyle.bold,
        );
        sectionFont = PdfStandardFont(
          PdfFontFamily.helvetica,
          12,
          style: PdfFontStyle.bold,
        );
        labelFont = PdfStandardFont(
          PdfFontFamily.helvetica,
          10,
          style: PdfFontStyle.bold,
        );
        bodyFont = PdfStandardFont(PdfFontFamily.helvetica, 10);
        smallFont = PdfStandardFont(PdfFontFamily.helvetica, 8.5);
      }

      final primaryBrush = PdfSolidBrush(PdfColor(11, 110, 102));
      final darkBrush = PdfSolidBrush(PdfColor(20, 36, 43));
      final mutedBrush = PdfSolidBrush(PdfColor(82, 100, 108));
      final borderPen = PdfPen(PdfColor(213, 224, 228), width: 1);

      final PdfBrush statusBrush = switch (entry.status.toUpperCase()) {
        'MATCH' => PdfSolidBrush(PdfColor(179, 38, 30)),
        'NEAR MATCH' => PdfSolidBrush(PdfColor(154, 91, 11)),
        _ => PdfSolidBrush(PdfColor(20, 36, 43)),
      };
      final PdfBrush statusBg = switch (entry.status.toUpperCase()) {
        'MATCH' => PdfSolidBrush(PdfColor(251, 234, 234)),
        'NEAR MATCH' => PdfSolidBrush(PdfColor(253, 243, 225)),
        _ => PdfSolidBrush(PdfColor(245, 248, 249)),
      };

      var y = 0.0;

      // Safe text helper replacing any stray non-WinAnsi chars when using standard font.
      String safeText(String raw) {
        if (unicodeFontBytes != null && isDevanagariLocale) return raw;
        return raw.replaceAll('—', '-').replaceAll('–', '-').replaceAll('·', '|');
      }

      double drawWrapped(
        String text,
        PdfFont font,
        PdfBrush brush, {
        double x = 0,
        double? width,
        double bottomGap = 4,
      }) {
        final w = width ?? (maxW - x);
        final res = PdfTextElement(
          text: safeText(text),
          font: font,
          brush: brush,
        ).draw(
          page: page,
          bounds: Rect.fromLTWH(x, y, w, pageSize.height - y),
        );
        if (res != null) {
          y = res.bounds.bottom + bottomGap;
        } else {
          y += font.height + bottomGap;
        }
        return y;
      }

      void drawRow(String label, String value) {
        final displayValue = value.trim().isEmpty
            ? effectiveL10n.notProvided
            : value.trim();
        final startY = y;
        g.drawString(
          safeText(label),
          labelFont,
          brush: mutedBrush,
          bounds: Rect.fromLTWH(0, startY, 155, 28),
        );
        final res = PdfTextElement(
          text: safeText(displayValue),
          font: bodyFont,
          brush: darkBrush,
        ).draw(
          page: page,
          bounds: Rect.fromLTWH(160, startY, maxW - 160, pageSize.height - startY),
        );
        y = (res?.bounds.bottom ?? (startY + bodyFont.height)) + 6;
      }

      // Header (plain MediGuard branding — no invented official seals or logos)
      drawWrapped(
        'MediGuard',
        titleFont,
        primaryBrush,
        bottomGap: 2,
      );
      drawWrapped(
        effectiveL10n.historyReportTitle,
        sectionFont,
        darkBrush,
        bottomGap: 4,
      );
      drawWrapped(
        '${effectiveL10n.historyVerifiedAt}: ${_formatDateTime(entry.verifiedAt)}',
        smallFont,
        mutedBrush,
        bottomGap: 10,
      );
      g.drawLine(borderPen, Offset(0, y), Offset(maxW, y));
      y += 12;

      // Status Hero Box
      final statusBoxHeight = 36.0;
      g.drawRectangle(
        brush: statusBg,
        pen: borderPen,
        bounds: Rect.fromLTWH(0, y, maxW, statusBoxHeight),
      );
      g.drawString(
        safeText(entry.status.toUpperCase()),
        titleFont,
        brush: statusBrush,
        bounds: Rect.fromLTWH(12, y + 8, maxW - 24, 24),
      );
      y += statusBoxHeight + 10;

      // Explanation
      final statusExplain = switch (entry.status.toUpperCase()) {
        'MATCH' => effectiveL10n.historyExplainMatch,
        'NEAR MATCH' => effectiveL10n.historyExplainNearMatch,
        _ => effectiveL10n.historyExplainNotListed,
      };
      drawWrapped(
        effectiveL10n.historyStatusExplanationSection,
        sectionFont,
        primaryBrush,
        bottomGap: 4,
      );
      drawWrapped(statusExplain, bodyFont, darkBrush, bottomGap: 4);
      if (entry.explanation.trim().isNotEmpty) {
        drawWrapped(entry.explanation.trim(), smallFont, mutedBrush, bottomGap: 10);
      } else {
        y += 6;
      }

      // Medicine Details
      g.drawLine(borderPen, Offset(0, y), Offset(maxW, y));
      y += 10;
      drawWrapped(
        effectiveL10n.historyMedicineDetailsSection,
        sectionFont,
        primaryBrush,
        bottomGap: 6,
      );
      drawRow(effectiveL10n.medicineNameLabel, entry.medicineName);
      drawRow(effectiveL10n.manufacturerLabel, entry.manufacturer);
      drawRow(effectiveL10n.batchNumberLabel, entry.batchNumber);
      drawRow(effectiveL10n.mfgDateLabel, entry.mfgDate ?? '');
      drawRow(effectiveL10n.expDateLabel, entry.expiryDate ?? '');
      drawRow(
        effectiveL10n.historyDatasetVersionLabel,
        entry.alertDatasetVersion,
      );
      drawRow(
        effectiveL10n.historyLastAlertDbUpdate,
        entry.alertLastUpdatedAt != null
            ? _formatDateTime(entry.alertLastUpdatedAt!)
            : effectiveL10n.historyNoAlertUpdateRecorded,
      );

      // Official Alert Evidence (if present)
      if (entry.sourceDocument != null && entry.sourceDocument!.trim().isNotEmpty) {
        y += 6;
        g.drawLine(borderPen, Offset(0, y), Offset(maxW, y));
        y += 10;
        drawWrapped(
          effectiveL10n.historyOfficialAlertSection,
          sectionFont,
          primaryBrush,
          bottomGap: 6,
        );
        if (entry.isSampleAlert) {
          drawWrapped(
            effectiveL10n.historySampleAlertNotice,
            labelFont,
            PdfSolidBrush(PdfColor(154, 91, 11)),
            bottomGap: 6,
          );
        }
        drawRow(effectiveL10n.alertTypeLabel, entry.alertType ?? '');
        drawRow(
          effectiveL10n.historySourceOrganisation,
          entry.sourceOrganisation ?? '',
        );
        drawRow(
          effectiveL10n.supplierSourceRefLabel,
          entry.sourceDocument ?? '',
        );
        drawRow(
          effectiveL10n.historyPublicationDate,
          entry.alertDate ?? '',
        );
        if (entry.sourceDocumentUrl != null &&
            entry.sourceDocumentUrl!.trim().isNotEmpty) {
          drawRow('URL', entry.sourceDocumentUrl!);
        }
      }

      // Disclaimer Footer Box
      y += 12;
      g.drawLine(borderPen, Offset(0, y), Offset(maxW, y));
      y += 10;
      drawWrapped(
        effectiveL10n.historyPdfDisclaimer,
        smallFont,
        mutedBrush,
        bottomGap: 6,
      );
      if (useFallback) {
        drawWrapped(
          'Note: English labels used because no Devanagari font file is bundled in assets/fonts/.',
          smallFont,
          mutedBrush,
          bottomGap: 2,
        );
      }

      final bytes = Uint8List.fromList(document.saveSync());
      final safeBatch = entry.batchNumber
          .replaceAll(RegExp(r'[^A-Za-z0-9\-_]'), '_')
          .toUpperCase();
      final datePart =
          '${entry.verifiedAt.year}${entry.verifiedAt.month.toString().padLeft(2, '0')}${entry.verifiedAt.day.toString().padLeft(2, '0')}';

      return GeneratedVerificationPdf(
        bytes: bytes,
        fileName: 'MediGuard_${safeBatch}_$datePart.pdf',
        usedEnglishFallback: useFallback,
      );
    } finally {
      document.dispose();
    }
  }

  /// Writes the generated PDF to a temporary offline file and opens the native
  /// platform share sheet.
  Future<GeneratedVerificationPdf> exportAndShare({
    required VerificationHistoryData entry,
    required AppLocalizations l10n,
    required String localeCode,
  }) async {
    final generated = await generateReportPdf(
      entry: entry,
      l10n: l10n,
      localeCode: localeCode,
    );
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, generated.fileName));
    await file.writeAsBytes(generated.bytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'MediGuard ${entry.status} - ${entry.batchNumber}',
        text: generated.usedEnglishFallback
            ? l10n.historyPdfFontFallbackNote
            : l10n.historyReportTitle,
      ),
    );
    return generated;
  }

  static String _formatDateTime(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }
}
