import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';
import '../models/session_model.dart';
import '../models/transaction_model.dart';
import '../models/finance_and_log_model.dart';
import '../services/api_service.dart';

class AppProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _backendOnline = false;
  String? _errorMessage;

  // Operational Session (1 session per day)
  OperationalSessionModel? _activeSession;
  final List<OperationalSessionModel> _sessionHistory = [];

  // Products & Stock Movements
  final List<ProductModel> _products = [
    const ProductModel(
        id: 1, name: 'Cake Ulang Tahun', price: 185000, stock: 12),
    const ProductModel(id: 2, name: 'Donat Kampung', price: 8000, stock: 45),
    const ProductModel(
        id: 3, name: 'Kue Kering Nastar', price: 75000, stock: 20),
    const ProductModel(
        id: 4, name: 'Dessert Box Belgian', price: 35000, stock: 18),
    const ProductModel(
        id: 5, name: 'Roti Sobek Keju', price: 22000, stock: 25),
    const ProductModel(
        id: 6, name: 'Bolu Marmer Jadul', price: 120000, stock: 15),
    const ProductModel(
        id: 7, name: 'Lapis Legit Spesial', price: 220000, stock: 10),
    const ProductModel(
        id: 8, name: 'Sus Vla Vanilla', price: 24000, stock: 30),
  ];
  final List<StockMovementModel> _stockMovements = [];

  // Active POS Cart
  final List<CartItem> _cart = [];

  // Transactions & Expenses
  final List<TransactionModel> _transactions = [];
  final List<ExpenseModel> _expenses = [];

  // Financial Accounts (Separated Tunai & Transfer/Bank)
  double _tunaiBalance = 1500000;
  double _transferBalance = 4250000;
  final List<FinancialMovementModel> _financialMovements = [];

  // Audit Activity Logs
  final List<ActivityLogModel> _activityLogs = [];

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isOwner => _currentUser?.role == UserRole.owner;
  bool get isKasir => _currentUser?.role == UserRole.kasir;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  bool get backendOnline => _backendOnline;
  String? get errorMessage => _errorMessage;

  OperationalSessionModel? get activeSession => _activeSession;
  bool get hasOpenSession => _activeSession?.isOpen ?? false;
  List<OperationalSessionModel> get sessionHistory =>
      List.unmodifiable(_sessionHistory);

  List<ProductModel> get products =>
      _products.where((p) => p.isActive).toList();
  List<StockMovementModel> get stockMovements =>
      List.unmodifiable(_stockMovements);

  List<CartItem> get cart => List.unmodifiable(_cart);
  int get cartTotalItems =>
      _cart.fold(0, (sum, item) => sum + item.quantity);
  double get cartSubtotal =>
      _cart.fold(0.0, (sum, item) => sum + item.subtotal);

  List<TransactionModel> get allTransactions =>
      List.unmodifiable(_transactions);

  List<TransactionModel> get visibleTransactions {
    if (isOwner) return allTransactions;
    return _transactions
        .where((t) => t.cashierId == _currentUser?.id)
        .toList();
  }

  List<TransactionModel> get todayTransactions {
    final now = DateTime.now();
    return visibleTransactions
        .where((t) =>
            t.createdAt.year == now.year &&
            t.createdAt.month == now.month &&
            t.createdAt.day == now.day)
        .toList();
  }

  List<ExpenseModel> get allExpenses => List.unmodifiable(_expenses);

  List<ExpenseModel> get visibleExpenses {
    if (isOwner) return allExpenses;
    return _expenses.where((e) => e.userId == _currentUser?.id).toList();
  }

  List<ExpenseModel> get todayExpenses {
    final now = DateTime.now();
    return visibleExpenses
        .where((e) =>
            e.expenseDate.year == now.year &&
            e.expenseDate.month == now.month &&
            e.expenseDate.day == now.day)
        .toList();
  }

  double get tunaiBalance => _tunaiBalance;
  double get transferBalance => _transferBalance;
  List<FinancialMovementModel> get financialMovements =>
      List.unmodifiable(_financialMovements);
  List<ActivityLogModel> get activityLogs => List.unmodifiable(_activityLogs);

  // ================= AUTH =================
  Future<bool> login({
    UserRole? expectedRole,
    required String staffCode,
    required String pin,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final rawUser = staffCode.trim();
    final code = rawUser.toUpperCase();
    if (rawUser.isEmpty || pin.trim().length < 4) {
      _isLoading = false;
      _errorMessage = 'Masukkan Username / ID Staff dan Password minimal 4 karakter.';
      notifyListeners();
      return false;
    }

    try {
      final res = await _api.post('/auth/login', {
        'staff_code': rawUser,
        'pin': pin.trim(),
        if (expectedRole != null) 'role': expectedRole.name,
      });
      _backendOnline = true;
      _api.setToken(res['token']?.toString());
      _currentUser = UserModel.fromJson(res['user']);
      await syncAllFromBackend();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      final errStr = e.toString();
      if (errStr.contains('401') ||
          errStr.contains('403') ||
          errStr.contains('salah') ||
          errStr.contains('ditemukan')) {
        _backendOnline = true;
        _isLoading = false;
        _errorMessage = errStr.replaceFirst('Exception: ', '');
        notifyListeners();
        return false;
      }
      _backendOnline = false;
      if ((code == 'KASIR-01' || rawUser.toLowerCase() == 'kasir') &&
          pin.trim() == '123456') {
        _currentUser = const UserModel(
          id: 2,
          staffCode: 'KASIR-01',
          name: 'Kasir Counter',
          role: UserRole.kasir,
        );
      } else if ((code == 'OWNER-01' || rawUser.toLowerCase() == 'owner') &&
          pin.trim() == '123456') {
        _currentUser = const UserModel(
          id: 1,
          staffCode: 'OWNER-01',
          name: 'Ibu Rina (Owner)',
          role: UserRole.owner,
        );
      } else {
        _isLoading = false;
        _errorMessage = 'Username atau password salah. Pastikan backend aktif.';
        notifyListeners();
        return false;
      }

      _logActivity(
        actionType: 'LOGIN',
        entityType: 'auth',
        description: '${_currentUser!.name} (${_currentUser!.staffCode}) masuk ke aplikasi.',
      );
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }

  void logout() {
    if (_currentUser != null) {
      _logActivity(
        actionType: 'LOGOUT',
        entityType: 'auth',
        description: '${_currentUser!.name} keluar dari aplikasi.',
      );
    }
    _currentUser = null;
    _cart.clear();
    _api.setToken(null);
    notifyListeners();
  }


  // ================= OPERATIONAL SESSION (1/DAY) =================
  double get currentSessionExpectedCash {
    if (_activeSession == null) return 0;
    final sid = _activeSession!.id;
    final cashIn = _transactions
        .where((t) =>
            t.sessionId == sid &&
            t.status == 'completed' &&
            t.paymentMethod == PaymentMethod.tunai)
        .fold(0.0, (s, t) => s + t.totalAmount);
    final cashOut = _expenses
        .where((e) =>
            e.sessionId == sid && e.paymentMethod == PaymentMethod.tunai)
        .fold(0.0, (s, e) => s + e.amount);
    return _activeSession!.openingCash + cashIn - cashOut;
  }

  Future<String?> openDailySession(double openingCash, {DateTime? sessionDate}) async {
    if (_currentUser == null) return 'Sesi login tidak valid.';
    if (hasOpenSession) return 'Sesi operasional hari ini sudah dibuka.';

    final now = DateTime.now();
    final alreadyToday = _sessionHistory.any((s) =>
        s.sessionDate.year == now.year &&
        s.sessionDate.month == now.month &&
        s.sessionDate.day == now.day &&
        s.status == SessionStatus.closed);
    if (alreadyToday) {
      return 'Sesi hari ini sudah ditutup. Hubungi Owner jika perlu membuka kembali sesi.';
    }

    if (_backendOnline) {
      try {
        final res = await _api.post('/sessions/open', {
          'opening_cash': openingCash, 'session_date': (sessionDate ?? DateTime.now()).toIso8601String(),
        });
        _activeSession = OperationalSessionModel.fromJson(res['data']);
            try {
      final histRes = await _api.get('/sessions');
      final hList = (histRes['data'] as List<dynamic>? ?? []);
      _sessionHistory
        ..clear()
        ..addAll(hList.map((e) => OperationalSessionModel.fromJson(e as Map<String, dynamic>)));
    } catch (_) {}

    notifyListeners();
        return null;
      } catch (e) {
        return e.toString();
      }
    }

    final session = OperationalSessionModel(
      id: DateTime.now().millisecondsSinceEpoch,
      sessionDate: now,
      openedByName: _currentUser!.name,
      openedAt: now,
      openingCash: openingCash,
      expectedCash: openingCash,
      status: SessionStatus.open,
    );
    _activeSession = session;
    _sessionHistory.insert(0, session);
    _logActivity(
      actionType: 'OPEN_SESSION',
      entityType: 'session',
      description:
          'Membuka sesi operasional harian dengan saldo awal Rp ${openingCash.toStringAsFixed(0)}',
    );
    notifyListeners();
    return null;
  }

  Future<String?> closeDailySession(double actualCash) async {
    if (_activeSession == null || !hasOpenSession) {
      return 'Tidak ada sesi operasional yang sedang aktif.';
    }
    final expected = currentSessionExpectedCash;
    final diff = actualCash - expected;

    if (_backendOnline) {
      try {
        final res = await _api.post('/sessions/${_activeSession!.id}/close', {
          'actual_cash': actualCash,
        });
        _activeSession = OperationalSessionModel.fromJson(res['data']);
        notifyListeners();
        return null;
      } catch (e) {
        return e.toString();
      }
    }

    final closed = OperationalSessionModel(
      id: _activeSession!.id,
      sessionDate: _activeSession!.sessionDate,
      openedByName: _activeSession!.openedByName,
      openedAt: _activeSession!.openedAt,
      openingCash: _activeSession!.openingCash,
      closedByName: _currentUser?.name ?? 'Kasir',
      closedAt: DateTime.now(),
      expectedCash: expected,
      actualCash: actualCash,
      cashDifference: diff,
      status: SessionStatus.closed,
    );
    _activeSession = closed;
    final idx = _sessionHistory.indexWhere((s) => s.id == closed.id);
    if (idx >= 0) _sessionHistory[idx] = closed;
    _cart.clear();

    _logActivity(
      actionType: 'CLOSE_SESSION',
      entityType: 'session',
      description:
          'Menutup sesi harian. Kas seharusnya: Rp ${expected.toStringAsFixed(0)}, Aktual: Rp ${actualCash.toStringAsFixed(0)}, Selisih: Rp ${diff.toStringAsFixed(0)}',
    );
    notifyListeners();
    return null;
  }

  Future<String?> reopenSessionByOwner(int sessionId, String reason) async {
    if (!isOwner) return 'Hanya Owner yang dapat membuka kembali sesi.';
    if (reason.trim().isEmpty) return 'Alasan pembukaan kembali wajib diisi.';

    if (_backendOnline) {
      try {
        final res = await _api.post('/sessions/$sessionId/reopen', {
          'reason': reason.trim(),
        });
        if (res['data'] != null) {
          _activeSession = OperationalSessionModel.fromJson(
              res['data'] as Map<String, dynamic>);
        }
        await syncAllFromBackend();
        notifyListeners();
        return null;
      } catch (e) {
        return e.toString();
      }
    }

    final idx = _sessionHistory.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return 'Data sesi tidak ditemukan.';
    final old = _sessionHistory[idx];
    final reopened = OperationalSessionModel(
      id: old.id,
      sessionDate: old.sessionDate,
      openedByName: old.openedByName,
      openedAt: old.openedAt,
      openingCash: old.openingCash,
      expectedCash: old.expectedCash,
      status: SessionStatus.reopened,
      reopenReason: reason.trim(),
    );
    _sessionHistory[idx] = reopened;
    _activeSession = reopened;

    _logActivity(
      actionType: 'REOPEN_SESSION',
      entityType: 'session',
      description:
          'Owner membuka kembali sesi #${old.id}. Alasan: ${reason.trim()}',
    );
    notifyListeners();
    return null;
  }

  // ================= POS CART & CHECKOUT =================
  int getProductCartQty(int productId) {
    final idx = _cart.indexWhere((c) => c.product.id == productId);
    return idx >= 0 ? _cart[idx].quantity : 0;
  }

  String? addToCart(ProductModel product) {
    if (!hasOpenSession) {
      return 'Buka sesi operasional terlebih dahulu sebelum mencatat penjualan.';
    }
    if (product.stock <= 0) {
      return 'Stok ${product.name} habis.';
    }
    final idx = _cart.indexWhere((c) => c.product.id == product.id);
    if (idx >= 0) {
      if (_cart[idx].quantity >= product.stock) {
        return 'Jumlah melebihi stok tersedia (${product.stock}).';
      }
      _cart[idx].quantity += 1;
    } else {
      _cart.add(CartItem(product: product, quantity: 1));
    }
    notifyListeners();
    return null;
  }

  void decrementCart(int productId) {
    final idx = _cart.indexWhere((c) => c.product.id == productId);
    if (idx < 0) return;
    if (_cart[idx].quantity > 1) {
      _cart[idx].quantity -= 1;
    } else {
      _cart.removeAt(idx);
    }
    notifyListeners();
  }

  void removeFromCart(int productId) {
    _cart.removeWhere((c) => c.product.id == productId);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  Future<TransactionModel?> checkout({
    required PaymentMethod paymentMethod,
    required double cashReceived,
  }) async {
    if (_isSubmitting) return null; // Anti-duplikasi transaksi
    if (!hasOpenSession || _activeSession == null || _currentUser == null) {
      _errorMessage = 'Sesi operasional belum dibuka.';
      notifyListeners();
      return null;
    }
    if (_cart.isEmpty) {
      _errorMessage = 'Keranjang belanja masih kosong.';
      notifyListeners();
      return null;
    }

    final total = cartSubtotal;
    final paid = paymentMethod == PaymentMethod.tunai ? cashReceived : total;
    if (paymentMethod == PaymentMethod.tunai && paid < total) {
      _errorMessage = 'Uang tunai yang diterima kurang dari total tagihan.';
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final now = DateTime.now();
      final invoice =
          'ORD-${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';

      final txItems = _cart
          .map((c) => TransactionItemModel(
                productId: c.product.id,
                productName: c.product.name,
                unitPrice: c.product.price,
                quantity: c.quantity,
                subtotal: c.subtotal,
              ))
          .toList();

      if (_backendOnline) {
        final res = await _api.post('/transactions', {
          'invoice_number': invoice,
          'session_id': _activeSession!.id,
          'payment_method': paymentMethod.apiValue,
          'cash_received': paid,
          'items': txItems.map((e) => e.toJson()).toList(),
        });
        final created = TransactionModel.fromJson(res['data']);
        _transactions.insert(0, created);
        await syncAllFromBackend();
        _cart.clear();
        _isSubmitting = false;
        notifyListeners();
        return created;
      }

      // Kurangi stok secara atomik
      for (final item in _cart) {
        final pIdx = _products.indexWhere((p) => p.id == item.product.id);
        if (pIdx >= 0) {
          final before = _products[pIdx].stock;
          final after = (before - item.quantity).clamp(0, 999999);
          _products[pIdx] = _products[pIdx].copyWith(stock: after);
          _stockMovements.insert(
            0,
            StockMovementModel(
              id: DateTime.now().microsecondsSinceEpoch,
              productId: item.product.id,
              productName: item.product.name,
              userName: _currentUser!.name,
              movementType: 'sale',
              quantityChange: -item.quantity,
              stockBefore: before,
              stockAfter: after,
              note: 'Penjualan $invoice',
              createdAt: now,
            ),
          );
        }
      }

      // Tambah saldo akun sesuai metode bayar
      if (paymentMethod == PaymentMethod.tunai) {
        _tunaiBalance += total;
      } else {
        _transferBalance += total;
      }

      _financialMovements.insert(
        0,
        FinancialMovementModel(
          id: DateTime.now().microsecondsSinceEpoch,
          accountType:
              paymentMethod == PaymentMethod.tunai ? 'tunai' : 'transfer',
          movementType: 'in',
          sourceType: 'sale',
          amount: total,
          description: 'Penjualan POS $invoice',
          createdByName: _currentUser!.name,
          createdAt: now,
        ),
      );

      final tx = TransactionModel(
        id: DateTime.now().millisecondsSinceEpoch,
        invoiceNumber: invoice,
        sessionId: _activeSession!.id,
        cashierId: _currentUser!.id,
        cashierName: _currentUser!.name,
        subtotal: total,
        totalAmount: total,
        paymentMethod: paymentMethod,
        cashReceived: paid,
        changeAmount: paid - total,
        createdAt: now,
        items: txItems,
      );

      _transactions.insert(0, tx);
      _cart.clear();
      _isSubmitting = false;
      notifyListeners();
      return tx;
    } catch (e) {
      _isSubmitting = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ================= PRODUCTS & STOCK =================




  // ================= EXPENSES =================
  Future<String?> addExpense({
    required String title,
    required String category,
    required double amount,
    required PaymentMethod paymentMethod,
    String? receiptImageUrl,
    DateTime? date,
  }) async {
    if (_isSubmitting) return null;
    if (_currentUser == null) return 'User belum login.';
    if (isKasir && !hasOpenSession) {
      return 'Buka sesi operasional harian terlebih dahulu sebelum mencatat pengeluaran.';
    }

    _isSubmitting = true;
    notifyListeners();

    final expDate = date ?? DateTime.now();
    final exp = ExpenseModel(
      id: DateTime.now().millisecondsSinceEpoch,
      sessionId: _activeSession?.id ?? 0,
      userId: _currentUser!.id,
      userName: _currentUser!.name,
      category: category,
      title: title.trim(),
      amount: amount,
      paymentMethod: paymentMethod,
      receiptImageUrl: receiptImageUrl,
      expenseDate: expDate,
    );
    _expenses.insert(0, exp);

    if (paymentMethod == PaymentMethod.tunai) {
      _tunaiBalance -= amount;
    } else {
      _transferBalance -= amount;
    }

    _financialMovements.insert(
      0,
      FinancialMovementModel(
        id: DateTime.now().microsecondsSinceEpoch,
        accountType:
            paymentMethod == PaymentMethod.tunai ? 'tunai' : 'transfer',
        movementType: 'out',
        sourceType: 'expense',
        amount: amount,
        description: 'Pengeluaran: ${title.trim()} ($category)',
        createdByName: _currentUser!.name,
        createdAt: expDate,
      ),
    );

    _logActivity(
      actionType: 'CREATE_EXPENSE',
      entityType: 'expense',
      description:
          'Mencatat pengeluaran "${title.trim()}" sebesar Rp ${amount.toStringAsFixed(0)} (${paymentMethod.label})',
    );

    _isSubmitting = false;
    notifyListeners();
    return null;
  }

  Future<void> updateExpense({
    required int id,
    required String title,
    required String category,
    required double amount,
    required PaymentMethod paymentMethod,
    String? receiptImageUrl,
  }) async {
    final idx = _expenses.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    final old = _expenses[idx];

    // Kembalikan saldo lama lalu potong saldo baru
    if (old.paymentMethod == PaymentMethod.tunai) {
      _tunaiBalance += old.amount;
    } else {
      _transferBalance += old.amount;
    }
    if (paymentMethod == PaymentMethod.tunai) {
      _tunaiBalance -= amount;
    } else {
      _transferBalance -= amount;
    }

    _expenses[idx] = ExpenseModel(
      id: old.id,
      sessionId: old.sessionId,
      userId: old.userId,
      userName: old.userName,
      category: category,
      title: title.trim(),
      amount: amount,
      paymentMethod: paymentMethod,
      receiptImageUrl: receiptImageUrl ?? old.receiptImageUrl,
      expenseDate: old.expenseDate,
    );
    _logActivity(
      actionType: 'UPDATE_EXPENSE',
      entityType: 'expense',
      description: 'Mengubah catatan pengeluaran "${title.trim()}"',
    );
    notifyListeners();
  }

  Future<void> deleteExpense(int id) async {
    final idx = _expenses.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    final old = _expenses[idx];
    if (old.paymentMethod == PaymentMethod.tunai) {
      _tunaiBalance += old.amount;
    } else {
      _transferBalance += old.amount;
    }
    _expenses.removeAt(idx);
    _logActivity(
      actionType: 'DELETE_EXPENSE',
      entityType: 'expense',
      description: 'Menghapus pengeluaran "${old.title}"',
    );
    notifyListeners();
  }

  // ================= OWNER FINANCE & TRANSFERS =================
  void recordManualFinance({
    required String accountType, // 'tunai' | 'transfer'
    required bool isIncome,
    required double amount,
    required String description,
    bool isInitialBalance = false,
  }) {
    if (!isOwner) return;
    if (accountType == 'tunai') {
      _tunaiBalance += isIncome ? amount : -amount;
    } else {
      _transferBalance += isIncome ? amount : -amount;
    }
    _financialMovements.insert(
      0,
      FinancialMovementModel(
        id: DateTime.now().microsecondsSinceEpoch,
        accountType: accountType,
        movementType: isIncome ? 'in' : 'out',
        sourceType: isInitialBalance ? 'opening_balance' : 'manual',
        amount: amount,
        description: description.trim(),
        createdByName: _currentUser?.name ?? 'Owner',
        createdAt: DateTime.now(),
      ),
    );
    _logActivity(
      actionType: 'FINANCE_MANUAL',
      entityType: 'finance',
      description:
          '${isIncome ? "Uang Masuk" : "Uang Keluar"} ($accountType): Rp ${amount.toStringAsFixed(0)} - ${description.trim()}',
    );
    notifyListeners();
  }

  String? transferBetweenAccounts({
    required bool tunaiToTransfer,
    required double amount,
    required String note,
  }) {
    if (!isOwner) return 'Hanya Owner yang dapat memindahkan dana.';
    if (amount <= 0) return 'Nominal perpindahan harus lebih dari 0.';
    if (tunaiToTransfer && _tunaiBalance < amount) {
      return 'Saldo Tunai tidak mencukupi.';
    }
    if (!tunaiToTransfer && _transferBalance < amount) {
      return 'Saldo Rekening/Transfer tidak mencukupi.';
    }

    final now = DateTime.now();
    if (tunaiToTransfer) {
      _tunaiBalance -= amount;
      _transferBalance += amount;
    } else {
      _transferBalance -= amount;
      _tunaiBalance += amount;
    }

    // Perpindahan dana bukan pemasukan atau pengeluaran (sourceType: internal_transfer)
    _financialMovements.insert(
      0,
      FinancialMovementModel(
        id: now.microsecondsSinceEpoch,
        accountType: tunaiToTransfer ? 'tunai -> transfer' : 'transfer -> tunai',
        movementType: 'transfer_out',
        sourceType: 'internal_transfer',
        amount: amount,
        description: note.trim().isEmpty
            ? (tunaiToTransfer
                ? 'Setor Tunai ke Rekening'
                : 'Tarik Tunai dari Rekening')
            : note.trim(),
        createdByName: _currentUser?.name ?? 'Owner',
        createdAt: now,
      ),
    );
    _logActivity(
      actionType: 'INTERNAL_TRANSFER',
      entityType: 'finance',
      description:
          'Perpindahan dana ${tunaiToTransfer ? "Tunai ke Rekening" : "Rekening ke Tunai"} sebesar Rp ${amount.toStringAsFixed(0)}',
    );
    notifyListeners();
    return null;
  }

  void _logActivity({
    required String actionType,
    required String entityType,
    required String description,
  }) {
    if (_currentUser == null) return;
    _activityLogs.insert(
      0,
      ActivityLogModel(
        id: DateTime.now().microsecondsSinceEpoch,
        userName: _currentUser!.name,
        role: _currentUser!.role.name,
        actionType: actionType,
        entityType: entityType,
        description: description,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> refreshProducts() async {
    try {
      final res = await _api.get('/products');
      final list = (res['data'] as List<dynamic>? ?? []);
      _products
        ..clear()
        ..addAll(
          list.map((e) =>
              ProductModel.fromJson(Map<String, dynamic>.from(e as Map))),
        );
      notifyListeners();
    } catch (_) {}
  }
  Future<void> addProduct({
    required String name,
    required double price,
    required int stock,
    String? imageUrl,
  }) async {
    await _api.post('/products', {
      'name': name.trim(),
      'price': price,
      'stock': stock,
      'image_url': imageUrl,
    });
    await refreshProducts();
  }

  Future<void> updateProduct({
    required int id,
    required String name,
    required double price,
    required int stock,
    String? imageUrl,
  }) async {
    await _api.put('/products/$id', {
      'name': name.trim(),
      'price': price,
      'stock': stock,
      'image_url': imageUrl,
    });
    await refreshProducts();
  }

  Future<void> deleteProduct(int id) async {
    await _api.delete('/products/$id');
    await refreshProducts();
  }

  Future<void> adjustStock({
    required int productId,
    required int delta,
    String note = '',
  }) async {
    await _api.post('/products/$productId/stock', {
      'delta': delta,
      'note': note.trim(),
    });
    await refreshProducts();
  }
  Future<void> syncAllFromBackend() async {
    if (!_backendOnline) return;

    try {
      final prodRes = await _api.get('/products');
      final list = prodRes['data'] as List<dynamic>? ?? [];
      _products
        ..clear()
        ..addAll(list.map(
            (e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map))));
    } catch (_) {}

    try {
      final sessRes = await _api.get('/sessions/active');
      if (sessRes['data'] != null) {
        _activeSession = OperationalSessionModel.fromJson(
            Map<String, dynamic>.from(sessRes['data'] as Map));
      } else {
        _activeSession = null;
      }
    } catch (_) {}

    try {
      final histRes = await _api.get('/sessions');
      final hList = histRes['data'] as List<dynamic>? ?? [];
      _sessionHistory
        ..clear()
        ..addAll(hList.map((e) => OperationalSessionModel.fromJson(
            Map<String, dynamic>.from(e as Map))));
    } catch (_) {}

    try {
      final txRes = await _api.get('/transactions');
      final txList = txRes['data'] as List<dynamic>? ?? [];
      _transactions
        ..clear()
        ..addAll(txList.map((e) =>
            TransactionModel.fromJson(Map<String, dynamic>.from(e as Map))));
    } catch (_) {}

    try {
      final expRes = await _api.get('/expenses');
      final expList = expRes['data'] as List<dynamic>? ?? [];
      _expenses
        ..clear()
        ..addAll(expList.map(
            (e) => ExpenseModel.fromJson(Map<String, dynamic>.from(e as Map))));
    } catch (_) {}

    try {
      final smRes = await _api.get('/stock-movements');
      final smList = smRes['data'] as List<dynamic>? ?? [];
      _stockMovements
        ..clear()
        ..addAll(smList.map((e) => StockMovementModel.fromJson(
            Map<String, dynamic>.from(e as Map))));
    } catch (_) {}

    if (isOwner) {
      try {
        final finRes = await _api.get('/finance');
        _tunaiBalance =
            (finRes['tunai_balance'] as num?)?.toDouble() ?? _tunaiBalance;
        _transferBalance = (finRes['transfer_balance'] as num?)?.toDouble() ??
            _transferBalance;
      } catch (_) {}
    }

    notifyListeners();
    try {
      final movRes = await _api.get('/stock-movements');
      final movList = movRes['data'] as List<dynamic>? ?? [];
      _stockMovements
        ..clear()
        ..addAll(movList.map((e) => StockMovementModel.fromJson(
            Map<String, dynamic>.from(e as Map))));
    } catch (_) {}

    if (isOwner) {
      try {
        final logRes = await _api.get('/activity-logs');
        final logList = logRes['data'] as List<dynamic>? ?? [];
        _activityLogs
          ..clear()
          ..addAll(logList.map((e) => ActivityLogModel.fromJson(
              Map<String, dynamic>.from(e as Map))));
      } catch (_) {}
    }

    notifyListeners();
  }

  Future<List<dynamic>> fetchManagedUsers() async {
    if (!isOwner || !_backendOnline) return [];
    final res = await _api.get('/users');
    final list = res['data'] as List<dynamic>? ?? [];
    return list;
  }

  Future<String?> updateAccountPassword({
    required int targetUserId,
    required String newPassword,
  }) async {
    if (!isOwner) return 'Hanya Owner yang dapat mengubah password.';
    if (newPassword.trim().length < 4) {
      return 'Password baru minimal 4 karakter.';
    }
    if (!_backendOnline) {
      return 'Server backend sedang offline. Hubungkan ke server untuk mengganti password.';
    }
    try {
      await _api.put('/users/$targetUserId/password', {
        'new_password': newPassword.trim(),
      });
      await syncAllFromBackend();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<String?> updateAccountProfile({
    required int targetUserId,
    required String newName,
    String oldPassword = '',
    String newPassword = '',
  }) async {
    if (!isOwner) return 'Hanya Owner yang dapat mengubah data akun.';
    if (newName.trim().isEmpty) return 'Nama akun tidak boleh kosong.';
    if (newPassword.trim().isNotEmpty) {
      if (oldPassword.trim().isEmpty) {
        return 'Masukkan password lama terlebih dahulu.';
      }
      if (newPassword.trim().length < 4) {
        return 'Password baru minimal 4 karakter.';
      }
      if (oldPassword.trim() == newPassword.trim()) {
        return 'Password baru harus berbeda dari password lama.';
      }
    }
    if (!_backendOnline) {
      return 'Server backend sedang offline.';
    }
    try {
      await _api.put('/users/$targetUserId', {
        'name': newName.trim(),
        'old_password': oldPassword.trim(),
        'new_password': newPassword.trim(),
      });
      if (_currentUser != null && _currentUser!.id == targetUserId) {
        _currentUser = UserModel(
          id: _currentUser!.id,
          staffCode: _currentUser!.staffCode,
          name: newName.trim(),
          role: _currentUser!.role,
          isActive: _currentUser!.isActive,
        );
      }
      await syncAllFromBackend();
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<String?> resetTestData(String ownerPassword) async {
    if (!isOwner) return 'Hanya Owner yang dapat melakukan reset data.';
    if (ownerPassword.trim().isEmpty) {
      return 'Masukkan password Owner terlebih dahulu.';
    }
    if (!_backendOnline) {
      return 'Server backend sedang offline.';
    }
    try {
      await _api.post('/admin/reset-test-data', {
        'owner_password': ownerPassword.trim(),
      });
      await syncAllFromBackend();
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<void> syncAll() => syncAllFromBackend();
}


















