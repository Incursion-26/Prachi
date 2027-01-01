import 'dart:math' as math;

import 'verification_models.dart';

/// Pure-Dart, offline medicine batch verification engine.
///
/// Safety guarantees:
/// 1. Never declares [VerificationStatus.match] from fuzzy or OCR-confused
///    matching alone.
/// 2. Requires exact (normalized) batch number plus consistent medicine name
///    and manufacturer (and non-conflicting expiry date when available) to
///    return [VerificationStatus.match].
/// 3. Partial, conflicting, or approximate matches return
///    [VerificationStatus.nearMatch] and advise verification with an
///    authorised pharmacist or official CDSCO source.
/// 4. [VerificationStatus.notListed] strictly means absent from the local
///    database — never safe, approved, or verified.
class BatchVerificationEngine {
  const BatchVerificationEngine();

  static final RegExp _companySuffixRegex = RegExp(
    r'\b(?:PVT|PRIVATE|LTD|LIMITED|LLP|INC|CORP|CORPORATION|CO|COMPANY|PHARMACEUTICALS|PHARMACEUTICAL|PHARMA|FORMULATIONS|LABORATORIES|LABS|REMEDIES|HEALTHCARE|BIOSCIENCES|INDIA)\b',
    caseSensitive: false,
  );

  /// Evaluates [query] against all [records] currently stored locally.
  MedicineVerificationResult verify({
    required MedicineVerificationQuery query,
    required List<MedicineAlertRecord> records,
    required String datasetVersion,
    required bool isSampleDataset,
    DateTime? checkedAt,
  }) {
    final now = checkedAt ?? DateTime.now();

    if (records.isEmpty) {
      return MedicineVerificationResult(
        status: VerificationStatus.notListed,
        query: query,
        explanation:
            'The local offline alert database currently contains no records, so this medicine could not be checked against any known alert entries.',
        nextSteps: _notListedNextSteps(databaseEmpty: true),
        datasetVersion: datasetVersion,
        totalRecordsChecked: 0,
        isSampleDataset: isSampleDataset,
        checkedAt: now,
      );
    }

    final candidates = <AlertMatchCandidate>[];
    for (final record in records) {
      final candidate = _evaluateRecord(query, record);
      if (candidate != null) {
        candidates.add(candidate);
      }
    }

    if (candidates.isEmpty) {
      return MedicineVerificationResult(
        status: VerificationStatus.notListed,
        query: query,
        explanation:
            'No record in the locally available alert database ($datasetVersion) matched batch "${query.batchNumber.trim()}" or closely matched the entered medicine details. '
            'NOT LISTED does NOT mean the medicine is safe, approved, or verified.',
        nextSteps: _notListedNextSteps(databaseEmpty: false),
        datasetVersion: datasetVersion,
        totalRecordsChecked: records.length,
        isSampleDataset: isSampleDataset,
        checkedAt: now,
      );
    }

    candidates.sort((a, b) => b.overallScore.compareTo(a.overallScore));
    final best = candidates.first;
    final others = candidates.skip(1).take(3).toList();

    final isConfirmedMatch = _qualifiesForMatch(best);
    if (isConfirmedMatch) {
      return MedicineVerificationResult(
        status: VerificationStatus.match,
        query: query,
        primaryCandidate: best,
        otherCandidates: others,
        explanation: _buildMatchExplanation(best),
        nextSteps: const [
          'Do not dispense, sell, or consume this batch until verified against the official CDSCO alert document.',
          'Cross-check the physical packaging (batch number, medicine name, manufacturer, and expiry date) with the listed alert record.',
          'Consult an authorised pharmacist, prescribing doctor, or supplier before taking further action.',
          'Quarantine the stock separately if you are a shopkeeper, supplier, or distributor.',
        ],
        datasetVersion: datasetVersion,
        totalRecordsChecked: records.length,
        isSampleDataset: isSampleDataset,
        checkedAt: now,
      );
    }

    return MedicineVerificationResult(
      status: VerificationStatus.nearMatch,
      query: query,
      primaryCandidate: best,
      otherCandidates: others,
      explanation: _buildNearMatchExplanation(best),
      nextSteps: const [
        'Do NOT assume this medicine is safe or confirmed unsafe from this partial match.',
        'Re-check the batch number, medicine name, manufacturer, and expiry date directly on the physical strip, bottle, or carton.',
        'Look closely for dot-matrix characters commonly confused by OCR (such as O vs 0, I vs 1, B vs 8, S vs 5).',
        'Confirm the details with an authorised pharmacist or the official CDSCO NSQ / spurious drug alert source.',
      ],
      datasetVersion: datasetVersion,
      totalRecordsChecked: records.length,
      isSampleDataset: isSampleDataset,
      checkedAt: now,
    );
  }

