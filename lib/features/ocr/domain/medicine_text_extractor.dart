import 'dart:math' as math;

import 'ocr_scan_result.dart';

/// Pure-Dart intelligent extractor for medicine packaging OCR output.
///
/// Handles Indian and international packaging conventions across strips,
/// bottles, and cartons, including dot-matrix character repairs and
/// multi-line layouts. Never invents values when a field cannot be extracted
/// with reasonable confidence.
class MedicineTextExtractor {
  MedicineTextExtractor({DateTime? referenceDate})
      : _referenceDate = referenceDate ?? DateTime.now();

  final DateTime _referenceDate;

  static const Map<String, int> _monthMap = {
    'JAN': 1,
    'JANUARY': 1,
    'FEB': 2,
    'FEBRUARY': 2,
    'MAR': 3,
    'MARCH': 3,
    'APR': 4,
    'APRIL': 4,
    'MAY': 5,
    'JUN': 6,
    'JUNE': 6,
    'JUL': 7,
    'JULY': 7,
    'AUG': 8,
    'AUGUST': 8,
    'SEP': 9,
    'SEPT': 9,
    'SEPTEMBER': 9,
    'OCT': 10,
    'OCTOBER': 10,
    'NOV': 11,
    'NOVEMBER': 11,
    'DEC': 12,
    'DECEMBER': 12,
  };

  /// Common OCR misreads inside abbreviated month names.
  static const Map<String, String> _monthOcrFixes = {
    '0CT': 'OCT',
    'N0V': 'NOV',
    'NQV': 'NOV',
    'M4Y': 'MAY',
    'M4R': 'MAR',
    'J4N': 'JAN',
    'F8B': 'FEB',
    'FE8': 'FEB',
    '5EP': 'SEP',
    'S3P': 'SEP',
    '4PR': 'APR',
    '4UG': 'AUG',
    'DE0': 'DEC',
    'D3C': 'DEC',
    '0EC': 'DEC',
    'IUN': 'JUN',
    'IUL': 'JUL',
  };

  static final RegExp _batchLabelRegex = RegExp(
    r'(?<!M\.?\s?L\.?\s?)(?<!M\s?L\s?)(?<!D\.?\s?L\.?\s?)'
    r'\b(?:'
    r'BATCH\s*(?:NO\.?|NUMBER|NUM\.?|CODE|#)?'
    r'|B\.?\s*[-/]?\s*NO\.?'
    r'|B\.?\s*N\.?'
    r'|LOT\s*(?:NO\.?|NUMBER|NUM\.?|CODE|#)?'
    r'|L\.?\s*NO\.?'
    r')\b\s*[:=\-.#]*\s*',
    caseSensitive: false,
  );

  static final RegExp _batchStandaloneLabelRegex = RegExp(
    r'^(?:BATCH\s*(?:NO\.?|NUMBER|CODE|#)?|B\.?\s*[-/]?\s*NO\.?|B\.?\s*N\.?|LOT\s*(?:NO\.?|NUMBER|CODE|#)?|L\.?\s*NO\.?)\s*[:=\-.#]*$',
    caseSensitive: false,
  );

  static final RegExp _nonBatchPrefixRegex = RegExp(
    r'(?:\b(?:M\.?\s*L\.?|D\.?\s*L\.?|LIC\.?|LICENSE|LICENCE|REG\.?|REGISTRATION|MRP|M\.R\.P|RS\.?|INR|GST|PIN|TEL|PHONE|TOLL|HELPLINE|PH\.?|FAX|CUSTOMER\s*CARE)\b|\b[MD]\.?)\s*[:=\-.#]*\s*$',
    caseSensitive: false,
  );

  static final RegExp _expLabelRegex = RegExp(
    r'\b(?:'
    r'EXP(?:IRY|IRES|IRE)?\s*(?:DATE|DT\.?|ON)?'
    r'|E\.?\s*X\.?\s*P\.?\s*(?:DATE|DT\.?)?'
    r'|DATE\s*OF\s*EXP(?:IRY)?'
    r'|USE\s*(?:BEFORE|BY)'
    r'|BEST\s*BEFORE'
    r'|VALID\s*(?:UPTO|UNTIL|TILL)'
    r'|B\.?\s*B\.?'
    r'|D\.?\s*O\.?\s*E\.?'
    r')\b\s*[:=\-.]*\s*',
    caseSensitive: false,
  );

  static final RegExp _mfgLabelRegex = RegExp(
    r'\b(?:'
    r'MFG\.?\s*(?:DATE|DT\.?)?'
    r'|MFD\.?\s*(?:DATE|DT\.?)?'
    r'|M\.?\s*F\.?\s*[GD]\.?\s*(?:DATE|DT\.?)?'
    r'|MANUF(?:ACTURED|ACTURING)?\s*(?:DATE|DT\.?)?'
    r'|DATE\s*OF\s*(?:MFG|MFD|MANUF(?:ACTURE)?|PACK(?:ING)?)'
    r'|PKD\.?\s*(?:DATE|DT\.?|ON)?'
    r'|PACKED\s*(?:DATE|DT\.?|ON)?'
    r'|D\.?\s*O\.?\s*M\.?'
    r')\b\s*[:=\-.]*\s*',
    caseSensitive: false,
  );

  static final RegExp _mfgByLabelRegex = RegExp(
    r'\b(?:MFG\.?\s*BY|MFD\.?\s*BY|MANUFACTURED\s*(?:IN\s+[A-Z]+\s*)?BY|MARKETED\s*BY|MKTD\.?\s*BY|DISTRIBUTED\s*BY|DIST\.?\s*BY|MADE\s*BY)\b\s*[:=\-.]*\s*',
    caseSensitive: false,
  );

  static final RegExp _companySuffixRegex = RegExp(
    r'\b(?:PHARMACEUTICALS?|PHARMA|LABORATORIES|LABS|REMEDIES|FORMULATIONS|HEALTHCARE|HEALTH\s*CARE|BIOSCIENCES|BIOTECH|LIFE\s*SCIENCES|MEDITECH|DRUGS|PVT\.?\s*LTD\.?|PRIVATE\s+LIMITED|LTD\.?|LIMITED|LLP|INC\.?|CORP\.?)\b',
    caseSensitive: false,
  );

  static final RegExp _dosageUnitSuffixRegex = RegExp(
    r'^\d+(?:\.\d+)?\s*(?:MG|MCG|ML|GM|G|KG|IU|UNITS?|TAB|TABS|TABLETS?|CAP|CAPS|CAPSULES?|STRIPS?|NOS?|%)(?:X\d+)?$',
    caseSensitive: false,
  );

