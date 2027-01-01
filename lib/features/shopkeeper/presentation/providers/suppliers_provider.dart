import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/data/app_database.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class SuppliersNotifier extends AsyncNotifier<List<Supplier>> {
  @override
  Future<List<Supplier>> build() async {
    return ref.read(appDatabaseProvider).getAllSuppliers();
  }

  Future<int> addSupplier({
    required String name,
    String phone = '',
    String address = '',
    String referenceId = '',
  }) async {
    final id = await ref.read(appDatabaseProvider).insertSupplier(
          name: name,
          phone: phone,
          address: address,
          referenceId: referenceId,
        );
    final updated = await ref.read(appDatabaseProvider).getAllSuppliers();
    state = AsyncData(updated);
    return id;
  }

  Future<void> updateSupplier({
    required int id,
    required String name,
    String phone = '',
    String address = '',
    String referenceId = '',
  }) async {
    await ref.read(appDatabaseProvider).updateSupplier(
          id: id,
          name: name,
          phone: phone,
          address: address,
          referenceId: referenceId,
        );
    final updated = await ref.read(appDatabaseProvider).getAllSuppliers();
    state = AsyncData(updated);
  }
}

final suppliersProvider =
    AsyncNotifierProvider<SuppliersNotifier, List<Supplier>>(
  SuppliersNotifier.new,
);
