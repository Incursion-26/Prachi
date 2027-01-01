import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'alert_database_repository.dart';

/// Outcome of a manual or scheduled monthly offline alert database update check.
enum AlertUpdateStatus {
  updated,
  upToDate,
  offline,
  notConfigured,
  rejectedUntrustedSource,
  failed,
}

/// Result returned by [AlertUpdateService.checkAndApplyUpdate].
class AlertUpdateResult {
  const AlertUpdateResult({
    required this.status,
    required this.message,
    this.version,
    this.insertedCount = 0,
    this.updatedCount = 0,
    this.duplicateCount = 0,
    this.skippedInvalidCount = 0,
  });

  final AlertUpdateStatus status;
  final String message;
  final String? version;
  final int insertedCount;
  final int updatedCount;
  final int duplicateCount;
  final int skippedInvalidCount;
}

/// Metadata manifest served by a verified HTTPS monthly alert feed.
class RemoteAlertManifest {
  const RemoteAlertManifest({
    required this.version,
    required this.datasetUrl,
    required this.format,
    required this.sourceLabel,
    required this.sourceOrganisation,
    required this.isOfficial,
    this.datasetMonth,
    this.sha256,
    this.notes,
  });

  final String version;
  final String datasetUrl;

  /// `json` or `csv`.
  final String format;
  final String sourceLabel;
  final String sourceOrganisation;
  final bool isOfficial;
  final String? datasetMonth;
  final String? sha256;
  final String? notes;

  factory RemoteAlertManifest.fromJson(Map<String, dynamic> json) {
    String req(String key) {
      final v = json[key];
      if (v is! String || v.trim().isEmpty) {
        throw FormatException('Update manifest missing required "$key".');
      }
      return v.trim();
    }

    String? opt(String key) {
      final v = json[key];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    final format = (opt('format') ?? 'json').toLowerCase();
    if (format != 'json' && format != 'csv') {
      throw FormatException('Unsupported alert dataset format "$format".');
    }

    return RemoteAlertManifest(
      version: req('version'),
      datasetUrl: req('datasetUrl'),
      format: format,
      sourceLabel: req('sourceLabel'),
      sourceOrganisation: req('sourceOrganisation'),
      isOfficial: json['isOfficial'] == true,
      datasetMonth: opt('datasetMonth'),
      sha256: opt('sha256')?.toLowerCase(),
      notes: opt('notes'),
    );
  }
}

/// Abstract transport allowing deterministic unit testing without real network calls.
abstract class AlertUpdateTransport {
  Future<bool> hasConnectivity();
  Future<String> getHttpsText(Uri uri, {Duration timeout});
}

/// Default HTTPS-only transport backed by `dart:io` [HttpClient].
class DartIoAlertUpdateTransport implements AlertUpdateTransport {
  DartIoAlertUpdateTransport({this.maxPayloadBytes = 15 * 1024 * 1024});

  final int maxPayloadBytes;

  @override
  Future<bool> hasConnectivity() async {
    try {
      final result = await InternetAddress.lookup('cdsco.gov.in')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String> getHttpsText(
    Uri uri, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    if (uri.scheme.toLowerCase() != 'https') {
      throw const FormatException(
        'Refused insecure download. Only HTTPS URLs are permitted.',
      );
    }

    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(uri).timeout(timeout);
      request.followRedirects = true;
      request.maxRedirects = 3;
      final response = await request.close().timeout(timeout);

      // Guard against an HTTPS URL redirecting down to cleartext HTTP.
      final finalRedirect = response.redirects.isNotEmpty
          ? response.redirects.last.location
          : uri;
      if (finalRedirect.scheme.toLowerCase() != 'https') {
        throw const FormatException(
          'Download redirected to an insecure non-HTTPS URL and was blocked.',
        );
      }

      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'Update server returned HTTP ${response.statusCode}.',
          uri: uri,
        );
      }

      final bytes = <int>[];
      await for (final chunk in response.timeout(timeout)) {
        bytes.addAll(chunk);
        if (bytes.length > maxPayloadBytes) {
          throw const FormatException('Downloaded update exceeded maximum safe size.');
        }
      }
      return utf8.decode(bytes);
    } finally {
      client.close(force: true);
    }
  }
}