  static final RegExp _stopWordAfterBatchRegex = RegExp(
    r'^(?:MFG|MFD|EXP|EXPIRY|EXPIRE|DATE|DT|MRP|RS|INR|INCL|TAX|TAXES|USE|BEST|PKD|BATCH|LOT|LIC|DL|ML|NO|FOR|QTY|NET|WT|VOL|TAB|CAP|STRIP|ONLY|BY|TO|OF|INDIA|M\.?R\.?P\.?|M\.?F\.?G\.?|M\.?F\.?D\.?|E\.?X\.?P\.?)\b',
    caseSensitive: false,
  );

  static final RegExp _boilerplateMedicineRegex = RegExp(
    r'\b(?:KEEP\s+OUT|STORE\s+(?:IN|AT|BELOW)|PROTECT\s+FROM|SCHEDULE\s+[A-Z0-9]+|CAUTION|WARNING|PRESCRIPTION|RX\s+ONLY|REGISTERED\s+MEDICAL|DOSAGE|AS\s+DIRECTED|PHYSICIAN|FOR\s+EXTERNAL|SHAKE\s+WELL|INCL\.?\s*OF\s*ALL\s*TAX|TAXES|MRP|M\.R\.P|BATCH|B\.NO|LOT\s*NO|MFG|MFD|PKD|EXP|EXPIRY|LIC\.?\s*NO|MANUFACTURED|MARKETED|MKTD|DISTRIBUTED|PHONE|TOLL\s*FREE|EMAIL|WWW\.|HTTP|ADDRESS|PLOT\s*NO|ROAD|SECTOR|IND\.?\s*AREA|ESTATE|GUJARAT|MAHARASHTRA|TELANGANA|KARNATAKA|HIMACHAL|BADDI|MUMBAI|HYDERABAD|AHMEDABAD|BENGALURU|DELHI|PUNE|INDIA|PIN\s*\d|COMPOSITION|EACH\s+(?:TABLET|CAPSULE|ML|5\s*ML)|CONTAINS|EXCIPIENTS|COLOUR|COLOR)\b',
    caseSensitive: false,
  );

  static final RegExp _tokenStopRegex = RegExp(
    r'[\s,;()\[\]{}|]+',
  );

  /// Convenience wrapper for raw OCR text (e.g. unit tests or plain text input).
  OcrExtractedData extractFromText(
    String rawText, {
    MedicinePackagingFormat packagingFormat = MedicinePackagingFormat.auto,
  }) {
    final lines = rawText
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map((line) => OcrLineObservation(text: line))
        .toList();
    return extract(lines, packagingFormat: packagingFormat);
  }

  /// Extracts structured medicine fields from OCR line observations.
  OcrExtractedData extract(
    List<OcrLineObservation> rawLines, {
    MedicinePackagingFormat packagingFormat = MedicinePackagingFormat.auto,
    int processingMs = 0,
    int passesRun = 1,
    int appliedRotationDegrees = 0,
  }) {
    final lines = rawLines
        .map((l) => _NormalizedLine(
              original: l,
              text: _preNormalizeLine(l.text),
              engineConfidence: _sanitizeConfidence(l.confidence),
            ))
        .where((l) => l.text.isNotEmpty)
        .toList();

    final warnings = <String>[];
    final combinedRawText =
        rawLines.map((l) => l.text.trim()).where((t) => t.isNotEmpty).join('\n');

    if (lines.isEmpty) {
      warnings.add('No readable text detected. Try better lighting or hold closer.');
      return OcrExtractedData(
        medicineName: ExtractedField.missing(),
        batchNumber: ExtractedField.missing(),
        mfgDate: ExtractedField.missing(),
        expDate: ExtractedField.missing(),
        manufacturer: ExtractedField.missing(),
        rawText: combinedRawText,
        warnings: warnings,
        packagingFormat: packagingFormat,
        processingMs: processingMs,
        passesRun: passesRun,
        appliedRotationDegrees: appliedRotationDegrees,
      );
    }

    final batchField = _extractBatchNumber(lines);
    var datesResult = _extractDates(lines);

    // Cross-validate MFG vs EXP chronology.
    var mfgField = datesResult.mfg;
    var expField = datesResult.exp;
    if (mfgField.isPresent && expField.isPresent) {
      final mfg = mfgField.value!.date;
      final exp = expField.value!.date;
      if (!exp.isAfter(mfg)) {
        warnings.add(
          'Expiry date (${expField.value!.displayText}) is not after manufacturing date (${mfgField.value!.displayText}). Please verify both dates carefully.',
        );
        mfgField = ExtractedField<OcrDateValue>(
          value: mfgField.value,
          confidence: math.min(mfgField.confidence, 0.45),
          rawMatch: mfgField.rawMatch,
          hadOcrCorrection: mfgField.hadOcrCorrection,
          reason: 'MFG is not earlier than EXP — check for swapped dates',
        );
        expField = ExtractedField<OcrDateValue>(
          value: expField.value,
          confidence: math.min(expField.confidence, 0.45),
          rawMatch: expField.rawMatch,
          hadOcrCorrection: expField.hadOcrCorrection,
          reason: 'EXP is not later than MFG — check for swapped dates',
        );
      }
    }

    // Warn if medicine appears expired.
    if (expField.isPresent) {
      final today = DateTime(
        _referenceDate.year,
        _referenceDate.month,
        _referenceDate.day,
      );
      if (expField.value!.date.isBefore(today)) {
        warnings.add(
          'This medicine appears EXPIRED (${expField.value!.displayText}). Please confirm the printed date.',
        );
      }
    }

    warnings.addAll(datesResult.warnings);

    final manufacturerField = _extractManufacturer(lines);
    final medicineNameField = _extractMedicineName(
      lines,
      packagingFormat: packagingFormat,
      manufacturerText: manufacturerField.value,
    );

    if (!batchField.isPresent) {
      warnings.add('Batch number could not be read reliably. Please enter it manually.');
    }
    if (!expField.isPresent) {
      warnings.add('Expiry date could not be read reliably. Please enter it manually.');
    }

    return OcrExtractedData(
      medicineName: medicineNameField,
      batchNumber: batchField,
      mfgDate: mfgField,
      expDate: expField,
      manufacturer: manufacturerField,
      rawText: combinedRawText,
      warnings: warnings.toSet().toList(),
      packagingFormat: packagingFormat,
      processingMs: processingMs,
      passesRun: passesRun,
      appliedRotationDegrees: appliedRotationDegrees,
    );
  }