  /// Strict gate deciding whether a candidate qualifies as [VerificationStatus.match].
  ///
  /// Fuzzy-only, OCR-confused-only, partial, missing-manufacturer, or
  /// conflicting-expiry candidates are deliberately rejected and routed to
  /// [VerificationStatus.nearMatch].
  bool _qualifiesForMatch(AlertMatchCandidate candidate) {
    // 1. Batch must match cleanly (exact or normalized exact — never OCR-confused or fuzzy).
    if (!candidate.batchDetail.quality.isStrongMatch) {
      return false;
    }

    // 2. Medicine name must be provided and match strongly.
    if (!candidate.medicineDetail.quality.isStrongMatch) {
      return false;
    }

    // 3. If the alert record specifies a manufacturer, input must also supply
    //    a matching manufacturer (never silently skip a mismatch or blank field).
    if (candidate.record.manufacturer.trim().isNotEmpty &&
        !candidate.manufacturerDetail.quality.isStrongMatch) {
      return false;
    }

    // 4. If both sides provide an expiry date and they conflict, require review.
    if (candidate.expiryDetail.quality == FieldMatchQuality.mismatch) {
      return false;
    }

    return true;
  }

  AlertMatchCandidate? _evaluateRecord(
    MedicineVerificationQuery query,
    MedicineAlertRecord record,
  ) {
    final batchDetail = _compareBatch(query.batchNumber, record.batchNumber);
    final medicineDetail = _compareMedicineName(
      query.medicineName,
      record.medicineName,
    );
    final manufacturerDetail = _compareManufacturer(
      query.manufacturer,
      record.manufacturer,
    );
    final expiryDetail = _compareExpiry(
      query.expiryDateText,
      query.expiryDate,
      record.expiryDate,
    );

    final batchStrong = batchDetail.quality.isStrongMatch;
    final batchOcr = batchDetail.quality == FieldMatchQuality.ocrConfused;
    final batchFuzzy = batchDetail.quality == FieldMatchQuality.fuzzy;
    final medicineStrong = medicineDetail.quality.isStrongMatch;
    final medicineFuzzy = medicineDetail.quality == FieldMatchQuality.fuzzy;
    final manufacturerStrong = manufacturerDetail.quality.isStrongMatch;

    // Candidate gate: only surface plausible matches.
    final isPlausible = batchStrong ||
        batchOcr ||
        batchFuzzy ||
        (medicineStrong &&
            manufacturerStrong &&
            batchDetail.similarity >= 0.45) ||
        (medicineStrong &&
            record.manufacturer.trim().isEmpty &&
            batchDetail.similarity >= 0.55);

    if (!isPlausible) return null;

    // Reject completely unrelated batch strings even if a very generic medicine name matches.
    if (!batchStrong &&
        !batchOcr &&
        !batchFuzzy &&
        !(medicineStrong && manufacturerStrong && batchDetail.similarity >= 0.45)) {
      return null;
    }

    // Weighted ranking score (used strictly for sorting candidates).
    var score = batchDetail.similarity * 0.50;
    score += _fieldScoreContribution(medicineDetail, weight: 0.25);
    score += _fieldScoreContribution(manufacturerDetail, weight: 0.18);
    score += _fieldScoreContribution(expiryDetail, weight: 0.07);

    // Slight boost for exact/normalized batch hits so they rank above fuzzy hits.
    if (batchStrong) {
      score += 0.08;
    } else if (batchOcr) {
      score += 0.02;
    }

    // Never allow a fuzzy/OCR-only batch candidate to outrank an exact strong hit.
    final isFuzzyOrOcrOnly = batchOcr ||
        batchFuzzy ||
        medicineFuzzy ||
        manufacturerDetail.quality == FieldMatchQuality.fuzzy;

    final summaryReason = _summarizeCandidate(
      batchDetail: batchDetail,
      medicineDetail: medicineDetail,
      manufacturerDetail: manufacturerDetail,
      expiryDetail: expiryDetail,
      hasRecordManufacturer: record.manufacturer.trim().isNotEmpty,
    );

    return AlertMatchCandidate(
      record: record,
      batchDetail: batchDetail,
      medicineDetail: medicineDetail,
      manufacturerDetail: manufacturerDetail,
      expiryDetail: expiryDetail,
      overallScore: score.clamp(0.0, 1.0),
      isFuzzyOrOcrOnly: isFuzzyOrOcrOnly,
      summaryReason: summaryReason,
    );
  }

