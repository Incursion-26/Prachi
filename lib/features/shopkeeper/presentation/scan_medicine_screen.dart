import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/audio/tts_audio_service.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../customer/data/customer_sample_data.dart';
import '../../customer/presentation/providers/customer_state_provider.dart';
import '../../customer/widgets/customer_drawer.dart';
import '../../customer/widgets/customer_top_bar.dart';
import '../../history/data/verification_history_repository.dart';
import '../../ocr/data/medicine_ocr_service.dart';
import '../../ocr/domain/ocr_scan_result.dart';
import '../../ocr/presentation/verify_scan_screen.dart';
import '../../supplier/widgets/supplier_drawer.dart';
import '../../supplier/widgets/supplier_top_bar.dart';
import '../../vendor/widgets/vendor_drawer.dart';
import '../../vendor/widgets/vendor_top_bar.dart';
import '../../verification/data/alert_database_repository.dart';
import '../../verification/domain/verification_models.dart';
import '../../verification/presentation/verification_result_screen.dart';
import '../widgets/shopkeeper_drawer.dart';
import '../widgets/shopkeeper_top_bar.dart';

class ScanMedicineScreen extends ConsumerStatefulWidget {
  const ScanMedicineScreen({
    super.key,
    this.isCustomer = false,
    this.isVendor = false,
    this.isSupplier = false,
  });

  final bool isCustomer;
  final bool isVendor;
  final bool isSupplier;

  @override
  ConsumerState<ScanMedicineScreen> createState() => _ScanMedicineScreenState();
}