  /// Normalizes common punctuation/spacing artifacts around medicine labels
  /// without mutating product names or batch alphanumeric characters.
  String _preNormalizeLine(String input) {
    var s = input
        .replaceAll(RegExp(r'[\u2010-\u2015\u2212]'), '-')
        .replaceAll(RegExp(r'[\u2018\u2019`]'), "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Fix spaced dots inside common labels, e.g., "B . No ." -> "B.No."
    s = s.replaceAllMapped(
      RegExp(r'\bB\s*\.\s*N\s*o\s*\.?', caseSensitive: false),
      (_) => 'B.No.',
    );
    s = s.replaceAllMapped(
      RegExp(r'\bE\s+X\s+P\b', caseSensitive: false),
      (_) => 'EXP',
    );
    s = s.replaceAllMapped(
      RegExp(r'\bM\s+F\s+[GD]\b', caseSensitive: false),
      (m) => m.group(0)!.replaceAll(' ', ''),
    );
    s = s.replaceAllMapped(
      RegExp(r'\bL\s+O\s+T\b', caseSensitive: false),
      (_) => 'LOT',
    );
    return s;
  }

  double _sanitizeConfidence(double? raw) {
    if (raw == null) return 0.78; // Neutral default when engine omits score.
    return raw.clamp(0.0, 1.0);
  }

  // ---------------------------------------------------------------------------
  // Batch Number Extraction
  // ---------------------------------------------------------------------------

  ExtractedField<String> _extractBatchNumber(List<_NormalizedLine> lines) {
    final candidates = <_BatchCandidate>[];

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final text = line.text;

      // Strategy 1: Explicit label + inline value (supports multiple labels per line).
      for (final match in _batchLabelRegex.allMatches(text)) {
        final beforeLabel = text.substring(0, match.start);
        if (_nonBatchPrefixRegex.hasMatch(beforeLabel)) {
          continue; // Ignore "M.L. No.", "D.L. No.", "Lic. No.", etc.
        }

        final labelText = match.group(0)!.trim();
        final after = text.substring(match.end).trim();

        // Guard against partial matches inside "M.L. No.", "D.L. No.", or "M.B.No.".
        final prevChunk = text.substring(0, match.start);
        if (_nonBatchPrefixRegex.hasMatch(prevChunk)) continue;
        if (match.start > 0) {
          final prevChar = text[match.start - 1];
          if (RegExp(r'[A-Za-z0-9]').hasMatch(prevChar)) continue;
        }

        final inlineToken = _pickBatchTokenAfterLabel(after);
        if (inlineToken != null) {
          final score = _scoreBatchCandidate(
            token: inlineToken,
            labelStrength: _labelStrength(labelText),
            engineConfidence: line.engineConfidence,
            fromNextLine: false,
          );
          candidates.add(_BatchCandidate(
            value: inlineToken,
            rawMatch: '$labelText $inlineToken',
            score: score,
            engineConfidence: line.engineConfidence,
            hasExplicitLabel: true,
          ));
          continue;
        }

        // Strategy 2: Label on this line, value on the next line.
        if (i + 1 < lines.length) {
          final nextLine = lines[i + 1];
          final nextToken = _pickBatchTokenAfterLabel(nextLine.text);
          if (nextToken != null) {
            final minEngineConf =
                math.min(line.engineConfidence, nextLine.engineConfidence);
            final score = _scoreBatchCandidate(
              token: nextToken,
              labelStrength: _labelStrength(labelText) * 0.90,
              engineConfidence: minEngineConf,
              fromNextLine: true,
            );
            candidates.add(_BatchCandidate(
              value: nextToken,
              rawMatch: '$labelText / $nextToken',
              score: score,
              engineConfidence: minEngineConf,
              hasExplicitLabel: true,
            ));
          }
        }
      }

      // Strategy 3: Standalone label line followed by a batch code on next line.
      if (_batchStandaloneLabelRegex.hasMatch(text) && i + 1 < lines.length) {
        final nextLine = lines[i + 1];
        final nextToken = _pickBatchTokenAfterLabel(nextLine.text);
        if (nextToken != null) {
          final minEngineConf =
              math.min(line.engineConfidence, nextLine.engineConfidence);
          candidates.add(_BatchCandidate(
            value: nextToken,
            rawMatch: '$text / $nextToken',
            score: _scoreBatchCandidate(
              token: nextToken,
              labelStrength: 0.85,
              engineConfidence: minEngineConf,
              fromNextLine: true,
            ),
            engineConfidence: minEngineConf,
            hasExplicitLabel: true,
          ));
        }
      }
    }

    if (candidates.isEmpty) {
      return ExtractedField.missing(
        'No labeled batch number found — enter manually',
      );
    }

    candidates.sort((a, b) => b.score.compareTo(a.score));
    final best = candidates.first;
    final confidence = best.score.clamp(0.0, 0.99);

    String? reason;
    if (confidence < 0.70) {
      if (best.engineConfidence < 0.65) {
        reason = 'Low OCR sharpness on batch code — verify every character';
      } else {
        reason = 'Unusual batch format — please verify carefully';
      }
    }

    return ExtractedField<String>(
      value: best.value,
      confidence: confidence,
      rawMatch: best.rawMatch,
      reason: reason,
    );
  }

  double _labelStrength(String label) {
    final upper = label.toUpperCase();
    if (upper.contains('BATCH') && upper.contains('NO')) return 1.0;
    if (upper.contains('B.NO') || upper.contains('B NO') || upper.contains('B/NO')) {
      return 0.98;
    }
    if (upper.contains('LOT') && upper.contains('NO')) return 0.96;
    if (upper.contains('BATCH') || upper.contains('LOT')) return 0.92;
    return 0.86;
  }

  String? _pickBatchTokenAfterLabel(String afterLabel) {
    if (afterLabel.isEmpty) return null;

    // Strip leading separators or stray "NO." / "#" remaining after label regex.
    var cleaned = afterLabel
        .replaceFirst(RegExp(r'^[:=\-.#\s]+'), '')
        .replaceFirst(RegExp(r'^NO\.?\s*[:=\-.#]*\s*', caseSensitive: false), '')
        .trim();
    if (cleaned.isEmpty) return null;

    // Stop before inline MFG/EXP/MRP labels if attached tightly.
    final stopMatch = RegExp(
      r'\s+(?:MFG|MFD|M\.?F\.?[GD]|EXP|EXPIRY|E\.?X\.?P|PKD|MRP|M\.?R\.?P|RS\.?|INR|USE\s+BEFORE|BEST\s+BEFORE)\b',
      caseSensitive: false,
    ).firstMatch(cleaned);
    if (stopMatch != null) {
      cleaned = cleaned.substring(0, stopMatch.start).trim();
    }

    final parts = cleaned.split(_tokenStopRegex).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return null;

    // Candidate 1: first token directly after label.
    final first = _cleanBatchToken(parts.first);
    if (first == null || _stopWordAfterBatchRegex.hasMatch(first)) {
      return null;
    }

    // Handle split batch tokens like "KVR 2409A" or "AB- 1234" when the first
    // part is short letters and the next part is digits/alphanumeric (not a date).
    if (parts.length >= 2) {
      final second = _cleanBatchToken(parts[1]);
      if (second != null &&
          !_stopWordAfterBatchRegex.hasMatch(second) &&
          !_looksLikeDateToken(second) &&
          !_dosageUnitSuffixRegex.hasMatch(second) &&
          RegExp(r'^[A-Z]{2,4}-?$').hasMatch(first) &&
          RegExp(r'^\d{3,6}[A-Z0-9]?$').hasMatch(second)) {
        final merged = first.endsWith('-') ? '$first$second' : '$first-$second';
        if (_isValidBatchToken(merged, hasExplicitLabel: true)) {
          return merged;
        }
      }
    }

    if (_isValidBatchToken(first, hasExplicitLabel: true)) {
      return first;
    }

    return null;
  }

