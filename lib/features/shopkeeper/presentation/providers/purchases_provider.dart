import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/data/app_database.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/shopkeeper_sample_data.dart';

class PurchasesNotifier extends AsyncNotifier<List<Purchase>> {
  @override
  Future<List<Purchase>> build() async {
    return ref.read(appDatabaseProvider).getAllPurchases();
  }

  Future<BatchCheckVerdict> addPurchase({
    required String batchNumber,
    required String medicineName,
    required String supplier,
    required int quantity,
    required DateTime? expiryDate,
    String manufacturer = '',
    DateTime? mfgDate,
    String? notes,
  }) async {
    final check = ShopkeeperSampleData.checkBatch(batchNumber);
    final alertStatus = switch (check.verdict) {
      BatchCheckVerdict.match => 'MATCH',
      BatchCheckVerdict.nearMatch => 'NEAR_MATCH',
      BatchCheckVerdict.noAlert => 'NONE',
    };

    await ref.read(appDatabaseProvider).insertPurchase(
          batchNumber: batchNumber,
          medicineName: medicineName,
          manufacturer: manufacturer,
          supplier: supplier,
          quantity: quantity,
          mfgDate: mfgDate,
          expiryDate: expiryDate,
          alertStatus: alertStatus,
          notes: notes,
        );

    final updated = await ref.read(appDatabaseProvider).getAllPurchases();
    state = AsyncData(updated);
    return check.verdict;
  }

  Future<Purchase> addMedicineItem({
    required String batchNumber,
    required String medicineName,
    required String supplier,
    int? supplierId,
    required int quantity,
    DateTime? supplyDate,
    required DateTime? expiryDate,
    required String alertStatus,
    String manufacturer = '',
    DateTime? mfgDate,
    String? notes,
    DateTime? createdAt,
  }) async {
    final db = ref.read(appDatabaseProvider);
    final id = await db.insertPurchase(
      batchNumber: batchNumber,
      medicineName: medicineName,
      manufacturer: manufacturer,
      supplierId: supplierId,
      supplier: supplier,
      quantity: quantity,
      supplyDate: supplyDate,
      mfgDate: mfgDate,
      expiryDate: expiryDate,
      alertStatus: alertStatus,
      notes: notes,
      createdAt: createdAt,
    );
    final updated = await db.getAllPurchases();
    state = AsyncData(updated);
    return (await db.getPurchaseById(id))!;
  }

  Future<Purchase> updateMedicineItem({
    required int id,
    required String batchNumber,
    required String medicineName,
    required String supplier,
    int? supplierId,
    required int quantity,
    DateTime? supplyDate,
    required DateTime? expiryDate,
    required String alertStatus,
    String manufacturer = '',
    DateTime? mfgDate,
    String? notes,
    DateTime? createdAt,
  }) async {
    final db = ref.read(appDatabaseProvider);
    await db.updatePurchase(
      id: id,
      batchNumber: batchNumber,
      medicineName: medicineName,
      manufacturer: manufacturer,
      supplierId: supplierId,
      supplier: supplier,
      quantity: quantity,
      supplyDate: supplyDate,
      mfgDate: mfgDate,
      expiryDate: expiryDate,
      alertStatus: alertStatus,
      notes: notes,
      createdAt: createdAt,
    );
    final updated = await db.getAllPurchases();
    state = AsyncData(updated);
    return (await db.getPurchaseById(id))!;
  }

  Future<void> deleteMedicineItem(int id) async {
    final db = ref.read(appDatabaseProvider);
    await db.deletePurchase(id);
    final updated = await db.getAllPurchases();
    state = AsyncData(updated);
  }
}

final purchasesProvider =
    AsyncNotifierProvider<PurchasesNotifier, List<Purchase>>(
  PurchasesNotifier.new,
);