class _ScanMedicineScreenState extends ConsumerState<ScanMedicineScreen>
    with WidgetsBindingObserver {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _batchController = TextEditingController();
  final _audioService = TtsAudioService();
  final _ocrService = MedicineOcrService();
  final _imagePicker = ImagePicker();

  CameraController? _cameraController;
  bool _isInitializingCamera = false;
  bool _cameraPermissionDenied = false;
  bool _cameraPermissionPermanentlyDenied = false;
  String? _cameraError;
  bool _torchEnabled = false;
  bool _focusIndicatorVisible = false;
  Offset? _focusPoint;

  MedicinePackagingFormat _packagingFormat = MedicinePackagingFormat.auto;
  bool _isScanning = false;
  String _scanStatusText = 'Reading medicine label offline...';
  String? _scanError;

  VerifiedMedicineScan? _verifiedScan;
  MedicineVerificationResult? _verificationResult;
  bool _isVerifying = false;
  String? _inputError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _disposeCameraController();
    } else if (state == AppLifecycleState.resumed &&
        !_isScanning &&
        !_cameraPermissionDenied &&
        _cameraController == null) {
      _initCamera();
    }
  }

  Future<void> _disposeCameraController() async {
    final controller = _cameraController;
    if (controller == null) return;
    _cameraController = null;
    _torchEnabled = false;
    try {
      await controller.dispose();
    } catch (_) {
      // Ignore disposal errors from already-released native camera handles.
    }
  }

  Future<void> _initCamera() async {
    if (_isInitializingCamera) return;
    _isInitializingCamera = true;

    if (mounted) {
      setState(() {
        _cameraPermissionDenied = false;
        _cameraPermissionPermanentlyDenied = false;
        _cameraError = null;
      });
    }

    try {
      final status = await Permission.camera.request();
      if (!mounted) return;

      if (!status.isGranted) {
        setState(() {
          _cameraPermissionDenied = true;
          _cameraPermissionPermanentlyDenied = status.isPermanentlyDenied;
        });
        return;
      }

      await _disposeCameraController();

      final cameras = await availableCameras();
      if (!mounted) return;
      if (cameras.isEmpty) {
        setState(() => _cameraError = 'No camera available on this device.');
        return;
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = await _createInitializedController(backCamera);
      if (controller == null) {
        if (mounted) {
          setState(
            () => _cameraError =
                'Camera preview unavailable. Please retry or pick a photo.',
          );
        }
        return;
      }

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() => _cameraController = controller);
    } catch (_) {
      if (mounted) {
        setState(
          () => _cameraError =
              'Camera preview unavailable. Please retry or pick a photo.',
        );
      }
    } finally {
      _isInitializingCamera = false;
    }
  }

  /// Uses high resolution for crisp small/dot-matrix text, falling back to
  /// medium if a device's camera HAL rejects the higher preset.
  Future<CameraController?> _createInitializedController(
    CameraDescription description,
  ) async {
    for (final preset in const [
      ResolutionPreset.high,
      ResolutionPreset.medium,
    ]) {
      final controller = CameraController(
        description,
        preset,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      try {
        await controller.initialize();
        try {
          await controller.setFocusMode(FocusMode.auto);
        } catch (_) {
          // FocusMode.auto is unsupported on some emulators/front cameras.
        }
        try {
          await controller.setFlashMode(FlashMode.off);
        } catch (_) {
          // Flash may be absent on some devices.
        }
        return controller;
      } catch (_) {
        await controller.dispose();
      }
    }
    return null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeCameraController();
    _ocrService.dispose();
    _batchController.dispose();
    _audioService.dispose();
    super.dispose();
  }

  Future<void> _toggleTorch() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    final next = !_torchEnabled;
    try {
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _torchEnabled = next);
    } catch (_) {
      if (mounted) {
        setState(() => _scanError = 'Flashlight is not available on this camera.');
      }
    }
  }

  Future<void> _handleTapToFocus(
    TapUpDetails details,
    BoxConstraints constraints,
  ) async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized || _isScanning) {
      return;
    }

    final dx = (details.localPosition.dx / constraints.maxWidth).clamp(0.0, 1.0);
    final dy = (details.localPosition.dy / constraints.maxHeight).clamp(0.0, 1.0);

    setState(() {
      _focusPoint = details.localPosition;
      _focusIndicatorVisible = true;
    });

    try {
      await controller.setFocusPoint(Offset(dx, dy));
      await controller.setExposurePoint(Offset(dx, dy));
    } catch (_) {
      // Some Android camera HALs omit manual focus/exposure points.
    }

    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) {
      setState(() => _focusIndicatorVisible = false);
    }
  }

  Future<void> _captureAndScan() async {
    final controller = _cameraController;
    if (_isScanning || controller == null || !controller.value.isInitialized) {
      return;
    }

    if (controller.value.isTakingPicture) return;

    setState(() {
      _isScanning = true;
      _scanError = null;
      _scanStatusText = 'Capturing image...';
    });

    XFile? captured;
    try {
      captured = await controller.takePicture();
      if (!mounted) return;
      await _runOcrAndOpenReview(
        imagePath: captured.path,
        cropToViewfinder: true,
        deleteAfterReview: true,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _scanError = 'Could not capture photo. Hold steady and try again.';
        });
      }
      if (captured != null) {
        await _safeDeleteFile(captured.path);
      }
    } finally {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  Future<void> _pickFromGalleryAndScan() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _scanError = null;
      _scanStatusText = 'Opening gallery...';
    });

    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
      );
      if (picked == null || !mounted) return;

      await _runOcrAndOpenReview(
        imagePath: picked.path,
        cropToViewfinder: false,
        deleteAfterReview: false,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _scanError = 'Could not open selected image. Please try another photo.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  Future<void> _runOcrAndOpenReview({
    required String imagePath,
    required bool cropToViewfinder,
    required bool deleteAfterReview,
  }) async {
    try {
      final extracted = await _ocrService.scanImageFile(
        imagePath,
        packagingFormat: _packagingFormat,
        cropToViewfinder: cropToViewfinder,
        onProgress: (status) {
          if (mounted) {
            setState(() => _scanStatusText = status);
          }
        },
      );

      if (!mounted) return;

      // Turn torch off before navigating to review screen to save battery.
      if (_torchEnabled && _cameraController != null) {
        try {
          await _cameraController!.setFlashMode(FlashMode.off);
          _torchEnabled = false;
        } catch (_) {}
      }

      if (!mounted) return;
      final verified = await Navigator.of(context).push<VerifiedMedicineScan>(
        MaterialPageRoute(
          builder: (_) => VerifyScanScreen(
            extractedData: extracted,
            imagePath: imagePath,
            strings: ref.read(appStringsProvider),
          ),
        ),
      );

      if (!mounted || verified == null) return;

      _batchController.text = verified.batchNumber;
      await _checkMedicine(verified: verified, openFullResult: true);
    } on FormatException {
      if (mounted) {
        setState(() {
          _scanError = 'Image format could not be read. Please retake the photo.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _scanError =
              'Offline text recognition failed. Try again or type the batch number manually.';
        });
      }
    } finally {
      if (deleteAfterReview) {
        await _safeDeleteFile(imagePath);
      }
    }
  }

  Future<void> _safeDeleteFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Non-fatal temp file cleanup.
    }
  }

  Future<void> _checkMedicine({
    VerifiedMedicineScan? verified,
    bool openFullResult = false,
  }) async {
    if (_isVerifying) return;

    final raw = (verified?.batchNumber ?? _batchController.text).trim();
    if (raw.isEmpty) {
      setState(() {
        _inputError = 'Please enter or scan a batch number.';
      });
      return;
    }

    setState(() {
      _isVerifying = true;
      _inputError = null;
      _scanError = null;
    });

    try {
      final query = MedicineVerificationQuery(
        batchNumber: raw,
        medicineName: verified?.medicineName ?? '',
        manufacturer: verified?.manufacturer ?? '',
        mfgDateText: verified?.mfgDateText ?? '',
        expiryDateText: verified?.expDateText ?? '',
        expiryDate: verified?.expDate,
      );

      final result = await ref
          .read(batchVerificationServiceProvider)
          .verifyOffline(query);

      if (!mounted) return;

      try {
        DateTime? alertLastUpdatedAt;
        try {
          final datasetInfo =
              await ref.read(alertDatabaseRepositoryProvider).getDatasetInfo();
          alertLastUpdatedAt = datasetInfo.importedAt;
        } catch (_) {
          // Best-effort metadata lookup; still record history without timestamp.
        }
        await ref
            .read(verificationHistoryRepositoryProvider)
            .recordVerificationResult(
              result,
              ocrRawText: verified?.rawOcrText ?? '',
              alertLastUpdatedAt: alertLastUpdatedAt,
            );
        ref.invalidate(verificationHistoryProvider);
      } catch (_) {
        // History logging must not block displaying the verification result.
      }

      if (!mounted) return;

      if (widget.isCustomer) {
        final displayName = query.medicineName.isNotEmpty
            ? query.medicineName
            : (result.primaryCandidate?.record.medicineName ??
                'Scanned medicine');

        ref.read(customerScanHistoryProvider.notifier).addScan(
              CustomerRecentScan(
                medicineName: displayName,
                batchNumber: raw.toUpperCase(),
                statusLabel: result.status.label,
              ),
            );
      }

      setState(() {
        _verifiedScan = verified;
        _verificationResult = result;
      });

      if (openFullResult) {
        await _openFullResultScreen(result);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _scanError =
              'Offline verification could not access the local alert database. Please retry.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  Future<void> _openFullResultScreen(MedicineVerificationResult result) async {
    final detailsNote = widget.isCustomer
        ? 'Details only. Nothing is saved to My medicines.'
        : 'Details only. Nothing is added to your purchase log.';
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => VerificationResultScreen(
          result: result,
          detailsOnlyNote: detailsNote,
        ),
      ),
    );
  }

  Future<void> _listenResult() async {
    final result = _verificationResult;
    if (result == null) return;

    final language = ref.read(appLanguageProvider);
    final role = ref.read(guidanceRoleProvider);
    final strings = AppStrings.forLanguage(language);
    final enStrings = AppStrings.forLanguage(AppLanguage.english);

    final primarySpeech = TtsAudioService.buildVerificationSpeech(
      result: result,
      strings: strings,
      role: role,
    );
    final fallbackSpeech = TtsAudioService.buildVerificationSpeech(
      result: result,
      strings: enStrings,
      role: role,
    );

    await _audioService.play(
      text: primarySpeech,
      language: language,
      fallbackText: fallbackSpeech,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      key: _scaffoldKey,
      drawer: widget.isCustomer
          ? const CustomerDrawer(currentItem: CustomerMenuItem.scanMedicine)
          : widget.isVendor
              ? const VendorDrawer(currentItem: VendorMenuItem.scanMedicine)
              : widget.isSupplier
                  ? const SupplierDrawer(
                      currentItem: SupplierMenuItem.scanMedicine,
                    )
                  : const ShopkeeperDrawer(
                      currentItem: ShopkeeperMenuItem.scanMedicine,
                    ),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.isCustomer)
              CustomerTopBar(
                title: context.l10n.menuScanMedicine,
                subtitle: null,
                showAlertsButton: false,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onAlertsTap: () {},
              )
            else if (widget.isVendor)
              VendorTopBar(
                title: context.l10n.menuScanMedicine,
                subtitle: null,
                showAlertsButton: false,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onAlertsTap: () {},
              )
            else if (widget.isSupplier)
              SupplierTopBar(
                title: context.l10n.menuScanMedicine,
                subtitle: null,
                showAlertsButton: false,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onAlertsTap: () {},
              )
            else
              ShopkeeperTopBar(
                title: context.l10n.menuScanMedicine,
                subtitle: null,
                showAlertsButton: false,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onAlertsTap: () {},
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPackagingSelector(textTheme),
                    const SizedBox(height: 10),
                    _buildCameraBox(textTheme),
                    const SizedBox(height: 10),
                    _buildScanActionRow(),
                    if (_scanError != null) ...[
                      const SizedBox(height: 10),
                      _buildScanErrorBanner(textTheme, _scanError!),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      strings.typeOrPasteBatch,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _batchController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: 'e.g. KVR-2409A',
                        errorText: _inputError,
                      ),
                      onSubmitted: (_) => _checkMedicine(),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: (_isScanning || _isVerifying)
                          ? null
                          : () => _checkMedicine(openFullResult: true),
                      child: _isVerifying
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(strings.checkMedicine),
                    ),
                    if (_verifiedScan != null) ...[
                      const SizedBox(height: 18),
                      _buildVerifiedSummaryCard(textTheme, _verifiedScan!),
                    ],
                    if (_verificationResult != null) ...[
                      const SizedBox(height: 14),
                      _buildResultCard(context, _verificationResult!),
                      const SizedBox(height: 12),
                      Text(
                        widget.isCustomer
                            ? strings.detailsOnlyCustomer
                            : strings.detailsOnlyShopkeeper,
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  _openFullResultScreen(_verificationResult!),
                              child: Text(strings.viewDetails),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _listenResult,
                              child: Text(strings.listen),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackagingSelector(TextTheme textTheme) {
    return Row(
      children: [
        const Icon(Icons.wifi_off_rounded, size: 15, color: AppColors.primary),
        const SizedBox(width: 5),
        Text(
          context.l10n.offlineOcr,
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Row(
              children: MedicinePackagingFormat.values.map((format) {
                final selected = format == _packagingFormat;
                return Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: ChoiceChip(
                    label: Text(format.localizedLabel(context.l10n)),
                    selected: selected,
                    visualDensity: VisualDensity.compact,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                    onSelected: _isScanning
                        ? null
                        : (_) => setState(() => _packagingFormat = format),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScanActionRow() {
    final controller = _cameraController;
    final canCapture =
        controller != null && controller.value.isInitialized && !_isScanning;
    final strings = ref.watch(appStringsProvider);

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: canCapture ? _captureAndScan : null,
            icon: const Icon(Icons.document_scanner_outlined, size: 18),
            label: Text(strings.captureAndScan),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _isScanning ? null : _pickFromGalleryAndScan,
            icon: const Icon(Icons.photo_library_outlined, size: 18),
            label: Text(strings.gallery),
          ),
        ),
      ],
    );
  }

  Widget _buildScanErrorBanner(TextTheme textTheme, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.errorBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 12,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraBox(TextTheme textTheme) {
    final controller = _cameraController;
    final hasPreview = controller != null && controller.value.isInitialized;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        height: 250,
        color: AppColors.textPrimary,
        child: hasPreview
            ? LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      GestureDetector(
                        onTapUp: (details) =>
                            _handleTapToFocus(details, constraints),
                        child: FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: controller.value.previewSize?.height ?? 250,
                            height: controller.value.previewSize?.width ?? 250,
                            child: CameraPreview(controller),
                          ),
                        ),
                      ),
                      // Packaging-aware viewfinder guide frame.
                      IgnorePointer(
                        child: Center(
                          child: Container(
                            width: constraints.maxWidth *
                                _packagingFormat.cropWidthFraction,
                            height: constraints.maxHeight *
                                _packagingFormat.cropHeightFraction,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.85),
                                width: 1.8,
                              ),
                            ),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  context.l10n.alignFrameHint(
                                    _packagingFormat.localizedLabel(context.l10n),
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_focusIndicatorVisible && _focusPoint != null)
                        Positioned(
                          left: _focusPoint!.dx - 20,
                          top: _focusPoint!.dy - 20,
                          child: IgnorePointer(
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.amberAccent,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Material(
                          color: Colors.black.withValues(alpha: 0.52),
                          borderRadius: BorderRadius.circular(20),
                          child: IconButton(
                            tooltip:
                                _torchEnabled ? 'Turn flash off' : 'Turn flash on',
                            icon: Icon(
                              _torchEnabled
                                  ? Icons.flash_on_rounded
                                  : Icons.flash_off_rounded,
                              color: _torchEnabled
                                  ? Colors.amberAccent
                                  : Colors.white,
                              size: 20,
                            ),
                            onPressed: _isScanning ? null : _toggleTorch,
                          ),
                        ),
                      ),
                      if (_isScanning)
                        Container(
                          color: Colors.black.withValues(alpha: 0.65),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Text(
                                    _scanStatusText,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              )
            : _buildCameraFallback(textTheme),
      ),
    );
  }

  Widget _buildCameraFallback(TextTheme textTheme) {
    final l10n = context.l10n;
    if (_isInitializingCamera) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.startingCamera,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _cameraPermissionDenied
                  ? Icons.no_photography_outlined
                  : Icons.camera_alt_outlined,
              color: Colors.white70,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              _cameraPermissionDenied
                  ? (_cameraPermissionPermanentlyDenied
                      ? l10n.cameraPermissionPermanent
                      : l10n.cameraPermissionRequired)
                  : (_cameraError ?? l10n.cameraUnavailable),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 10),
            if (_cameraPermissionPermanentlyDenied)
              TextButton(
                onPressed: () async {
                  await openAppSettings();
                },
                child: Text(
                  l10n.openAppSettings,
                  style: const TextStyle(color: Colors.white),
                ),
              )
            else
              TextButton(
                onPressed: _initCamera,
                child: Text(
                  _cameraPermissionDenied
                      ? l10n.grantCameraPermission
                      : l10n.retryCamera,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerifiedSummaryCard(
    TextTheme textTheme,
    VerifiedMedicineScan scan,
  ) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.fact_check_outlined,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.scannedVerifiedDetails,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 13,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (scan.medicineName.isNotEmpty)
            _CompactInfoRow(label: l10n.medicineNameLabel, value: scan.medicineName),
          _CompactInfoRow(label: l10n.batchNumberLabel, value: scan.batchNumber),
          if (scan.mfgDateText.isNotEmpty)
            _CompactInfoRow(label: 'MFG', value: scan.mfgDateText),
          if (scan.expDateText.isNotEmpty)
            _CompactInfoRow(label: 'EXP', value: scan.expDateText),
          if (scan.manufacturer.isNotEmpty)
            _CompactInfoRow(label: l10n.manufacturerLabel, value: scan.manufacturer),
        ],
      ),
    );
  }

  Widget _buildResultCard(
    BuildContext context,
    MedicineVerificationResult result,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final matched = result.primaryCandidate?.record;

    final (verdictLabel, verdictColor) = switch (result.status) {
      VerificationStatus.match => (l10n.statusMatch, AppColors.error),
      VerificationStatus.nearMatch => (l10n.statusNearMatch, AppColors.warning),
      VerificationStatus.notListed => (l10n.statusNotListed, AppColors.textPrimary),
    };

    final headerSubtitle = matched != null
        ? '${matched.medicineName} · ${matched.batchNumber}'
        : '${l10n.colBatch} · ${result.query.batchNumber.toUpperCase()}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.verificationResultTitle,
            style: textTheme.titleMedium?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            headerSubtitle,
            style: textTheme.bodyMedium?.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          _ResultRow(
            label: l10n.alertStatusLabel,
            value: verdictLabel,
            valueColor: verdictColor,
          ),
          if (result.status == VerificationStatus.notListed) ...[
            const Divider(height: 1, thickness: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                l10n.statusNotListedSubtitle,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          _ResultRow(
            label: l10n.alertTypeLabel,
            value: matched?.alertType ?? l10n.notProvided,
            valueColor: AppColors.textPrimary,
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          _ResultRow(
            label: l10n.allergyFlagLabel,
            value: matched?.allergyFlag ?? l10n.notProvided,
            valueColor: matched != null && matched.allergyFlag != 'None'
                ? AppColors.warning
                : AppColors.textPrimary,
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _CompactInfoRow extends StatelessWidget {
  const _CompactInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.isLast = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(top: 12, bottom: isLast ? 0 : 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(fontSize: 14),
            ),
          ),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