  String? _cleanBatchToken(String raw) {
    var t = raw.trim().toUpperCase();
    t = t.replaceAll(RegExp(r'''^[^A-Z0-9]+|[^A-Z0-9]+$'''), '');
    if (t.isEmpty) return null;
    return t;
  }

  bool _looksLikeDateToken(String token) {
    if (RegExp(r'^\d{1,2}[/\-.]\d{2,4}$').hasMatch(token)) return true;
    if (RegExp(r'^\d{1,2}[/\-.]\d{1,2}[/\-.]\d{2,4}$').hasMatch(token)) return true;
    if (RegExp(r'^\d{4}[/\-.]\d{1,2}(?:[/\-.]\d{1,2})?$').hasMatch(token)) return true;
    return false;
  }

  bool _isValidBatchToken(String token, {required bool hasExplicitLabel}) {
    if (token.length < 3 || token.length > 20) return false;
    if (!RegExp(r'^[A-Z0-9][A-Z0-9\-/.]*[A-Z0-9]$').hasMatch(token)) return false;

    // Must contain at least one digit to avoid plain English words like "DATE" or "INDIA".
    final digitCount = RegExp(r'\d').allMatches(token).length;
    if (digitCount == 0) return false;

    // Reject dates.
    if (_looksLikeDateToken(token)) return false;

    // Reject dosage/weight strings like 500MG, 100ML, 10X10.
    if (_dosageUnitSuffixRegex.hasMatch(token)) return false;
    if (RegExp(r'^\d+X\d+$').hasMatch(token)) return false;

    // Reject pure prices like 120.00 or 45.50.
    if (RegExp(r'^\d+\.\d{2}$').hasMatch(token)) return false;

    // Reject standalone 4-digit years (e.g., 2024, 2027).
    if (RegExp(r'^20[0-4]\d$').hasMatch(token)) return false;

    // Reject Indian 10-digit mobile numbers or toll-free numbers.
    if (RegExp(r'^[6-9]\d{9}$').hasMatch(token)) return false;
    if (RegExp(r'^1800\d+$').hasMatch(token)) return false;

    // Reject EAN-12 / EAN-13 barcodes.
    if (RegExp(r'^\d{12,13}$').hasMatch(token)) return false;

    // Reject pure numbers shorter than 4 digits (too ambiguous to be a batch).
    if (RegExp(r'^\d+$').hasMatch(token)) {
      if (!hasExplicitLabel || token.length < 4) return false;
    }

    // Reject common stopwords/labels that happen to have digits rarely.
    if (_stopWordAfterBatchRegex.hasMatch(token) && token.length <= 5) {
      return false;
    }

    return true;
  }

  double _scoreBatchCandidate({
    required String token,
    required double labelStrength,
    required double engineConfidence,
    required bool fromNextLine,
  }) {
    var score = labelStrength * 0.50 + engineConfidence * 0.50;

    final hasLetters = RegExp(r'[A-Z]').hasMatch(token);
    final hasDigits = RegExp(r'\d').hasMatch(token);
    if (hasLetters && hasDigits) {
      score += 0.04; // Typical alphanumeric medicine batch (e.g. ABC123, KVR-2409A).
    } else if (!hasLetters && token.length >= 5) {
      score -= 0.05; // Pure numeric batch — slightly easier to confuse with numbers.
    }

    if (token.length < 4) score -= 0.14;
    if (fromNextLine) score -= 0.08;

    // Never report high confidence when the OCR engine itself is unsure.
    if (engineConfidence < 0.70) {
      score = math.min(score, engineConfidence + 0.08);
    }

    return score.clamp(0.15, 0.99);
  }

  // ---------------------------------------------------------------------------
  // Date Extraction (MFG & EXP)
  // ---------------------------------------------------------------------------

