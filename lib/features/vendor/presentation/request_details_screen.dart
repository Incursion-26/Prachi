import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared/data/supplier_requests_store.dart';

class RequestDetailsScreen extends ConsumerStatefulWidget {
  const RequestDetailsScreen({
    super.key,
    required this.requestId,
  });

  final String requestId;

  @override
  ConsumerState<RequestDetailsScreen> createState() =>
      _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends ConsumerState<RequestDetailsScreen> {
  final _messageController = TextEditingController();
  String? _messageError;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<bool> _confirmAction(String title, String body) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _acceptRequest(SupplierRequest req) async {
    final confirmed = await _confirmAction(
      'Accept request?',
      'Accept ${req.quantity} units of ${req.medicineName} from ${req.supplierName}?',
    );
    if (!confirmed || !mounted) return;

    await ref.read(supplierRequestsProvider.notifier).updateRequest(
          id: req.id,
          status: SupplierRequestStatus.accepted,
          message: _messageController.text.trim(),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request accepted.')),
      );
      context.pop();
    }
  }

  Future<void> _sendResponseOnly(SupplierRequest req) async {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) {
      setState(() => _messageError = 'Please enter a message to send.');
      return;
    }
    setState(() => _messageError = null);

    await ref.read(supplierRequestsProvider.notifier).updateRequest(
          id: req.id,
          status: SupplierRequestStatus.responded,
          message: msg,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Response sent.')),
      );
      context.pop();
    }
  }

  Future<void> _declineRequest(SupplierRequest req) async {
    final confirmed = await _confirmAction(
      'Decline request?',
      'Decline ${req.quantity} units of ${req.medicineName} from ${req.supplierName}?',
    );
    if (!confirmed || !mounted) return;

    await ref.read(supplierRequestsProvider.notifier).updateRequest(
          id: req.id,
          status: SupplierRequestStatus.declined,
          message: _messageController.text.trim(),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request declined.')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final requests = ref.watch(supplierRequestsProvider);
    final req = requests.where((r) => r.id == widget.requestId).firstOrNull;

    if (req == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Request details')),
        body: const Center(child: Text('Request not found.')),
      );
    }

    final isFinalized = req.status == SupplierRequestStatus.accepted ||
        req.status == SupplierRequestStatus.declined;

    final statusSubtitle = switch (req.status) {
      SupplierRequestStatus.newRequest => 'Waiting for response',
      SupplierRequestStatus.accepted => 'Accepted by vendor',
      SupplierRequestStatus.responded => 'Response sent',
      SupplierRequestStatus.declined => 'Declined by vendor',
    };

    final Color statusColor = switch (req.status) {
      SupplierRequestStatus.newRequest => AppColors.warning,
      SupplierRequestStatus.accepted => AppColors.primary,
      SupplierRequestStatus.declined => AppColors.error,
      SupplierRequestStatus.responded => AppColors.textSecondary,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Request details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        req.supplierName,
                        style: textTheme.titleMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                    _DetailRow(label: 'Medicine', value: req.medicineName),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                    _DetailRow(
                      label: 'Quantity',
                      value: '${req.quantity} units',
                    ),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                    _DetailRow(label: 'Region', value: req.region),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                    _DetailRow(label: 'Requested on', value: req.requestedOn),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Status',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  statusSubtitle,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            req.status.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Message to supplier',
                style: textTheme.bodyMedium?.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _messageController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Write a message...',
                  errorText: _messageError,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: isFinalized ? null : () => _acceptRequest(req),
                child: const Text('Accept request'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => _sendResponseOnly(req),
                child: const Text('Send response only'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                ),
                onPressed: isFinalized ? null : () => _declineRequest(req),
                child: const Text('Decline request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.titleMedium?.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
