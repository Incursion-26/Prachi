import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/data/supplier_requests_store.dart';
import '../data/supplier_sample_data.dart';
import '../widgets/supplier_drawer.dart';
import '../widgets/supplier_top_bar.dart';

class RequestMedicinesScreen extends ConsumerStatefulWidget {
  const RequestMedicinesScreen({super.key});

  @override
  ConsumerState<RequestMedicinesScreen> createState() =>
      _RequestMedicinesScreenState();
}

class _RequestMedicinesScreenState
    extends ConsumerState<RequestMedicinesScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();

  String _selectedCompany = 'Kaveri Labs';
  String _selectedRegion = 'Pune';
  final _medicineController = TextEditingController();
  final _quantityController = TextEditingController();
  final _noteController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _medicineController.dispose();
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await ref.read(supplierRequestsProvider.notifier).addRequest(
            supplierName: SupplierSampleData.supplierName,
            companyName: _selectedCompany,
            medicineName: _medicineController.text,
            quantity: int.parse(_quantityController.text.trim()),
            region: _selectedRegion,
            note: _noteController.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request sent.')),
      );
      context.go(SupplierMenuItem.myRequests.route);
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
      drawer: const SupplierDrawer(
        currentItem: SupplierMenuItem.requestMedicines,
      ),
      body: SafeArea(
        child: Column(
          children: [
            SupplierTopBar(
              title: 'Request medicines',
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
                      Text(
                        'Company',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCompany,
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
                            setState(() => _selectedCompany = v);
                          }
                        },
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
                          hintText: 'e.g. 200',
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
                        'My region',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedRegion,
                        items: const [
                          DropdownMenuItem(value: 'Pune', child: Text('Pune')),
                          DropdownMenuItem(
                            value: 'Mumbai',
                            child: Text('Mumbai'),
                          ),
                          DropdownMenuItem(
                            value: 'Bengaluru',
                            child: Text('Bengaluru'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _selectedRegion = v);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Note (optional)',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _noteController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'Optional note for the vendor',
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Sent to the vendor of this company in your region.',
                        style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: _isSaving ? null : _sendRequest,
                        child: _isSaving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Send request'),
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
}