/// Manages monthly offline alert database updates safely.
///
/// Security & reliability guarantees:
/// - **Offline-first:** never blocks medicine verification when disconnected.
/// - **HTTPS-only & allowlisted hosts:** rejects non-HTTPS URLs and untrusted
///   domains before making any request or committing data.
/// - **Integrity checks:** verifies SHA-256 checksum when provided by manifest.
/// - **Atomic commits:** delegates to [AlertDatabaseRepository] so existing
///   records remain intact if download, validation, or SQLite insert fails.
/// - **Honest default:** when no verified manifest URL is configured, reports
///   [AlertUpdateStatus.notConfigured] instead of faking an official update.
class AlertUpdateService {
  AlertUpdateService({
    required this._repository,
    AlertUpdateTransport? transport,
    this.manifestUrl,
    Set<String>? trustedHosts,
    this.backupHook,
  })  : _transport = transport ?? DartIoAlertUpdateTransport(),
        _trustedHosts = trustedHosts ?? defaultTrustedHosts;

  final AlertDatabaseRepository _repository;
  final AlertUpdateTransport _transport;

  /// Verified HTTPS manifest URL for monthly official CDSCO alert bundles.
  /// Remains `null` until an official feed endpoint is configured.
  final String? manifestUrl;

  final Set<String> _trustedHosts;

  /// Optional callback run before applying a validated remote dataset (e.g.
  /// creating an on-disk SQLite snapshot backup).
  final Future<void> Function(String version)? backupHook;

  static const Set<String> defaultTrustedHosts = {
    'cdsco.gov.in',
    'www.cdsco.gov.in',
    'cdscoonline.gov.in',
  };

  Future<bool> hasInternetConnectivity() => _transport.hasConnectivity();

