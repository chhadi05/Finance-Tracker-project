import 'package:get_storage/get_storage.dart';

import '../models/transaction_model.dart';

/// Where transactions are kept. The controller only talks to this interface,
/// so tests can swap in [InMemoryTransactionRepository].
abstract class TransactionRepository {
  List<TransactionModel> loadAll();
  Future<void> saveAll(List<TransactionModel> items);

  /// False until something has been saved at least once (first launch).
  bool get hasSavedData;
}

/// Saves transactions on the device with GetStorage.
class GetStorageTransactionRepository implements TransactionRepository {
  static const _key = 'transactions';
  final GetStorage _box;

  GetStorageTransactionRepository([GetStorage? box]) : _box = box ?? GetStorage();

  @override
  List<TransactionModel> loadAll() {
    final raw = _box.read<List<dynamic>>(_key) ?? const [];
    return raw
        .map((e) => TransactionModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> saveAll(List<TransactionModel> items) {
    return _box.write(_key, items.map((t) => t.toJson()).toList());
  }

  @override
  bool get hasSavedData => _box.hasData(_key);
}

class InMemoryTransactionRepository implements TransactionRepository {
  List<TransactionModel> _items;

  InMemoryTransactionRepository([List<TransactionModel>? initial])
      : _items = [...?initial];

  @override
  List<TransactionModel> loadAll() => [..._items];

  @override
  Future<void> saveAll(List<TransactionModel> items) async {
    _items = [...items];
  }

  @override
  bool get hasSavedData => _items.isNotEmpty;
}