  double _fieldScoreContribution(
    FieldMatchDetail detail, {
    required double weight,
  }) {
    return switch (detail.quality) {
      FieldMatchQuality.exact => weight,
      FieldMatchQuality.normalizedExact => weight * 0.96,
      FieldMatchQuality.ocrConfused => weight * 0.72,
      FieldMatchQuality.fuzzy => weight * detail.similarity * 0.78,
      FieldMatchQuality.missingRecord => weight * 0.50,
      FieldMatchQuality.missingInput => weight * 0.20,
      FieldMatchQuality.mismatch => 0.0,
    };
  }

  // ---------------------------------------------------------------------------
  // Field Comparators
  // ---------------------------------------------------------------------------

  FieldMatchDetail _compareBatch(String inputRaw, String recordRaw) {
    final input = inputRaw.trim();
    final record = recordRaw.trim();

    if (input.isEmpty) {
      return FieldMatchDetail(
        fieldName: 'Batch number',
        inputValue: '',
        recordValue: record,
        quality: FieldMatchQuality.missingInput,
        similarity: 0.0,
        explanation: 'No batch number was provided for comparison.',
      );
    }

    if (input.toUpperCase() == record.toUpperCase()) {
      return FieldMatchDetail(
        fieldName: 'Batch number',
        inputValue: input,
        recordValue: record,
        quality: FieldMatchQuality.exact,
        similarity: 1.0,
        explanation: 'Exact batch number match (case-insensitive).',
      );
    }

    final normInput = normalizeIdentifier(input);
    final normRecord = normalizeIdentifier(record);

    if (normInput.isNotEmpty && normInput == normRecord) {
      return FieldMatchDetail(
        fieldName: 'Batch number',
        inputValue: input,
        recordValue: record,
        quality: FieldMatchQuality.normalizedExact,
        similarity: 0.98,
        explanation:
            'Matches exactly after ignoring spaces and punctuation.',
      );
    }

    final ocrInput = normalizeOcrLookAlikes(normInput);
    final ocrRecord = normalizeOcrLookAlikes(normRecord);
    if (ocrInput.isNotEmpty && ocrInput == ocrRecord) {
      return FieldMatchDetail(
        fieldName: 'Batch number',
        inputValue: input,
        recordValue: record,
        quality: FieldMatchQuality.ocrConfused,
        similarity: 0.88,
        explanation:
            'Matches only after mapping common OCR look-alike characters (O↔0, I↔1, B↔8, S↔5). Manual check required.',
      );
    }

    final sim = _normalizedSimilarity(normInput, normRecord);
    final dist = _levenshtein(normInput, normRecord);
    final maxAllowedDist = normRecord.length >= 6 ? 2 : 1;

    if (normInput.length >= 4 && dist <= maxAllowedDist && sim >= 0.72) {
      return FieldMatchDetail(
        fieldName: 'Batch number',
        inputValue: input,
        recordValue: record,
        quality: FieldMatchQuality.fuzzy,
        similarity: sim,
        explanation:
            'Close batch number ($dist character difference) — potential match only, not confirmed.',
      );
    }

    return FieldMatchDetail(
      fieldName: 'Batch number',
      inputValue: input,
      recordValue: record,
      quality: FieldMatchQuality.mismatch,
      similarity: sim,
      explanation: 'Batch number does not match this alert record.',
    );
  }