  _DateExtractionResult _extractDates(List<_NormalizedLine> lines) {
    final mfgCandidates = <_DateCandidate>[];
    final expCandidates = <_DateCandidate>[];
    final allUnlabeledDates = <_DateCandidate>[];
    final warnings = <String>[];

    // Check dual-column header rows like "MFG.DT.    EXP.DT." followed by "04/2024   03/2027".
    for (var i = 0; i < lines.length - 1; i++) {
      final header = lines[i];
      final mfgHeader = _mfgLabelRegex.firstMatch(header.text);
      final expHeader = _expLabelRegex.firstMatch(header.text);
      if (mfgHeader != null && expHeader != null) {
        final nextLine = lines[i + 1];
        final datesOnNext = _findAllDatesInText(nextLine.text);
        if (datesOnNext.length >= 2) {
          final headerDates = _findAllDatesInText(header.text);
          if (headerDates.isEmpty) {
            final minConf =
                math.min(header.engineConfidence, nextLine.engineConfidence);
            final mfgFirst = mfgHeader.start < expHeader.start;
            final firstDate = datesOnNext[0];
            final secondDate = datesOnNext[1];
            final mfgParsed = mfgFirst ? firstDate : secondDate;
            final expParsed = mfgFirst ? secondDate : firstDate;

            mfgCandidates.add(_DateCandidate(
              value: _buildDateValue(mfgParsed, isExpiry: false),
              rawMatch: '${mfgHeader.group(0)!.trim()} / ${mfgParsed.rawMatch}',
              confidence: _scoreDateConfidence(
                base: 0.86,
                engineConfidence: minConf,
                hadOcrCorrection: mfgParsed.hadOcrCorrection,
                fromNextLine: true,
              ),
              hadOcrCorrection: mfgParsed.hadOcrCorrection,
              lineIndex: i + 1,
              spanStart: mfgParsed.start,
              spanEnd: mfgParsed.end,
            ));
            expCandidates.add(_DateCandidate(
              value: _buildDateValue(expParsed, isExpiry: true),
              rawMatch: '${expHeader.group(0)!.trim()} / ${expParsed.rawMatch}',
              confidence: _scoreDateConfidence(
                base: 0.86,
                engineConfidence: minConf,
                hadOcrCorrection: expParsed.hadOcrCorrection,
                fromNextLine: true,
              ),
              hadOcrCorrection: expParsed.hadOcrCorrection,
              lineIndex: i + 1,
              spanStart: expParsed.start,
              spanEnd: expParsed.end,
            ));
          }
        }
      }
    }

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final text = line.text;
      final consumedSpans = <int>[];

      // Collect all label positions on this line sorted left-to-right so
      // "MFG: 04/2024 EXP: 03/2027" slices strictly within each label's segment.
      final labels = <_LabelSpan>[];
      for (final m in _mfgLabelRegex.allMatches(text)) {
        // Avoid treating "MFG BY" or "MFD BY" manufacturer credits as MFG dates.
        final after = text.substring(m.end).trimLeft();
        if (RegExp(r'^BY\b', caseSensitive: false).hasMatch(after)) continue;
        // Avoid "M.F.G. LIC NO"
        if (RegExp(r'^LIC\.?\b', caseSensitive: false).hasMatch(after)) continue;
        labels.add(_LabelSpan(
          kind: _DateLabelKind.mfg,
          start: m.start,
          end: m.end,
          labelText: m.group(0)!.trim(),
        ));
      }
      for (final m in _expLabelRegex.allMatches(text)) {
        labels.add(_LabelSpan(
          kind: _DateLabelKind.exp,
          start: m.start,
          end: m.end,
          labelText: m.group(0)!.trim(),
        ));
      }
      labels.sort((a, b) => a.start.compareTo(b.start));

      for (var li = 0; li < labels.length; li++) {
        final lbl = labels[li];
        final segmentEnd =
            li + 1 < labels.length ? labels[li + 1].start : text.length;
        final segment = text.substring(lbl.end, segmentEnd);
        final datesInSegment = _findAllDatesInText(segment);

        if (datesInSegment.isNotEmpty) {
          final parsed = datesInSegment.first;
          final absStart = lbl.end + parsed.start;
          final absEnd = lbl.end + parsed.end;
          consumedSpans.addAll([absStart, absEnd]);

          final isExp = lbl.kind == _DateLabelKind.exp;
          final candidate = _DateCandidate(
            value: _buildDateValue(parsed, isExpiry: isExp),
            rawMatch: '${lbl.labelText} ${parsed.rawMatch}',
            confidence: _scoreDateConfidence(
              base: 0.96,
              engineConfidence: line.engineConfidence,
              hadOcrCorrection: parsed.hadOcrCorrection,
              fromNextLine: false,
            ),
            hadOcrCorrection: parsed.hadOcrCorrection,
            lineIndex: i,
            spanStart: absStart,
            spanEnd: absEnd,
          );
          if (isExp) {
            expCandidates.add(candidate);
          } else {
            mfgCandidates.add(candidate);
          }
        } else if (i + 1 < lines.length && labels.length == 1) {
          // Single label at end of line; check the line directly below.
          final nextLine = lines[i + 1];
          // Don't steal a date from a line that explicitly has the opposite label.
          final hasOwnLabel = _mfgLabelRegex.hasMatch(nextLine.text) ||
              _expLabelRegex.hasMatch(nextLine.text);
          if (!hasOwnLabel) {
            final nextDates = _findAllDatesInText(nextLine.text);
            if (nextDates.isNotEmpty) {
              final parsed = nextDates.first;
              final isExp = lbl.kind == _DateLabelKind.exp;
              final minConf =
                  math.min(line.engineConfidence, nextLine.engineConfidence);
              final candidate = _DateCandidate(
                value: _buildDateValue(parsed, isExpiry: isExp),
                rawMatch: '${lbl.labelText} / ${parsed.rawMatch}',
                confidence: _scoreDateConfidence(
                  base: 0.84,
                  engineConfidence: minConf,
                  hadOcrCorrection: parsed.hadOcrCorrection,
                  fromNextLine: true,
                ),
                hadOcrCorrection: parsed.hadOcrCorrection,
                lineIndex: i + 1,
                spanStart: parsed.start,
                spanEnd: parsed.end,
              );
              if (isExp) {
                expCandidates.add(candidate);
              } else {
                mfgCandidates.add(candidate);
              }
            }
          }
        }
      }

      // Collect any unlabeled valid dates on this line as low-confidence fallback.
      for (final d in _findAllDatesInText(text)) {
        var overlapsLabeled = false;
        for (var s = 0; s < consumedSpans.length; s += 2) {
          if (d.start < consumedSpans[s + 1] && d.end > consumedSpans[s]) {
            overlapsLabeled = true;
            break;
          }
        }
        if (!overlapsLabeled) {
          allUnlabeledDates.add(_DateCandidate(
            value: _buildDateValue(d, isExpiry: true),
            rawMatch: d.rawMatch,
            confidence: _scoreDateConfidence(
              base: 0.45,
              engineConfidence: line.engineConfidence,
              hadOcrCorrection: d.hadOcrCorrection,
              fromNextLine: false,
            ),
            hadOcrCorrection: d.hadOcrCorrection,
            lineIndex: i,
            spanStart: d.start,
            spanEnd: d.end,
          ));
        }
      }
    }

    mfgCandidates.sort((a, b) => b.confidence.compareTo(a.confidence));
    expCandidates.sort((a, b) => b.confidence.compareTo(a.confidence));

    var mfgField = mfgCandidates.isNotEmpty
        ? ExtractedField<OcrDateValue>(
            value: mfgCandidates.first.value,
            confidence: mfgCandidates.first.confidence,
            rawMatch: mfgCandidates.first.rawMatch,
            hadOcrCorrection: mfgCandidates.first.hadOcrCorrection,
            reason: _dateConfidenceReason(
              mfgCandidates.first.confidence,
              mfgCandidates.first.hadOcrCorrection,
            ),
          )
        : ExtractedField<OcrDateValue>.missing(
            'MFG date not detected — enter manually',
          );

    var expField = expCandidates.isNotEmpty
        ? ExtractedField<OcrDateValue>(
            value: expCandidates.first.value,
            confidence: expCandidates.first.confidence,
            rawMatch: expCandidates.first.rawMatch,
            hadOcrCorrection: expCandidates.first.hadOcrCorrection,
            reason: _dateConfidenceReason(
              expCandidates.first.confidence,
              expCandidates.first.hadOcrCorrection,
            ),
          )
        : ExtractedField<OcrDateValue>.missing(
            'Expiry date not detected — enter manually',
          );

    // Conservative fallback when labels were cropped out or unreadable.
    // Always flags as low confidence so user MUST verify manually.
    if (!mfgField.isPresent && !expField.isPresent && allUnlabeledDates.isNotEmpty) {
      final unique = <_DateCandidate>[];
      for (final c in allUnlabeledDates) {
        if (unique.every((u) => u.value.date != c.value.date)) {
          unique.add(c);
        }
      }
      unique.sort((a, b) => a.value.date.compareTo(b.value.date));

      if (unique.length >= 2) {
        mfgField = ExtractedField<OcrDateValue>(
          value: OcrDateValue(
            date: DateTime(unique.first.value.date.year, unique.first.value.date.month,
                unique.first.value.hasDay ? unique.first.value.date.day : 1),
            displayText: unique.first.value.displayText,
            hasDay: unique.first.value.hasDay,
          ),
          confidence: 0.42,
          rawMatch: unique.first.rawMatch,
          hadOcrCorrection: unique.first.hadOcrCorrection,
          reason: 'No MFG label detected — verify this is the manufacturing date',
        );
        expField = ExtractedField<OcrDateValue>(
          value: unique.last.value,
          confidence: 0.45,
          rawMatch: unique.last.rawMatch,
          hadOcrCorrection: unique.last.hadOcrCorrection,
          reason: 'No EXP label detected — verify this is the expiry date',
        );
        warnings.add(
          'MFG/EXP labels were not clearly visible. Earlier date assigned to MFG and later to EXP — please verify manually.',
        );
      } else if (unique.length == 1) {
        // Do not guess whether a lone unlabeled date is MFG or EXP with high confidence.
        warnings.add(
          'Found an unlabeled date (${unique.first.value.displayText}). Please verify whether it is MFG or EXP.',
        );
      }
    }

