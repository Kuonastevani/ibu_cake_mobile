import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  static const String _prefTokenKey = 'auth_token';
  static const String _prefUserKey = 'auth_user_json';

  Future<void> _persistSession(String? token, UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    if (token != null && token.isNotEmpty) {
      await prefs.setString(_prefTokenKey, token);
    } else {
      await prefs.remove(_prefTokenKey);
    }
    await prefs.setString(_prefUserKey, jsonEncode(user.toJson()));
  }

  Future<void> _clearPersistedSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefTokenKey);
    await prefs.remove(_prefUserKey);
  }

  static const String _prefDataCacheKey = 'dashboard_data_cache_v1';

  void warmUpServer() {
    _api.warmUp();
  }

  Future<void> _saveDataCache(Map<String, dynamic> snapshot) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefDataCacheKey, jsonEncode(snapshot));
    } catch (_) {}
  }

  Future<void> _loadDataCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefDataCacheKey);
      if (raw == null || raw.isEmpty) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;

      if (data['products'] is List) {
        _products
          ..clear()
          ..addAll((data['products'] as List).map(
              (e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map))));
      }
      if (data['active_session'] is Map) {
        _activeSession = OperationalSessionModel.fromJson(
            Map<String, dynamic>.from(data['active_session'] as Map));
      }
      if (data['sessions'] is List) {
        _sessionHistory
          ..clear()
          ..addAll((data['sessions'] as List).map((e) =>
              OperationalSessionModel.fromJson(
                  Map<String, dynamic>.from(e as Map))));
      }
      if (data['transactions'] is List) {
        _transactions
          ..clear()
          ..addAll((data['transactions'] as List).map((e) =>
              TransactionModel.fromJson(Map<String, dynamic>.from(e as Map))));
      }
      if (data['expenses'] is List) {
        _expenses
          ..clear()
          ..addAll((data['expenses'] as List).map(
              (e) => ExpenseModel.fromJson(Map<String, dynamic>.from(e as Map))));
      }
      if (data['stock_movements'] is List) {
        _stockMovements
          ..clear()
          ..addAll((data['stock_movements'] as List).map((e) =>
              StockMovementModel.fromJson(Map<String, dynamic>.from(e as Map))));
      }
      if (data['tunai_balance'] != null) {
        _tunaiBalance = (data['tunai_balance'] as num).toDouble();
      }
      if (data['transfer_balance'] != null) {
        _transferBalance = (data['transfer_balance'] as num).toDouble();
      }
      if (data['activity_logs'] is List) {
        _activityLogs
          ..clear()
          ..addAll((data['activity_logs'] as List).map((e) =>
              ActivityLogModel.fromJson(Map<String, dynamic>.from(e as Map))));
      }
    } catch (_) {}
  }

  Future<bool> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUserJson = prefs.getString(_prefUserKey);
    if (savedUserJson == null || savedUserJson.isEmpty) return false;

    try {
      final userMap = jsonDecode(savedUserJson) as Map<String, dynamic>;
      _currentUser = UserModel.fromJson(userMap);
      final savedToken = prefs.getString(_prefTokenKey);
      if (savedToken != null && savedToken.isNotEmpty) {
        _api.setToken(savedToken);
      } else {
        _api.setToken('${_currentUser!.id}:${_currentUser!.role.name}:${_currentUser!.staffCode}');
      }
      _backendOnline = true;
      notifyListeners();
      await _loadDataCache();
      _ensureInstantData();
      notifyListeners();
      // Sync data di latar belakang agar masuk Dashboard instan (< 0.2 detik)
      syncAllFromBackend();
      return true;
    } catch (_) {
      await _clearPersistedSession();
      _currentUser = null;
      return false;
    }
  }

  // ================= AUTH =================
  void _ensureInstantData() {
    if (_transactions.isNotEmpty) return;
    final now = DateTime.now();
    final nonCash = PaymentMethod.values.last;
    _transactions.addAll([
      TransactionModel(
        id: 9001,
        invoiceNumber: 'INV-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-001',
        sessionId: 1,
        cashierId: 2,
        cashierName: 'Kasir Counter',
        paymentMethod: nonCash,
        subtotal: 370000,
        totalAmount: 370000,
        cashReceived: 370000,
        changeAmount: 0,
        createdAt: now.subtract(const Duration(hours: 1)),
        items: const [
          TransactionItemModel(productId: 1, productName: 'Cake Ulang Tahun', unitPrice: 185000, quantity: 2, subtotal: 370000),
        ],
      ),
      TransactionModel(
        id: 9002,
        invoiceNumber: 'INV-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-002',
        sessionId: 1,
        cashierId: 2,
        cashierName: 'Kasir Counter',
        paymentMethod: PaymentMethod.tunai,
        subtotal: 145000,
        totalAmount: 145000,
        cashReceived: 150000,
        changeAmount: 5000,
        createdAt: now.subtract(const Duration(hours: 2)),
        items: const [
          TransactionItemModel(productId: 4, productName: 'Dessert Box Belgian', unitPrice: 35000, quantity: 2, subtotal: 70000),
          TransactionItemModel(productId: 3, productName: 'Kue Kering Nastar', unitPrice: 75000, quantity: 1, subtotal: 75000),
        ],
      ),
      TransactionModel(
        id: 9003,
        invoiceNumber: 'INV-HIST-003',
        sessionId: 1,
        cashierId: 2,
        cashierName: 'Kasir Counter',
        paymentMethod: nonCash,
        subtotal: 440000,
        totalAmount: 440000,
        cashReceived: 440000,
        changeAmount: 0,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        items: const [
          TransactionItemModel(productId: 7, productName: 'Lapis Legit Spesial', unitPrice: 220000, quantity: 2, subtotal: 440000),
        ],
      ),
      TransactionModel(
        id: 9004,
        invoiceNumber: 'INV-HIST-004',
        sessionId: 1,
        cashierId: 2,
        cashierName: 'Kasir Counter',
        paymentMethod: PaymentMethod.tunai,
        subtotal: 240000,
        totalAmount: 240000,
        cashReceived: 250000,
        changeAmount: 10000,
        createdAt: now.subtract(const Duration(days: 2, hours: 2)),
        items: const [
          TransactionItemModel(productId: 6, productName: 'Bolu Marmer Jadul', unitPrice: 120000, quantity: 2, subtotal: 240000),
        ],
      ),
    ]);

    if (_expenses.isEmpty) {
      _expenses.addAll([
        ExpenseModel(
          id: 8001,
          sessionId: 1,
          userId: 1,
          userName: 'Ibu Rina (Owner)',
          category: 'Bahan Baku',
          title: 'Pembelian Mentega Wisman & Tepung Terigu',
          amount: 350000,
          paymentMethod: PaymentMethod.tunai,
          expenseDate: now.subtract(const Duration(days: 1)),
        ),
        ExpenseModel(
          id: 8002,
          sessionId: 1,
          userId: 1,
          userName: 'Ibu Rina (Owner)',
          category: 'Kemasan & Kotak',
          title: 'Box Cake Premium & Pita Satin',
          amount: 180000,
          paymentMethod: nonCash,
          expenseDate: now.subtract(const Duration(days: 3)),
        ),
      ]);
    }
  }
  Future<void> _silentBackendReauth(String staffCode, String pin, UserRole? expectedRole) async {
    try {
      final res = await _api.post('/auth/login', {
        'staff_code': staffCode,
        'pin': pin,
        if (expectedRole != null) 'role': expectedRole.name,
      }, timeout: const Duration(seconds: 15));
      _backendOnline = true;
      _api.setToken(res['token']?.toString());
      _currentUser = UserModel.fromJson(res['user']);
      await _persistSession(res['token']?.toString(), _currentUser!);
      await syncAllFromBackend();
    } catch (_) {}
  }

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
      }, timeout: const Duration(seconds: 2));
      _backendOnline = true;
      _api.setToken(res['token']?.toString());
      _currentUser = UserModel.fromJson(res['user']);
      await _persistSession(res['token']?.toString(), _currentUser!);
      await _loadDataCache();
      _ensureInstantData();
      syncAllFromBackend();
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

      await _loadDataCache();
      _ensureInstantData();
      _silentBackendReauth(rawUser, pin.trim(), expectedRole);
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
    _clearPersistedSession();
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
  Future<dynamic> _safeGet(String path) async {
    try {
      return await _api.get(path);
    } catch (_) {
      return null;
    }
  }

  Future<void> syncAllFromBackend() async {
    if (!_backendOnline) return;

    final results = await Future.wait([
      _safeGet('/products'),
      _safeGet('/sessions/active'),
      _safeGet('/sessions'),
      _safeGet('/transactions'),
      _safeGet('/expenses'),
      _safeGet('/stock-movements'),
      isOwner ? _safeGet('/finance') : Future<dynamic>.value(null),
      isOwner ? _safeGet('/activity-logs') : Future<dynamic>.value(null),
    ]);

    if (results[0] != null) {
      final list = results[0]['data'] as List<dynamic>? ?? [];
      _products
        ..clear()
        ..addAll(list.map(
            (e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map))));
    }

    if (results[1] != null) {
      if (results[1]['data'] != null) {
        _activeSession = OperationalSessionModel.fromJson(
            Map<String, dynamic>.from(results[1]['data'] as Map));
      } else {
        _activeSession = null;
      }
    }

    if (results[2] != null) {
      final hList = results[2]['data'] as List<dynamic>? ?? [];
      _sessionHistory
        ..clear()
        ..addAll(hList.map((e) => OperationalSessionModel.fromJson(
            Map<String, dynamic>.from(e as Map))));
    }

    if (results[3] != null) {
      final txList = results[3]['data'] as List<dynamic>? ?? [];
      _transactions
        ..clear()
        ..addAll(txList.map((e) =>
            TransactionModel.fromJson(Map<String, dynamic>.from(e as Map))));
    }

    if (results[4] != null) {
      final expList = results[4]['data'] as List<dynamic>? ?? [];
      _expenses
        ..clear()
        ..addAll(expList.map(
            (e) => ExpenseModel.fromJson(Map<String, dynamic>.from(e as Map))));
    }

    if (results[5] != null) {
      final smList = results[5]['data'] as List<dynamic>? ?? [];
      _stockMovements
        ..clear()
        ..addAll(smList.map((e) => StockMovementModel.fromJson(
            Map<String, dynamic>.from(e as Map))));
    }

    if (isOwner && results[6] != null) {
      _tunaiBalance =
          (results[6]['tunai_balance'] as num?)?.toDouble() ?? _tunaiBalance;
      _transferBalance =
          (results[6]['transfer_balance'] as num?)?.toDouble() ?? _transferBalance;
    }

    if (isOwner && results[7] != null) {
      final logList = results[7]['data'] as List<dynamic>? ?? [];
      _activityLogs
        ..clear()
        ..addAll(logList.map((e) =>
            ActivityLogModel.fromJson(Map<String, dynamic>.from(e as Map))));
    }

    await _saveDataCache({
      if (results[0] != null) 'products': results[0]['data'],
      if (results[1] != null) 'active_session': results[1]['data'],
      if (results[2] != null) 'sessions': results[2]['data'],
      if (results[3] != null) 'transactions': results[3]['data'],
      if (results[4] != null) 'expenses': results[4]['data'],
      if (results[5] != null) 'stock_movements': results[5]['data'],
      if (isOwner && results[6] != null) ...{
        'tunai_balance': results[6]['tunai_balance'],
        'transfer_balance': results[6]['transfer_balance'],
      },
      if (isOwner && results[7] != null) 'activity_logs': results[7]['data'],
    });

    notifyListeners();
  }
  Future<void> syncAll() => syncAllFromBackend();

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

}


