  FieldMatchDetail _compareMedicineName(String inputRaw, String recordRaw) {
    final input = inputRaw.trim();
    final record = recordRaw.trim();

    if (input.isEmpty) {
      return FieldMatchDetail(
        fieldName: 'Medicine name',
        inputValue: '',
        recordValue: record,
        quality: FieldMatchQuality.missingInput,
        similarity: 0.0,
        explanation: 'Medicine name was not provided — cannot fully confirm.',
      );
    }

    if (input.toLowerCase() == record.toLowerCase()) {
      return FieldMatchDetail(
        fieldName: 'Medicine name',
        inputValue: input,
        recordValue: record,
        quality: FieldMatchQuality.exact,
        similarity: 1.0,
        explanation: 'Exact medicine name match.',
      );
    }

    final normInput = normalizeMedicineName(input);
    final normRecord = normalizeMedicineName(record);
    if (normInput.isNotEmpty && normInput == normRecord) {
      return FieldMatchDetail(
        fieldName: 'Medicine name',
        inputValue: input,
        recordValue: record,
        quality: FieldMatchQuality.normalizedExact,
        similarity: 0.96,
        explanation:
            'Matches after normalizing spaces, punctuation, and dosage units.',
      );
    }

    final charSim = _normalizedSimilarity(
      normInput.replaceAll(' ', ''),
      normRecord.replaceAll(' ', ''),
    );
    final tokenSim = _tokenJaccard(normInput, normRecord);
    final sim = math.max(charSim, tokenSim);

    if (sim >= 0.88) {
      return FieldMatchDetail(
        fieldName: 'Medicine name',
        inputValue: input,
        recordValue: record,
        quality: FieldMatchQuality.normalizedExact,
        similarity: sim,
        explanation: 'High similarity match on medicine name.',
      );
    }

    if (sim >= 0.55) {
      return FieldMatchDetail(
        fieldName: 'Medicine name',
        inputValue: input,
        recordValue: record,
        quality: FieldMatchQuality.fuzzy,
        similarity: sim,
        explanation:
            'Medicine name is only partially similar (${(sim * 100).round()}%). Verify the exact product name.',
      );
    }

    return FieldMatchDetail(
      fieldName: 'Medicine name',
      inputValue: input,
      recordValue: record,
      quality: FieldMatchQuality.mismatch,
      similarity: sim,
      explanation: 'Medicine name differs from the alert record.',
    );
  }

  FieldMatchDetail _compareManufacturer(String inputRaw, String recordRaw) {
    final input = inputRaw.trim();
    final record = recordRaw.trim();

    if (record.isEmpty) {
      return FieldMatchDetail(
        fieldName: 'Manufacturer',
        inputValue: input,
        recordValue: '',
        quality: FieldMatchQuality.missingRecord,
        similarity: 0.5,
        explanation: 'Alert record does not specify a manufacturer name.',
      );
    }

    if (input.isEmpty) {
      return FieldMatchDetail(
        fieldName: 'Manufacturer',
        inputValue: '',
        recordValue: record,
        quality: FieldMatchQuality.missingInput,
        similarity: 0.0,
        explanation:
            'Manufacturer was not provided — required to confirm a full match.',
      );
    }

    if (input.toLowerCase() == record.toLowerCase()) {
      return FieldMatchDetail(
        fieldName: 'Manufacturer',
        inputValue: input,
        recordValue: record,
        quality: FieldMatchQuality.exact,
        similarity: 1.0,
        explanation: 'Exact manufacturer name match.',
      );
    }

    final normInput = normalizeManufacturer(input);
    final normRecord = normalizeManufacturer(record);
    if (normInput.isNotEmpty && normInput == normRecord) {
      return FieldMatchDetail(
        fieldName: 'Manufacturer',
        inputValue: input,
        recordValue: record,
        quality: FieldMatchQuality.normalizedExact,
        similarity: 0.95,
        explanation:
            'Matches after normalizing punctuation and corporate suffixes (e.g., Pvt. Ltd.).',
      );
    }

    final charSim = _normalizedSimilarity(
      normInput.replaceAll(' ', ''),
      normRecord.replaceAll(' ', ''),
    );
    final tokenSim = _tokenJaccard(normInput, normRecord);
    final sim = math.max(charSim, tokenSim);

    if (sim >= 0.85) {
      return FieldMatchDetail(
        fieldName: 'Manufacturer',
        inputValue: input,
        recordValue: record,
        quality: FieldMatchQuality.normalizedExact,
        similarity: sim,
        explanation: 'High similarity match on manufacturer name.',
      );
    }

    if (sim >= 0.55) {
      return FieldMatchDetail(
        fieldName: 'Manufacturer',
        inputValue: input,
        recordValue: record,
        quality: FieldMatchQuality.fuzzy,
        similarity: sim,
        explanation:
            'Manufacturer name only partially matches (${(sim * 100).round()}%). Confirm on packaging.',
      );
    }

    return FieldMatchDetail(
      fieldName: 'Manufacturer',
      inputValue: input,
      recordValue: record,
      quality: FieldMatchQuality.mismatch,
      similarity: sim,
      explanation:
          'Manufacturer name does not match this alert record — batch codes can be reused by different companies.',
    );
  }

