import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_language.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/data/app_database.dart';
import '../../ocr/domain/ocr_scan_result.dart';
import '../../shopkeeper/presentation/providers/purchases_provider.dart';
import '../../shopkeeper/presentation/providers/suppliers_provider.dart';
import '../../verification/data/alert_database_repository.dart';
import '../../verification/domain/verification_models.dart';
import '../data/expiry_notification_service.dart';
import '../domain/expiry_models.dart';

/// Unified Add / Edit Medicine Inventory form supporting:
/// - Medicine name, manufacturer, batch number, optional manufacturing date,
///   optional expiry date, supplier name, quantity, date added, and notes.
/// - Pre-filling from an offline OCR scan ([initialScan]) so users can review
///   and correct values before saving.
/// - Automatic offline batch verification against SQLite `MedicineAlerts`.
/// - Automatic scheduling / recalculation of 30d, 7d, and expiry-day local
///   notifications in the user's selected language (EN / HI / MR).
class InventoryMedicineFormScreen extends ConsumerStatefulWidget {
  const InventoryMedicineFormScreen({
    super.key,
    this.existing,
    this.initialScan,
  });

  final Purchase? existing;
  final VerifiedMedicineScan? initialScan;

  bool get isEditing => existing != null;

  @override
  ConsumerState<InventoryMedicineFormScreen> createState() =>
      _InventoryMedicineFormScreenState();
}

