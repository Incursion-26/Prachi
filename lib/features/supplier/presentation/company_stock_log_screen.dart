import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../widgets/supplier_drawer.dart';
import '../widgets/supplier_top_bar.dart';
import 'providers/supplier_stock_provider.dart';

class CompanyStockLogScreen extends ConsumerStatefulWidget {
  const CompanyStockLogScreen({
    super.key,
    this.matchedOnly = false,
  });

  final bool matchedOnly;

  @override
  ConsumerState<CompanyStockLogScreen> createState() =>
      _CompanyStockLogScreenState();
}

class _CompanyStockLogScreenState extends ConsumerState<CompanyStockLogScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final Set<String> _expandedCompanies = {'Kaveri Labs'};
  late bool _matchedOnly;

  @override
  void initState() {
    super.initState();
    _matchedOnly = widget.matchedOnly;
  }

  Future<void> _showAddStockDialog() async {
    final formKey = GlobalKey<FormState>();
    String selectedCompany = 'Kaveri Labs';
    final medicineController = TextEditingController();
    final batchController = TextEditingController();
    final quantityController = TextEditingController();
    final expiryController = TextEditingController();
    DateTime? selectedExpiry;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(sheetContext).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Add stock',
                            style:
                                Theme.of(sheetContext).textTheme.headlineSmall,
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text('Company'),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: selectedCompany,
                        items: const [
                          DropdownMenuItem(
                            value: 'Kaveri Labs',
                            child: Text('Kaveri Labs'),
                          ),
                          DropdownMenuItem(
                            value: 'Vindhya Remedies',
                            child: Text('Vindhya Remedies'),
                          ),
                          DropdownMenuItem(
                            value: 'Sample Pharma',
                            child: Text('Sample Pharma'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setSheetState(() => selectedCompany = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      const Text('Medicine name'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: medicineController,
                        textCapitalization: TextCapitalization.words,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter medicine name.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      const Text('Batch number'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: batchController,
                        textCapitalization: TextCapitalization.characters,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter batch number.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      const Text('Quantity'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) {
                          final n = int.tryParse(v?.trim() ?? '');
                          if (n == null || n <= 0) {
                            return 'Please enter a valid quantity.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      const Text('Expiry date'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: expiryController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          hintText: 'Select expiry date',
                          suffixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        onTap: () async {
                          final now = DateTime.now();
                          final picked = await showDatePicker(
                            context: sheetContext,
                            initialDate: selectedExpiry ??
                                now.add(const Duration(days: 180)),
                            firstDate: now,
                            lastDate: DateTime(now.year + 10),
                          );
                          if (picked != null) {
                            setSheetState(() {
                              selectedExpiry = picked;
                              final m = picked.month.toString().padLeft(2, '0');
                              final d = picked.day.toString().padLeft(2, '0');
                              expiryController.text =
                                  '${picked.year}-$m-$d';
                            });
                          }
                        },
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please select expiry date.'
                            : null,
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate() ||
                              selectedExpiry == null) {
                            return;
                          }
                          await ref
                              .read(supplierStockProvider.notifier)
                              .addStock(
                                companyName: selectedCompany,
                                medicineName: medicineController.text,
                                batchNumber: batchController.text,
                                quantity: int.parse(quantityController.text),
                                expiryDate: selectedExpiry!,
                              );
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Stock saved.')),
                            );
                          }
                        },
                        child: const Text('Save stock'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final allStock = ref.watch(supplierStockProvider);
    final items = _matchedOnly
        ? allStock.where((s) => s.isAlertMatch).toList()
        : allStock;

    final grouped = <String, List<SupplierStockItem>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.companyName, () => []).add(item);
    }

    return Scaffold(
      key: _scaffoldKey,
      drawer: const SupplierDrawer(
        currentItem: SupplierMenuItem.companyStockLog,
      ),
      body: SafeArea(
        child: Column(
          children: [
            SupplierTopBar(
              title: 'Company stock log',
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
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _showAddStockDialog,
                            child: const Text('Add stock'),
                          ),
                        ),
                        if (_matchedOnly) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  setState(() => _matchedOnly = false),
                              child: const Text('Show all'),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...grouped.entries.map((entry) {
                      final company = entry.key;
                      final meds = entry.value;
                      final totalUnits =
                          meds.fold<int>(0, (s, m) => s + m.quantity);
                      final isExpanded = _expandedCompanies.contains(company);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border, width: 1),
                        ),
                        child: Column(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                setState(() {
                                  if (isExpanded) {
                                    _expandedCompanies.remove(company);
                                  } else {
                                    _expandedCompanies.add(company);
                                  }
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            company,
                                            style: textTheme.titleMedium
                                                ?.copyWith(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            '${meds.length} ${meds.length == 1 ? 'medicine' : 'medicines'} · $totalUnits units',
                                            style: textTheme.bodyMedium
                                                ?.copyWith(fontSize: 13),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      isExpanded
                                          ? Icons.expand_less
                                          : Icons.expand_more,
                                      color: AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (isExpanded) ...[
                              const Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.border,
                              ),
                              ...List.generate(meds.length, (i) {
                                final m = meds[i];
                                return Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  m.medicineName,
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(fontSize: 14),
                                                ),
                                                Text(
                                                  'Batch: ${m.batchNumber} · Exp: ${m.expiryDate}',
                                                  style: textTheme.bodyMedium
                                                      ?.copyWith(fontSize: 12),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                '${m.quantity} units',
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              if (m.isAlertMatch)
                                                const Text(
                                                  'MATCH',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.error,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (i < meds.length - 1)
                                      const Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: AppColors.border,
                                      ),
                                  ],
                                );
                              }),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