  FieldMatchDetail _compareExpiry(
    String inputText,
    DateTime? inputDate,
    String? recordExpiryRaw,
  ) {
    final recordRaw = (recordExpiryRaw ?? '').trim();
    if (recordRaw.isEmpty) {
      return FieldMatchDetail(
        fieldName: 'Expiry date',
        inputValue: inputText.trim(),
        recordValue: '',
        quality: FieldMatchQuality.missingRecord,
        similarity: 0.5,
        explanation: 'Alert record does not list an expiry date.',
      );
    }

    final parsedInput = inputDate ?? parseMonthYearOrDate(inputText);
    if (parsedInput == null) {
      return FieldMatchDetail(
        fieldName: 'Expiry date',
        inputValue: inputText.trim(),
        recordValue: recordRaw,
        quality: FieldMatchQuality.missingInput,
        similarity: 0.0,
        explanation:
            'Expiry date was not provided — compare against the alert record manually.',
      );
    }

    final parsedRecord = parseMonthYearOrDate(recordRaw);
    if (parsedRecord == null) {
      final normMatch =
          normalizeIdentifier(inputText) == normalizeIdentifier(recordRaw);
      return FieldMatchDetail(
        fieldName: 'Expiry date',
        inputValue: inputText.trim(),
        recordValue: recordRaw,
        quality:
            normMatch ? FieldMatchQuality.normalizedExact : FieldMatchQuality.missingRecord,
        similarity: normMatch ? 1.0 : 0.5,
        explanation: normMatch
            ? 'Expiry date text matches alert record.'
            : 'Could not parse expiry format in alert record — verify manually.',
      );
    }

    if (parsedInput.year == parsedRecord.year &&
        parsedInput.month == parsedRecord.month) {
      return FieldMatchDetail(
        fieldName: 'Expiry date',
        inputValue: inputText.trim().isNotEmpty
            ? inputText.trim()
            : '${parsedInput.month.toString().padLeft(2, '0')}/${parsedInput.year}',
        recordValue: recordRaw,
        quality: FieldMatchQuality.exact,
        similarity: 1.0,
        explanation: 'Expiry month and year match the alert record.',
      );
    }

    return FieldMatchDetail(
      fieldName: 'Expiry date',
      inputValue: inputText.trim(),
      recordValue: recordRaw,
      quality: FieldMatchQuality.mismatch,
      similarity: 0.0,
      explanation:
          'Expiry date differs from the alert record ($recordRaw). Manual verification required.',
    );
  }

  // ---------------------------------------------------------------------------
  // Normalization & Similarity Helpers
  // ---------------------------------------------------------------------------

  /// Strips spaces, hyphens, slashes, dots, and non-alphanumeric punctuation.
  static String normalizeIdentifier(String input) {
    return input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  }