    return _DateExtractionResult(
      mfg: mfgField,
      exp: expField,
      warnings: warnings,
    );
  }

  String? _dateConfidenceReason(double confidence, bool hadOcrCorrection) {
    if (confidence < 0.70) {
      if (hadOcrCorrection) {
        return 'Dot-matrix characters repaired — verify printed date';
      }
      return 'Low OCR confidence — verify printed date';
    }
    if (hadOcrCorrection) {
      return 'Minor OCR repair applied (e.g., O→0)';
    }
    return null;
  }

  double _scoreDateConfidence({
    required double base,
    required double engineConfidence,
    required bool hadOcrCorrection,
    required bool fromNextLine,
  }) {
    var score = base * 0.50 + engineConfidence * 0.50;
    if (hadOcrCorrection) score -= 0.14;
    if (fromNextLine) score -= 0.08;

    // Never report high confidence when the OCR engine itself is unsure.
    if (engineConfidence < 0.70) {
      score = math.min(score, engineConfidence + 0.08);
    }

    return score.clamp(0.15, 0.99);
  }

  OcrDateValue _buildDateValue(_ParsedDate parsed, {required bool isExpiry}) {
    final year = parsed.year;
    final month = parsed.month;
    final mm = month.toString().padLeft(2, '0');
    if (parsed.day != null) {
      final dd = parsed.day!.toString().padLeft(2, '0');
      return OcrDateValue(
        date: DateTime(year, month, parsed.day!),
        displayText: '$dd/$mm/$year',
        hasDay: true,
      );
    }
    final normalizedDay = isExpiry ? _daysInMonth(year, month) : 1;
    return OcrDateValue(
      date: DateTime(year, month, normalizedDay),
      displayText: '$mm/$year',
      hasDay: false,
    );
  }

  /// Finds all valid calendar dates in [input], handling numeric and
  /// month-name formats plus contextual dot-matrix character repair.
  List<_ParsedDate> _findAllDatesInText(String input) {
    final results = <_ParsedDate>[];

    bool overlaps(int start, int end) {
      return results.any((r) => start < r.end && end > r.start);
    }

    // 1. DD/MM/YYYY or DD/MM/YY (numeric with /, -, or .)
    final dmyRegex = RegExp(
      r'\b([0-3OIl|S][0-9OIl|SBZG])\s*[/\-.]\s*([0-1OIl|][0-9OIl|SBZG])\s*[/\-.]\s*([12OIl|Z][0-9OIl|SBZG]{3}|[0-9OIl|SBZG]{2})\b',
    );
    for (final m in dmyRegex.allMatches(input)) {
      if (overlaps(m.start, m.end)) continue;
      final dFix = _repairNumericToken(m.group(1)!);
      final mFix = _repairNumericToken(m.group(2)!);
      final yFix = _repairNumericToken(m.group(3)!);
      final day = int.tryParse(dFix.value);
      final month = int.tryParse(mFix.value);
      final year = _expandYear(int.tryParse(yFix.value));
      if (_isValidDate(year, month, day)) {
        results.add(_ParsedDate(
          year: year!,
          month: month!,
          day: day,
          rawMatch: m.group(0)!,
          start: m.start,
          end: m.end,
          hadOcrCorrection: dFix.changed || mFix.changed || yFix.changed,
        ));
      }
    }

    // 2. YYYY-MM-DD / YYYY/MM/DD
    final ymdRegex = RegExp(
      r'\b(20[0-4][0-9])\s*[/\-.]\s*([0-1][0-9])\s*[/\-.]\s*([0-3][0-9])\b',
    );
    for (final m in ymdRegex.allMatches(input)) {
      if (overlaps(m.start, m.end)) continue;
      final year = int.tryParse(m.group(1)!);
      final month = int.tryParse(m.group(2)!);
      final day = int.tryParse(m.group(3)!);
      if (_isValidDate(year, month, day)) {
        results.add(_ParsedDate(
          year: year!,
          month: month!,
          day: day,
          rawMatch: m.group(0)!,
          start: m.start,
          end: m.end,
          hadOcrCorrection: false,
        ));
      }
    }

    // 3. DD MMM YYYY or DD-MMM-YY (e.g. 15 MAY 2027, 05-AUG-26)
    final dNameYRegex = RegExp(
      r"\b([0-3OIl|][0-9OIl|SBZG])\s*[/\-.\s]\s*([A-Z0-9]{3,9})\s*[/\-.\s',]*\s*([0-9OIl|SBZG]{4}|[0-9OIl|SBZG]{2})\b",
      caseSensitive: false,
    );
    for (final m in dNameYRegex.allMatches(input)) {
      if (overlaps(m.start, m.end)) continue;
      final monInfo = _parseMonthName(m.group(2)!);
      if (monInfo == null) continue;
      final dFix = _repairNumericToken(m.group(1)!);
      final yFix = _repairNumericToken(m.group(3)!);
      final day = int.tryParse(dFix.value);
      final year = _expandYear(int.tryParse(yFix.value));
      if (_isValidDate(year, monInfo.month, day)) {
        results.add(_ParsedDate(
          year: year!,
          month: monInfo.month,
          day: day,
          rawMatch: m.group(0)!,
          start: m.start,
          end: m.end,
          hadOcrCorrection: dFix.changed || yFix.changed || monInfo.changed,
        ));
      }
    }

    // 4. MMM YYYY or MMM-YY or MMM'27 (e.g. MAY 2027, AUG.2026, DEC'27)
    final nameYRegex = RegExp(
      r"\b([A-Z0-9]{3,9})\s*[/\-.\s',]*\s*(20[0-4][0-9]|[0-9OIl|SBZG]{2})\b",
      caseSensitive: false,
    );
    for (final m in nameYRegex.allMatches(input)) {
      if (overlaps(m.start, m.end)) continue;
      final monInfo = _parseMonthName(m.group(1)!);
      if (monInfo == null) continue;
      final yFix = _repairNumericToken(m.group(2)!);
      final rawYear = int.tryParse(yFix.value);
      // Avoid matching "MAY 10" (dosage/day) as May 2010 when no separator & year < 20.
      final sep = input.substring(m.start + m.group(1)!.length, m.end - m.group(2)!.length);
      if (yFix.value.length == 2 &&
          rawYear != null &&
          rawYear < 20 &&
          !sep.contains("'") &&
          !sep.contains('/') &&
          !sep.contains('-')) {
        continue;
      }
      final year = _expandYear(rawYear);
      if (_isValidDate(year, monInfo.month, null)) {
        results.add(_ParsedDate(
          year: year!,
          month: monInfo.month,
          day: null,
          rawMatch: m.group(0)!,
          start: m.start,
          end: m.end,
          hadOcrCorrection: yFix.changed || monInfo.changed,
        ));
      }
    }

    // 5. YYYY-MM / YYYY/MM
    final ymRegex = RegExp(
      r'\b(20[0-4][0-9])\s*[/\-.]\s*([0-1][0-9])\b',
    );
    for (final m in ymRegex.allMatches(input)) {
      if (overlaps(m.start, m.end)) continue;
      final year = int.tryParse(m.group(1)!);
      final month = int.tryParse(m.group(2)!);
      if (_isValidDate(year, month, null)) {
        results.add(_ParsedDate(
          year: year!,
          month: month!,
          day: null,
          rawMatch: m.group(0)!,
          start: m.start,
          end: m.end,
          hadOcrCorrection: false,
        ));
      }
    }

    // 6. MM/YYYY, MM-YYYY, MM.YYYY, MM/YY, MM-YY, MM.YY
    final myRegex = RegExp(
      r'\b([0-1OIl|][0-9OIl|SBZG])\s*[/\-.]\s*([12OIl|Z][0-9OIl|SBZG]{3}|[0-9OIl|SBZG]{2})\b',
    );
    for (final m in myRegex.allMatches(input)) {
      if (overlaps(m.start, m.end)) continue;
      // Never match the trailing MM/YYYY substring of an invalid DD/MM/YYYY
      // token (such as "32/05/2027").
      if (m.start > 0) {
        final prefix = input.substring(0, m.start);
        if (RegExp(r'\d\s*[/\-.]\s*$').hasMatch(prefix)) continue;
      }
      final mFix = _repairNumericToken(m.group(1)!);
      final yFix = _repairNumericToken(m.group(2)!);
      final month = int.tryParse(mFix.value);
      final year = _expandYear(int.tryParse(yFix.value));
      // Avoid matching fractions like "10/10" (10 tablets per strip) as Oct 2010.
      if (yFix.value.length == 2 && year != null && year < 2018) continue;
      if (_isValidDate(year, month, null)) {
        results.add(_ParsedDate(
          year: year!,
          month: month!,
          day: null,
          rawMatch: m.group(0)!,
          start: m.start,
          end: m.end,
          hadOcrCorrection: mFix.changed || yFix.changed,
        ));
      }
    }

    results.sort((a, b) => a.start.compareTo(b.start));
    return results;
  }

  _RepairResult _repairNumericToken(String raw) {
    final buffer = StringBuffer();
    var changed = false;
    for (var i = 0; i < raw.length; i++) {
      final ch = raw[i];
      switch (ch) {
        case 'O':
        case 'o':
        case 'Q':
          buffer.write('0');
          changed = true;
        case 'I':
        case 'l':
        case '|':
          buffer.write('1');
          changed = true;
        case 'Z':
        case 'z':
          buffer.write('2');
          changed = true;
        case 'S':
        case 's':
          buffer.write('5');
          changed = true;
        case 'G':
          buffer.write('6');
          changed = true;
        case 'B':
          buffer.write('8');
          changed = true;
        default:
          buffer.write(ch);
      }
    }
    return _RepairResult(buffer.toString(), changed);
  }

  _MonthParseResult? _parseMonthName(String raw) {
    final upper = raw.toUpperCase();
    final direct = _monthMap[upper];
    if (direct != null) {
      return _MonthParseResult(direct, false);
    }
    final fixed = _monthOcrFixes[upper];
    if (fixed != null && _monthMap.containsKey(fixed)) {
      return _MonthParseResult(_monthMap[fixed]!, true);
    }
    return null;
  }

  int? _expandYear(int? rawYear) {
    if (rawYear == null) return null;
    if (rawYear >= 2000 && rawYear <= 2045) return rawYear;
    if (rawYear >= 0 && rawYear <= 45) return 2000 + rawYear;
    return null;
  }

  bool _isValidDate(int? year, int? month, int? day) {
    if (year == null || month == null) return false;
    if (year < 2000 || year > 2045) return false;
    if (month < 1 || month > 12) return false;
    if (day != null) {
      if (day < 1 || day > _daysInMonth(year, month)) return false;
    }
    return true;
  }

  int _daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  // ---------------------------------------------------------------------------
  // Manufacturer Extraction
  // ---------------------------------------------------------------------------

  ExtractedField<String> _extractManufacturer(List<_NormalizedLine> lines) {
    // Pass 1: Explicit "Manufactured by / Mfg by / Marketed by" cue.
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final m = _mfgByLabelRegex.firstMatch(line.text);
      if (m != null) {
        final after = _cleanManufacturerText(line.text.substring(m.end));
        if (after.length >= 3) {
          return ExtractedField<String>(
            value: after,
            confidence: (0.62 + line.engineConfidence * 0.34).clamp(0.45, 0.96),
            rawMatch: line.text,
          );
        }
        if (i + 1 < lines.length) {
          final next = lines[i + 1];
          final nextClean = _cleanManufacturerText(next.text);
          if (nextClean.length >= 3 && !_boilerplateMedicineRegex.hasMatch(nextClean)) {
            final minConf = math.min(line.engineConfidence, next.engineConfidence);
            return ExtractedField<String>(
              value: nextClean,
              confidence: (0.55 + minConf * 0.32).clamp(0.40, 0.90),
              rawMatch: '${line.text} / ${next.text}',
            );
          }
        }
      }
    }

    // Pass 2: Unlabeled fallback detecting pharmaceutical company suffixes.
    for (final line in lines) {
      if (_batchLabelRegex.hasMatch(line.text) ||
          _expLabelRegex.hasMatch(line.text) ||
          _mfgLabelRegex.hasMatch(line.text)) {
        continue;
      }
      if (_companySuffixRegex.hasMatch(line.text)) {
        final cleaned = _cleanManufacturerText(line.text);
        if (cleaned.length >= 4 && cleaned.length <= 70) {
          return ExtractedField<String>(
            value: cleaned,
            confidence: (0.40 + line.engineConfidence * 0.30).clamp(0.35, 0.72),
            rawMatch: line.text,
            reason: 'Detected from company name pattern — verify manufacturer',
          );
        }
      }
    }

    return ExtractedField.missing('Manufacturer not detected — optional');
  }

  String _cleanManufacturerText(String raw) {
    var s = raw.trim();
    s = s.replaceFirst(RegExp(r'^[:=\-.]+\s*'), '');
    // Stop before trailing street address cues when separated by comma/period.
    final addrMatch = RegExp(
      r',\s*(?:PLOT|UNIT|BLOCK|SECTOR|ROAD|RD\.?|VILLAGE|AT|PO|DIST|NEAR|OPP|IND\.?\s*ESTATE|GIDC|MIDC)\b',
      caseSensitive: false,
    ).firstMatch(s);
    if (addrMatch != null) {
      s = s.substring(0, addrMatch.start).trim();
    }
    s = s.replaceAll(RegExp(r'[,.\-;:\s]+$'), '').trim();
    return s;
  }

  // ---------------------------------------------------------------------------
  // Medicine Name Extraction
  // ---------------------------------------------------------------------------

  ExtractedField<String> _extractMedicineName(
    List<_NormalizedLine> lines, {
    required MedicinePackagingFormat packagingFormat,
    required String? manufacturerText,
  }) {
    final maxBoxHeight = lines
        .map((l) => l.original.boundingBox?.height ?? 0)
        .fold<double>(0, math.max);

    final candidates = <_NameCandidate>[];

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final text = line.text.trim();
      if (text.length < 3 || text.length > 55) continue;

      // Skip obvious non-title lines.
      if (_batchLabelRegex.hasMatch(text) ||
          _expLabelRegex.hasMatch(text) ||
          _mfgLabelRegex.hasMatch(text) ||
          _mfgByLabelRegex.hasMatch(text) ||
          _boilerplateMedicineRegex.hasMatch(text) ||
          _companySuffixRegex.hasMatch(text)) {
        continue;
      }

      if (manufacturerText != null &&
          text.toUpperCase() == manufacturerText.toUpperCase()) {
        continue;
      }

      // Skip lines that are mostly digits, dates, prices, or symbols.
      final letters = RegExp(r'[A-Za-z]').allMatches(text).length;
      final digits = RegExp(r'\d').allMatches(text).length;
      if (letters < 3) continue;
      if (digits > letters) continue;
      if (_findAllDatesInText(text).isNotEmpty && letters < 8) continue;

      // Avoid picking generic single-word regulatory words.
      if (RegExp(r'^(?:TABLETS?|CAPSULES?|SYRUP|SUSPENSION|INJECTION|CREAM|GEL|DROPS?|OINTMENT|IP|BP|USP|RX|ORAL|PACK)$',
              caseSensitive: false)
          .hasMatch(text)) {
        continue;
      }

      var score = 0.48 + line.engineConfidence * 0.25;

      // Favor prominent larger font lines when bounding boxes are available.
      final height = line.original.boundingBox?.height ?? 0;
      if (maxBoxHeight > 0 && height > 0) {
        final relHeight = (height / maxBoxHeight).clamp(0.0, 1.0);
        score += relHeight * 0.18;
      } else {
        // When no bounding boxes exist (plain text), favor earlier lines slightly.
        score += math.max(0, 0.12 - (i * 0.025));
      }

      // Bonus for pharmaceutical strength/form cue alongside brand name
      // (e.g. "Ceftrilax 250", "Paracetamol Tablets IP 500 mg", "Amoxiliv 500").
      if (RegExp(r'\b(?:\d{2,4}\s*(?:MG|MCG|ML)?|PLUS|FORTE|DS|SR|ER|XR|TAB(?:LETS?)?|CAP(?:SULES?)?|SYRUP|GEL|CREAM)\b',
              caseSensitive: false)
          .hasMatch(text)) {
        score += 0.10;
      }

      // Adjust slightly for strips where brand + batch can be interleaved.
      if (packagingFormat == MedicinePackagingFormat.strip && i == 0 && letters >= 5) {
        score += 0.04;
      }

      candidates.add(_NameCandidate(
        value: _cleanMedicineName(text),
        rawMatch: text,
        score: score.clamp(0.2, 0.94),
      ));
    }

    if (candidates.isEmpty) {
      return ExtractedField.missing(
        'Medicine name not detected — enter manually',
      );
    }

    candidates.sort((a, b) => b.score.compareTo(a.score));
    final best = candidates.first;

    return ExtractedField<String>(
      value: best.value,
      confidence: best.score,
      rawMatch: best.rawMatch,
      reason: best.score < 0.70
          ? 'Verify medicine name matches packaging'
          : null,
    );
  }

  String _cleanMedicineName(String raw) {
    return raw
        .replaceAll(RegExp(r'^[•·*\-:=\s]+|[,;:\-\s]+$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}

class _NormalizedLine {
  const _NormalizedLine({
    required this.original,
    required this.text,
    required this.engineConfidence,
  });

  final OcrLineObservation original;
  final String text;
  final double engineConfidence;
}

class _BatchCandidate {
  const _BatchCandidate({
    required this.value,
    required this.rawMatch,
    required this.score,
    required this.engineConfidence,
    required this.hasExplicitLabel,
  });

  final String value;
  final String rawMatch;
  final double score;
  final double engineConfidence;
  final bool hasExplicitLabel;
}

enum _DateLabelKind { mfg, exp }

class _LabelSpan {
  const _LabelSpan({
    required this.kind,
    required this.start,
    required this.end,
    required this.labelText,
  });

  final _DateLabelKind kind;
  final int start;
  final int end;
  final String labelText;
}

class _ParsedDate {
  const _ParsedDate({
    required this.year,
    required this.month,
    required this.day,
    required this.rawMatch,
    required this.start,
    required this.end,
    required this.hadOcrCorrection,
  });

  final int year;
  final int month;
  final int? day;
  final String rawMatch;
  final int start;
  final int end;
  final bool hadOcrCorrection;
}

class _DateCandidate {
  const _DateCandidate({
    required this.value,
    required this.rawMatch,
    required this.confidence,
    required this.hadOcrCorrection,
    required this.lineIndex,
    required this.spanStart,
    required this.spanEnd,
  });

  final OcrDateValue value;
  final String rawMatch;
  final double confidence;
  final bool hadOcrCorrection;
  final int lineIndex;
  final int spanStart;
  final int spanEnd;
}

class _DateExtractionResult {
  const _DateExtractionResult({
    required this.mfg,
    required this.exp,
    required this.warnings,
  });

  final ExtractedField<OcrDateValue> mfg;
  final ExtractedField<OcrDateValue> exp;
  final List<String> warnings;
}

class _RepairResult {
  const _RepairResult(this.value, this.changed);

  final String value;
  final bool changed;
}

class _MonthParseResult {
  const _MonthParseResult(this.month, this.changed);

  final int month;
  final bool changed;
}

class _NameCandidate {
  const _NameCandidate({
    required this.value,
    required this.rawMatch,
    required this.score,
  });

  final String value;
  final String rawMatch;
  final double score;
}