  /// Validates that [rawUrl] uses HTTPS and belongs to [_trustedHosts] (exact
  /// match or subdomain match).
  Uri validateTrustedHttpsUri(String rawUrl) {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw FormatException('Invalid update URL: "$rawUrl".');
    }
    if (uri.scheme.toLowerCase() != 'https') {
      throw FormatException(
        'Insecure URL rejected ("$rawUrl"). Updates must use HTTPS.',
      );
    }
    final host = uri.host.toLowerCase();
    final trusted = _trustedHosts.any((allowed) {
      final norm = allowed.toLowerCase();
      return host == norm || host.endsWith('.$norm');
    });
    if (!trusted) {
      throw FormatException(
        'Untrusted update host "$host". Update aborted for security.',
      );
    }
    return uri;
  }

  /// Checks connectivity, downloads manifest + monthly dataset over HTTPS,
  /// validates source/checksum/schema, and commits atomically to SQLite.
  Future<AlertUpdateResult> checkAndApplyUpdate({
    bool replaceSampleDataOnOfficial = true,
  }) async {
    final configuredUrl = manifestUrl?.trim();
    if (configuredUrl == null || configuredUrl.isEmpty) {
      return const AlertUpdateResult(
        status: AlertUpdateStatus.notConfigured,
        message:
            'No official CDSCO monthly update feed URL is configured yet. '
            'You can still verify offline with existing local records or import verified CSV/JSON files.',
      );
    }

    late final Uri manifestUri;
    try {
      manifestUri = validateTrustedHttpsUri(configuredUrl);
    } on FormatException catch (e) {
      await _repository.recordUpdateFailure(
        version: 'manifest-rejected',
        sourceLabel: 'Remote update check',
        sourceUrl: configuredUrl,
        reason: e.message,
      );
      return AlertUpdateResult(
        status: AlertUpdateStatus.rejectedUntrustedSource,
        message: e.message,
      );
    }

    final online = await _transport.hasConnectivity();
    if (!online) {
      return const AlertUpdateResult(
        status: AlertUpdateStatus.offline,
        message:
            'No internet connection detected. MediGuard will continue verifying offline using locally stored records.',
      );
    }

    RemoteAlertManifest? manifest;
    try {
      final manifestText = await _transport.getHttpsText(manifestUri);
      final manifestJson = jsonDecode(manifestText);
      if (manifestJson is! Map<String, dynamic>) {
        throw const FormatException('Update manifest must be a JSON object.');
      }
      manifest = RemoteAlertManifest.fromJson(manifestJson);

      if (!manifest.isOfficial) {
        throw const FormatException(
          'Remote manifest is not marked as an official verified alert dataset.',
        );
      }

      // Skip redundant download if this exact version was already imported.
      if (await _repository.hasSuccessfulVersion(manifest.version)) {
        return AlertUpdateResult(
          status: AlertUpdateStatus.upToDate,
          version: manifest.version,
          message:
              'Alert database is already up to date (version ${manifest.version}).',
        );
      }

      final datasetUri = validateTrustedHttpsUri(manifest.datasetUrl);
      final payload = await _transport.getHttpsText(datasetUri);

      // Verify SHA-256 checksum whenever published by the manifest.
      final actualSha256 = sha256.convert(utf8.encode(payload)).toString();
      if (manifest.sha256 != null && actualSha256 != manifest.sha256) {
        throw const FormatException(
          'Downloaded dataset failed SHA-256 integrity verification.',
        );
      }

      // Optional on-disk SQLite snapshot backup before modifying records.
      if (backupHook != null) {
        await backupHook!(manifest.version);
      }

      final report = manifest.format == 'csv'
          ? await _repository.importCsvDatasetReport(
              rawCsv: payload,
              version: manifest.version,
              sourceLabel: manifest.sourceLabel,
              sourceOrganisation: manifest.sourceOrganisation,
              datasetMonth: manifest.datasetMonth,
              sourceUrl: datasetUri.toString(),
              isOfficial: true,
              replaceSampleData: replaceSampleDataOnOfficial,
              checksumSha256: actualSha256,
              notes: manifest.notes,
            )
          : await _repository.importMonthlyJsonBundleReport(
              payload,
              replaceSampleData: replaceSampleDataOnOfficial,
              sourceUrlOverride: datasetUri.toString(),
              checksumSha256: actualSha256,
            );

      return AlertUpdateResult(
        status: AlertUpdateStatus.updated,
        version: report.version,
        insertedCount: report.insertedCount,
        updatedCount: report.updatedCount,
        duplicateCount: report.duplicateCount,
        skippedInvalidCount: report.skippedInvalidCount,
        message:
            'Database updated to ${report.version}: ${report.insertedCount} added, '
            '${report.updatedCount} updated, ${report.duplicateCount} duplicate(s) skipped'
            '${report.skippedInvalidCount > 0 ? ', ${report.skippedInvalidCount} invalid row(s) skipped.' : '.'}',
      );
    } on FormatException catch (e) {
      final isSecurity = e.message.toLowerCase().contains('untrusted') ||
          e.message.toLowerCase().contains('insecure') ||
          e.message.toLowerCase().contains('https');
      await _repository.recordUpdateFailure(
        version: manifest?.version ?? 'unknown-remote',
        sourceLabel: manifest?.sourceLabel ?? 'Remote monthly update',
        sourceUrl: manifest?.datasetUrl ?? manifestUri.toString(),
        reason: e.message,
      );
      return AlertUpdateResult(
        status: isSecurity
            ? AlertUpdateStatus.rejectedUntrustedSource
            : AlertUpdateStatus.failed,
        version: manifest?.version,
        message:
            'Update rejected — existing local records were preserved. Reason: ${e.message}',
      );
    } catch (e) {
      await _repository.recordUpdateFailure(
        version: manifest?.version ?? 'unknown-remote',
        sourceLabel: manifest?.sourceLabel ?? 'Remote monthly update',
        sourceUrl: manifest?.datasetUrl ?? manifestUri.toString(),
        reason: e.toString(),
      );
      return AlertUpdateResult(
        status: AlertUpdateStatus.failed,
        version: manifest?.version,
        message:
            'Update failed — existing local records were preserved. ($e)',
      );
    }
  }
}