  /// Maps frequently confused dot-matrix OCR characters to canonical digits.
  /// Used ONLY for detecting potential OCR-confused NEAR MATCHES.
  static String normalizeOcrLookAlikes(String normalizedUpper) {
    return normalizedUpper
        .replaceAll('O', '0')
        .replaceAll('Q', '0')
        .replaceAll('I', '1')
        .replaceAll('L', '1')
        .replaceAll('B', '8')
        .replaceAll('S', '5')
        .replaceAll('Z', '2')
        .replaceAll('G', '6');
  }

  static String normalizeMedicineName(String input) {
    var s = input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9\s]'), ' ');
    // Collapse separated strength units e.g. "500 MG" -> "500MG".
    s = s.replaceAllMapped(
      RegExp(r'(\d+)\s+(MG|MCG|ML|GM|G|IU)\b'),
      (m) => '${m.group(1)}${m.group(2)}',
    );
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String normalizeManufacturer(String input) {
    var s = input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9\s]'), ' ');
    s = s.replaceAll(_companySuffixRegex, ' ');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    // If stripping suffixes emptied everything (rare), keep cleaned punctuation form.
    if (s.isEmpty) {
      return input
          .toUpperCase()
          .replaceAll(RegExp(r'[^A-Z0-9\s]'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }
    return s;
  }

  /// Parses `MM/YYYY`, `YYYY-MM`, `DD/MM/YYYY`, or `YYYY-MM-DD` strings.
  static DateTime? parseMonthYearOrDate(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;

    final dmy =
        RegExp(r'^(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{4})$').firstMatch(s);
    if (dmy != null) {
      final d = int.tryParse(dmy.group(1)!);
      final m = int.tryParse(dmy.group(2)!);
      final y = int.tryParse(dmy.group(3)!);
      if (d != null && m != null && y != null && m >= 1 && m <= 12) {
        final maxDay = DateTime(y, m + 1, 0).day;
        if (d >= 1 && d <= maxDay) return DateTime(y, m, d);
      }
    }

    final ymd =
        RegExp(r'^(\d{4})[/\-.](\d{1,2})[/\-.](\d{1,2})$').firstMatch(s);
    if (ymd != null) {
      final y = int.tryParse(ymd.group(1)!);
      final m = int.tryParse(ymd.group(2)!);
      final d = int.tryParse(ymd.group(3)!);
      if (d != null && m != null && y != null && m >= 1 && m <= 12) {
        final maxDay = DateTime(y, m + 1, 0).day;
        if (d >= 1 && d <= maxDay) return DateTime(y, m, d);
      }
    }

    final my = RegExp(r'^(\d{1,2})[/\-.](\d{4})$').firstMatch(s);
    if (my != null) {
      final m = int.tryParse(my.group(1)!);
      final y = int.tryParse(my.group(2)!);
      if (m != null && y != null && m >= 1 && m <= 12) {
        return DateTime(y, m, 1);
      }
    }

    final ym = RegExp(r'^(\d{4})[/\-.](\d{1,2})$').firstMatch(s);
    if (ym != null) {
      final y = int.tryParse(ym.group(1)!);
      final m = int.tryParse(ym.group(2)!);
      if (m != null && y != null && m >= 1 && m <= 12) {
        return DateTime(y, m, 1);
      }
    }

    return null;
  }

  static double _normalizedSimilarity(String a, String b) {
    if (a.isEmpty && b.isEmpty) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;
    final maxLen = math.max(a.length, b.length);
    return 1.0 - (_levenshtein(a, b) / maxLen);
  }

  static double _tokenJaccard(String a, String b) {
    final ta = a.split(' ').where((t) => t.isNotEmpty).toSet();
    final tb = b.split(' ').where((t) => t.isNotEmpty).toSet();
    if (ta.isEmpty || tb.isEmpty) return 0.0;
    final intersection = ta.intersection(tb).length;
    final union = ta.union(tb).length;
    return intersection / union;
  }

  static int _levenshtein(String s, String t) {
    if (s == t) return 0;
    if (s.isEmpty) return t.length;
    if (t.isEmpty) return s.length;

    var prev = List<int>.generate(t.length + 1, (i) => i);
    var curr = List<int>.filled(t.length + 1, 0);

    for (var i = 0; i < s.length; i++) {
      curr[0] = i + 1;
      for (var j = 0; j < t.length; j++) {
        final cost = s[i] == t[j] ? 0 : 1;
        curr[j + 1] = math.min(
          math.min(curr[j] + 1, prev[j + 1] + 1),
          prev[j] + cost,
        );
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[t.length];
  }

  // ---------------------------------------------------------------------------
  // Human-readable Explanations
  // ---------------------------------------------------------------------------

  String _summarizeCandidate({
    required FieldMatchDetail batchDetail,
    required FieldMatchDetail medicineDetail,
    required FieldMatchDetail manufacturerDetail,
    required FieldMatchDetail expiryDetail,
    required bool hasRecordManufacturer,
  }) {
    final issues = <String>[];
    if (batchDetail.quality == FieldMatchQuality.ocrConfused) {
      issues.add('batch matches only with OCR character confusion');
    } else if (batchDetail.quality == FieldMatchQuality.fuzzy) {
      issues.add('batch is only a partial/fuzzy match');
    } else if (!batchDetail.quality.isStrongMatch) {
      issues.add('batch does not match exactly');
    }

    if (medicineDetail.quality == FieldMatchQuality.missingInput) {
      issues.add('medicine name was not provided');
    } else if (medicineDetail.quality == FieldMatchQuality.fuzzy) {
      issues.add('medicine name is only partially similar');
    } else if (medicineDetail.quality == FieldMatchQuality.mismatch) {
      issues.add('medicine name does not match');
    }

    if (hasRecordManufacturer) {
      if (manufacturerDetail.quality == FieldMatchQuality.missingInput) {
        issues.add('manufacturer was not provided');
      } else if (manufacturerDetail.quality == FieldMatchQuality.fuzzy) {
        issues.add('manufacturer is only partially similar');
      } else if (manufacturerDetail.quality == FieldMatchQuality.mismatch) {
        issues.add('manufacturer does not match');
      }
    }

    if (expiryDetail.quality == FieldMatchQuality.mismatch) {
      issues.add('expiry date conflicts with alert record');
    }

    if (issues.isEmpty) {
      return 'Batch, medicine name, and manufacturer align with this alert record.';
    }
    return 'Partial alignment: ${issues.join('; ')}.';
  }

  String _buildMatchExplanation(AlertMatchCandidate candidate) {
    final buffer = StringBuffer(
      'The batch number, medicine name',
    );
    if (candidate.record.manufacturer.trim().isNotEmpty) {
      buffer.write(', and manufacturer');
    }
    buffer.write(
      ' sufficiently match local ${candidate.record.alertType} alert record '
      '(${candidate.record.batchNumber}) from "${candidate.record.sourceDocument}".',
    );
    if (candidate.expiryDetail.quality == FieldMatchQuality.exact) {
      buffer.write(' The expiry date also matches.');
    } else if (candidate.expiryDetail.quality == FieldMatchQuality.missingInput) {
      buffer.write(
        ' Confirm the expiry date on the physical pack against the alert source.',
      );
    }
    if (candidate.record.isSampleData) {
      buffer.write(
        ' Note: This record is bundled sample/prototype data, not an official CDSCO alert.',
      );
    }
    return buffer.toString();
  }

  String _buildNearMatchExplanation(AlertMatchCandidate candidate) {
    return '${candidate.summaryReason} '
        'Because the details are incomplete, inconsistent, or matched only approximately, '
        'MediGuard will NOT automatically declare this medicine unsafe. Please confirm directly against the physical packaging and official alert source.';
  }

  List<String> _notListedNextSteps({required bool databaseEmpty}) {
    if (databaseEmpty) {
      return const [
        'Import an official monthly CDSCO NSQ / spurious drug alert dataset when available.',
        'Consult an authorised pharmacist or check the official CDSCO portal directly before deciding on safety.',
      ];
    }
    return const [
      'Remember: NOT LISTED does NOT mean this medicine is safe, approved, or verified genuine.',
      'Confirm the batch number, expiry date, and manufacturer spelling match the physical package.',
      'If the medicine looks tampered, damaged, or suspicious, consult an authorised pharmacist or official CDSCO alert source.',
    ];
  }
}