class _InventoryMedicineFormScreenState
    extends ConsumerState<InventoryMedicineFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _medicineCtrl;
  late final TextEditingController _manufacturerCtrl;
  late final TextEditingController _batchCtrl;
  late final TextEditingController _supplierCtrl;
  late final TextEditingController _quantityCtrl;
  late final TextEditingController _mfgDateCtrl;
  late final TextEditingController _expiryDateCtrl;
  late final TextEditingController _supplyDateCtrl;
  late final TextEditingController _notesCtrl;

  DateTime? _mfgDate;
  DateTime? _expiryDate;
  DateTime? _supplyDate;
  int? _selectedSupplierId;
  late DateTime _dateAdded;
  bool _isSaving = false;
  String? _dateOrderError;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final s = widget.initialScan;

    _medicineCtrl = TextEditingController(
      text: e?.medicineName ?? s?.medicineName ?? '',
    );
    _manufacturerCtrl = TextEditingController(
      text: e?.manufacturer ?? s?.manufacturer ?? '',
    );
    _batchCtrl = TextEditingController(
      text: e?.batchNumber ?? s?.batchNumber ?? '',
    );
    _supplierCtrl = TextEditingController(
      text: e?.supplier ?? '',
    );
    _quantityCtrl = TextEditingController(
      text: e != null ? '${e.quantity}' : '1',
    );
    _notesCtrl = TextEditingController(
      text: e?.notes ?? '',
    );

    _mfgDate = e?.mfgDate ?? s?.mfgDate;
    _expiryDate = e?.expiryDate ?? s?.expDate;
    _supplyDate = e?.supplyDate;
    _selectedSupplierId = e?.supplierId;
    _dateAdded = e?.createdAt ?? DateTime.now();

    _mfgDateCtrl = TextEditingController(
      text: _mfgDate != null ? ExpiryCalculator.formatIsoDate(_mfgDate!) : '',
    );
    _expiryDateCtrl = TextEditingController(
      text: _expiryDate != null
          ? ExpiryCalculator.formatIsoDate(_expiryDate!)
          : '',
    );
    _supplyDateCtrl = TextEditingController(
      text: _supplyDate != null
          ? ExpiryCalculator.formatIsoDate(_supplyDate!)
          : '',
    );
  }

  @override
  void dispose() {
    _medicineCtrl.dispose();
    _manufacturerCtrl.dispose();
    _batchCtrl.dispose();
    _supplierCtrl.dispose();
    _quantityCtrl.dispose();
    _mfgDateCtrl.dispose();
    _expiryDateCtrl.dispose();
    _supplyDateCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickSupplyDate() async {
    FocusScope.of(context).unfocus();
    final initial = _supplyDate ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(DateTime(2000))
          ? DateTime(2000)
          : (initial.isAfter(DateTime(2100)) ? DateTime(2100) : initial),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: context.l10n.expirySupplyDateOptional,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _supplyDate = DateTime(picked.year, picked.month, picked.day);
      _supplyDateCtrl.text = ExpiryCalculator.formatIsoDate(_supplyDate!);
    });
  }

  Future<void> _pickDate({required bool isExpiry}) async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final current = isExpiry ? _expiryDate : _mfgDate;
    final initial = current ??
        (isExpiry
            ? now.add(const Duration(days: 180))
            : now.subtract(const Duration(days: 90)));
    final clamped = initial.isBefore(DateTime(2000))
        ? DateTime(2000)
        : (initial.isAfter(DateTime(2100)) ? DateTime(2100) : initial);

    final picked = await showDatePicker(
      context: context,
      initialDate: clamped,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: isExpiry
          ? context.l10n.expiryDateOptional
          : context.l10n.expiryMfgDateOptional,
    );
    if (!mounted || picked == null) return;

    setState(() {
      if (isExpiry) {
        _expiryDate = DateTime(picked.year, picked.month, picked.day);
        _expiryDateCtrl.text = ExpiryCalculator.formatIsoDate(_expiryDate!);
      } else {
        _mfgDate = DateTime(picked.year, picked.month, picked.day);
        _mfgDateCtrl.text = ExpiryCalculator.formatIsoDate(_mfgDate!);
      }
      _dateOrderError = null;
    });
  }

  Future<void> _pickDateAdded() async {
    FocusScope.of(context).unfocus();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateAdded.isBefore(DateTime(2000))
          ? DateTime(2000)
          : (_dateAdded.isAfter(DateTime(2100)) ? DateTime(2100) : _dateAdded),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: context.l10n.expiryDateAddedLabel,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _dateAdded = DateTime(picked.year, picked.month, picked.day);
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final l10n = context.l10n;
    if (_mfgDate != null &&
        _expiryDate != null &&
        ExpiryCalculator.dateOnly(_expiryDate!)
            .isBefore(ExpiryCalculator.dateOnly(_mfgDate!))) {
      setState(() => _dateOrderError = l10n.expiryInvalidDateOrder);
      return;
    }

    setState(() {
      _isSaving = true;
      _dateOrderError = null;
    });

    try {
      final batch = _batchCtrl.text.trim().toUpperCase();
      final medicine = _medicineCtrl.text.trim();
      final manufacturer = _manufacturerCtrl.text.trim();
      final supplier = _supplierCtrl.text.trim();
      final quantity = int.parse(_quantityCtrl.text.trim());
      final notes = _notesCtrl.text.trim();

      // Offline batch check against local SQLite alert database.
      String alertStatus = widget.existing?.alertStatus ?? 'NONE';
      try {
        final verifyRes =
            await ref.read(batchVerificationServiceProvider).verifyOffline(
                  MedicineVerificationQuery(
                    batchNumber: batch,
                    medicineName: medicine,
                    manufacturer: manufacturer,
                    expiryDate: _expiryDate,
                    expiryDateText: _expiryDate != null
                        ? ExpiryCalculator.formatIsoDate(_expiryDate!)
                        : '',
                  ),
                );
        alertStatus = switch (verifyRes.status) {
          VerificationStatus.match => 'MATCH',
          VerificationStatus.nearMatch => 'NEAR_MATCH',
          VerificationStatus.notListed => 'NONE',
        };
      } catch (_) {
        // Keep existing/default status if alert DB is unavailable.
      }

      final savedSuppliers = ref.read(suppliersProvider).value ?? [];
      int? resolvedSupplierId = _selectedSupplierId;
      if (resolvedSupplierId == null && supplier.isNotEmpty) {
        final norm = supplier.toLowerCase();
        for (final sup in savedSuppliers) {
          if (sup.name.trim().toLowerCase() == norm) {
            resolvedSupplierId = sup.id;
            break;
          }
        }
      }

      final notifier = ref.read(purchasesProvider.notifier);
      final Purchase savedItem;
      if (widget.isEditing) {
        savedItem = await notifier.updateMedicineItem(
          id: widget.existing!.id,
          batchNumber: batch,
          medicineName: medicine,
          manufacturer: manufacturer,
          supplierId: supplier.isEmpty ? null : resolvedSupplierId,
          supplier: supplier,
          quantity: quantity,
          supplyDate: _supplyDate,
          mfgDate: _mfgDate,
          expiryDate: _expiryDate,
          alertStatus: alertStatus,
          notes: notes.isEmpty ? null : notes,
          createdAt: _dateAdded,
        );
      } else {
        savedItem = await notifier.addMedicineItem(
          batchNumber: batch,
          medicineName: medicine,
          manufacturer: manufacturer,
          supplierId: supplier.isEmpty ? null : resolvedSupplierId,
          supplier: supplier,
          quantity: quantity,
          supplyDate: _supplyDate,
          mfgDate: _mfgDate,
          expiryDate: _expiryDate,
          alertStatus: alertStatus,
          notes: notes.isEmpty ? null : notes,
          createdAt: _dateAdded,
        );
      }

      final localeCode = ref.read(appLanguageProvider).code;
      final scheduledCount = await ref
          .read(expiryNotificationManagerProvider)
          .syncMedicineNotifications(
            item: savedItem,
            l10n: l10n,
            localeCode: localeCode,
          );
      ref.invalidate(scheduledExpiryLogsProvider);

      if (!mounted) return;
      final message = scheduledCount > 0
          ? l10n.expirySavedWithReminders(scheduledCount)
          : l10n.expirySavedMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      Navigator.of(context).pop(savedItem);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final savedSuppliers = ref.watch(suppliersProvider).value ?? [];
    final isFromOcr = !widget.isEditing && widget.initialScan != null;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(
          widget.isEditing ? l10n.expiryEditMedicine : l10n.expiryAddMedicine,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isFromOcr) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.document_scanner_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.expiryOcrPrefillBanner,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _medicineCtrl,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.medicineNameLabel,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.expiryFieldRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _manufacturerCtrl,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.manufacturerLabel,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _batchCtrl,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.batchNumberLabel,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.expiryFieldRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _mfgDateCtrl,
                  readOnly: true,
                  onTap: () => _pickDate(isExpiry: false),
                  decoration: InputDecoration(
                    labelText: l10n.expiryMfgDateOptional,
                    hintText: l10n.expiryDatePickerHint,
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_mfgDate != null)
                          IconButton(
                            tooltip: l10n.expiryDatePickerClear,
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              setState(() {
                                _mfgDate = null;
                                _mfgDateCtrl.clear();
                                _dateOrderError = null;
                              });
                            },
                          ),
                        IconButton(
                          tooltip: l10n.expiryMfgDateOptional,
                          icon: const Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          onPressed: () => _pickDate(isExpiry: false),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _expiryDateCtrl,
                  readOnly: true,
                  onTap: () => _pickDate(isExpiry: true),
                  decoration: InputDecoration(
                    labelText: l10n.expiryDateOptional,
                    hintText: l10n.expiryDatePickerHint,
                    errorText: _dateOrderError,
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_expiryDate != null)
                          IconButton(
                            tooltip: l10n.expiryDatePickerClear,
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              setState(() {
                                _expiryDate = null;
                                _expiryDateCtrl.clear();
                                _dateOrderError = null;
                              });
                            },
                          ),
                        IconButton(
                          tooltip: l10n.expiryDateOptional,
                          icon: const Icon(
                            Icons.event_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          onPressed: () => _pickDate(isExpiry: true),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _supplierCtrl,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _selectedSupplierId = null,
                  decoration: InputDecoration(
                    labelText: l10n.supplierLabel,
                    hintText: l10n.expirySupplierHint,
                  ),
                ),
                if (savedSuppliers.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.expirySavedSuppliersHint,
                    style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: savedSuppliers
                        .map(
                          (s) => ActionChip(
                            label: Text(
                              s.name,
                              style: const TextStyle(fontSize: 12),
                            ),
                            visualDensity: VisualDensity.compact,
                            onPressed: () => setState(() {
                              _supplierCtrl.text = s.name;
                              _selectedSupplierId = s.id;
                            }),
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _supplyDateCtrl,
                  readOnly: true,
                  onTap: _pickSupplyDate,
                  decoration: InputDecoration(
                    labelText: l10n.expirySupplyDateOptional,
                    hintText: l10n.expiryDatePickerHint,
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_supplyDate != null)
                          IconButton(
                            tooltip: l10n.expiryDatePickerClear,
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () => setState(() {
                              _supplyDate = null;
                              _supplyDateCtrl.clear();
                            }),
                          ),
                        IconButton(
                          tooltip: l10n.expirySupplyDateOptional,
                          icon: const Icon(
                            Icons.local_shipping_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          onPressed: _pickSupplyDate,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _quantityCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.quantityLabel,
                  ),
                  validator: (v) {
                    final n = int.tryParse(v?.trim() ?? '');
                    if (n == null || n < 1) {
                      return l10n.expiryInvalidQuantity;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Material(
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.today_outlined,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      l10n.expiryDateAddedLabel,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    subtitle: Text(
                      ExpiryCalculator.formatIsoDate(_dateAdded),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    trailing: TextButton(
                      onPressed: _pickDateAdded,
                      child: Text(l10n.edit),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesCtrl,
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.expiryNotesOptional,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          widget.isEditing
                              ? l10n.expirySaveChanges
                              : l10n.saveMedicine,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
