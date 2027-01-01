class SupplierStockCompany {
  const SupplierStockCompany({
    required this.name,
    required this.code,
    required this.medicinesCount,
    required this.totalUnits,
    required this.matchedBatches,
  });

  final String name;
  final String code;
  final int medicinesCount;
  final int totalUnits;
  final int matchedBatches;
}

class SupplierSampleData {
  SupplierSampleData._();

  static const String supplierName = 'Apex Pharma Distributors';
  static const String supplierSubtitle = 'Apex Pharma Distributors (Sample)';
  static const String latestAlertListVersion = '2026-11';

  static const List<SupplierStockCompany> stockCompanies = [
    SupplierStockCompany(
      name: 'Kaveri Labs',
      code: 'KVR',
      medicinesCount: 4,
      totalUnits: 860,
      matchedBatches: 1, // Ceftrilax 250 (KVR-2409A)
    ),
    SupplierStockCompany(
      name: 'Vindhya Remedies',
      code: 'VND',
      medicinesCount: 3,
      totalUnits: 540,
      matchedBatches: 0,
    ),
    SupplierStockCompany(
      name: 'Sample Pharma',
      code: 'SMP',
      medicinesCount: 1,
      totalUnits: 90,
      matchedBatches: 0,
    ),
  ];

  static int get companiesCount => stockCompanies.length;

  static int get totalMedicinesInStock =>
      stockCompanies.fold(0, (sum, c) => sum + c.medicinesCount);

  static int get totalMatchedBatches =>
      stockCompanies.fold(0, (sum, c) => sum + c.matchedBatches);
}
