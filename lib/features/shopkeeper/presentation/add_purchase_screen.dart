import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../data/shopkeeper_sample_data.dart';
import '../widgets/shopkeeper_drawer.dart';
import '../widgets/shopkeeper_top_bar.dart';
import 'providers/purchases_provider.dart';
import 'providers/suppliers_provider.dart';

class AddPurchaseScreen extends ConsumerStatefulWidget {
  const AddPurchaseScreen({super.key});

  @override
  ConsumerState<AddPurchaseScreen> createState() => _AddPurchaseScreenState();
}

class _AddPurchaseScreenState extends ConsumerState<AddPurchaseScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();

  final _batchController = TextEditingController();
  final _medicineController = TextEditingController();
  final _supplierController = TextEditingController();
  final _quantityController = TextEditingController();
  final _expiryController = TextEditingController();

  DateTime? _selectedExpiry;
  CameraController? _cameraController;
  bool _cameraPermissionDenied = false;
  String? _cameraError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    setState(() {
      _cameraPermissionDenied = false;
      _cameraError = null;
    });

    final status = await Permission.camera.request();
    if (!mounted) return;

    if (!status.isGranted) {
      setState(() => _cameraPermissionDenied = true);
      return;
    }

    try {
      final cameras = await availableCameras();
      if (!mounted) return;
      if (cameras.isEmpty) {
        setState(() => _cameraError = 'No camera available on this device.');
        return;
      }
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _cameraController = controller);
    } catch (_) {
      if (mounted) {
        setState(() => _cameraError = 'Camera preview unavailable.');
      }
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _batchController.dispose();
    _medicineController.dispose();
    _supplierController.dispose();
    _quantityController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpiry ?? now.add(const Duration(days: 180)),
      firstDate: now,
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedExpiry = picked;
        final m = picked.month.toString().padLeft(2, '0');
        final d = picked.day.toString().padLeft(2, '0');
        _expiryController.text = '${picked.year}-$m-$d';
      });
    }
  }

  Future<void> _savePurchase() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedExpiry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.shopPickExpiryRequired)),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final verdict = await ref.read(purchasesProvider.notifier).addPurchase(
            batchNumber: _batchController.text.trim(),
            medicineName: _medicineController.text.trim(),
            supplier: _supplierController.text.trim(),
            quantity: int.parse(_quantityController.text.trim()),
            expiryDate: _selectedExpiry!,
          );

      if (!mounted) return;
      final verdictMsg = switch (verdict) {
        BatchCheckVerdict.match => 'Saved. Alert check: MATCH found!',
        BatchCheckVerdict.nearMatch =>
          'Saved. Alert check: NEAR MATCH found!',
        BatchCheckVerdict.noAlert => 'Saved. Alert check: No alert found.',
      };

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(verdictMsg)),
      );

      _formKey.currentState!.reset();
      _batchController.clear();
      _medicineController.clear();
      _supplierController.clear();
      _quantityController.clear();
      _expiryController.clear();
      setState(() => _selectedExpiry = null);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const ShopkeeperDrawer(
        currentItem: ShopkeeperMenuItem.addPurchase,
      ),
      body: SafeArea(
        child: Column(
          children: [
            ShopkeeperTopBar(
              title: 'Add purchase',
              subtitle: null,
              showAlertsButton: false,
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () {},
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCameraBox(textTheme),
                      const SizedBox(height: 16),
                      Text(
                        'Or type / paste batch number',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _batchController,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'e.g. KVR-2409A',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter batch number.'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Medicine name',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _medicineController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Ceftrilax 250',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter medicine name.'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Supplier',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Builder(
                        builder: (context) {
                          final savedSuppliers =
                              ref.watch(suppliersProvider).value ?? [];
                          final supplierNames = [
                            ...ShopkeeperSampleData.sampleSuppliers
                                .map((s) => s.name),
                            ...savedSuppliers.map((s) => s.name),
                          ];
                          final currentValue = supplierNames
                                  .contains(_supplierController.text)
                              ? _supplierController.text
                              : null;

                          return DropdownButtonFormField<String>(
                            initialValue: currentValue,
                            decoration: const InputDecoration(
                              hintText: 'Select supplier',
                            ),
                            items: supplierNames
                                .map(
                                  (name) => DropdownMenuItem(
                                    value: name,
                                    child: Text(name),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                _supplierController.text = value;
                              }
                            },
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Please select a supplier.'
                                : null,
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Quantity',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          hintText: 'e.g. 20',
                        ),
                        validator: (v) {
                          final n = int.tryParse(v?.trim() ?? '');
                          if (n == null || n <= 0) {
                            return 'Please enter a valid quantity.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Expiry date',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _expiryController,
                        readOnly: true,
                        onTap: _pickExpiryDate,
                        decoration: const InputDecoration(
                          hintText: 'Select expiry date',
                          suffixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please select expiry date.'
                            : null,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _isSaving ? null : _savePurchase,
                        child: _isSaving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Save purchase'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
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
        height: 170,
        color: AppColors.textPrimary,
        child: hasPreview
            ? FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: controller.value.previewSize?.height ?? 170,
                  height: controller.value.previewSize?.width ?? 170,
                  child: CameraPreview(controller),
                ),
              )
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _cameraPermissionDenied
                            ? 'Camera permission is required for live preview.'
                            : (_cameraError ?? 'Camera preview'),
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      if (_cameraPermissionDenied) ...[
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: _initCamera,
                          child: const Text(
                            'Grant camera permission',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
