import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:mysql_client/mysql_client.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_cors_headers/shelf_cors_headers.dart';
import 'package:shelf_router/shelf_router.dart';

typedef JsonMap = Map<String, dynamic>;

class _DbRow {
  final ResultSetRow _row;
  _DbRow(this._row);

  dynamic operator [](Object key) {
    if (key is int) return _row.typedColAt(key);
    if (key is String) return _row.typedColByName(key);
    return null;
  }
}

class Results extends IterableBase<_DbRow> {
  final List<_DbRow> _rows;
  final int? insertId;
  final int affectedRows;

  Results(IResultSet rs)
      : _rows = rs.rows.map((r) => _DbRow(r)).toList(),
        insertId = rs.lastInsertID.toInt(),
        affectedRows = rs.affectedRows.toInt();

  @override
  Iterator<_DbRow> get iterator => _rows.iterator;
}

class _DbWrapper {
  MySQLConnection? _conn;

  Future<MySQLConnection> _getConn() async {
    if (_conn != null && _conn!.connected) return _conn!;
    final dbHost = Platform.environment['DB_HOST'] ?? '127.0.0.1';
    final dbPort =
        int.tryParse(Platform.environment['DB_PORT'] ?? '3306') ?? 3306;
    final dbUser = Platform.environment['DB_USER'] ?? 'root';
    final dbPass = Platform.environment['DB_PASS'] ?? '';
    final dbName = Platform.environment['DB_NAME'] ?? 'rumah_ibu_cake';
    final useSSL = (Platform.environment['DB_SSL'] ??
            (dbHost != '127.0.0.1' && dbHost != 'localhost'
                ? 'true'
                : 'false')) ==
        'true';

    final conn = await MySQLConnection.createConnection(
      host: dbHost,
      port: dbPort,
      userName: dbUser,
      password: dbPass,
      databaseName: dbName,
      secure: useSSL,
    );
    await conn.connect();
    _conn = conn;
    return conn;
  }

  Future<IResultSet> _runSql(
      MySQLConnection conn, String sql, List<Object?>? values) async {
    if (values == null || values.isEmpty) {
      return await conn.execute(sql);
    }
    final stmt = await conn.prepare(sql);
    try {
      return await stmt.execute(values);
    } finally {
      await stmt.deallocate();
    }
  }

  Future<Results> query(String sql, [List<Object?>? values]) async {
    try {
      final conn = await _getConn();
      final rs = await _runSql(conn, sql, values);
      return Results(rs);
    } catch (e) {
      stdout.writeln('DB reconnect triggered: $e');
      try {
        await _conn?.close();
      } catch (_) {}
      _conn = null;
      final conn = await _getConn();
      final rs = await _runSql(conn, sql, values);
      return Results(rs);
    }
  }
}

final db = _DbWrapper();

const String _cloudinaryCloudName = 'eco4aq1z';
const String _cloudinaryApiKey = 'ISI_API_KEY_KAMU';
const String _cloudinaryApiSecret = 'ISI_API_SECRET_KAMU';

String _s(dynamic v) {
  if (v == null) return '';
  if (v is Uint8List) return utf8.decode(v, allowMalformed: true);
  return v.toString();
}

String _fmtLocalIso(DateTime d) {
  final l = d;
  final y = l.year.toString().padLeft(4, '0');
  final m = l.month.toString().padLeft(2, '0');
  final day = l.day.toString().padLeft(2, '0');
  final h = l.hour.toString().padLeft(2, '0');
  final min = l.minute.toString().padLeft(2, '0');
  final s = l.second.toString().padLeft(2, '0');
  return '$y-$m-${day}T$h:$min:$s';
}

String _dt(dynamic v) {
  if (v == null) return _fmtLocalIso(DateTime.now());
  if (v is DateTime) return _fmtLocalIso(v);
  final parsed = DateTime.tryParse(v.toString());
  return parsed != null ? _fmtLocalIso(parsed) : v.toString();
}

String _dateOnly(dynamic v) {
  final now = DateTime.now();
  final fallback =
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  if (v == null) return fallback;
  if (v is DateTime) {
    final d = v;
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
  final raw = v.toString().trim();
  if (raw.length >= 10 && RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(raw)) {
    return raw.substring(0, 10);
  }
  final parsed = DateTime.tryParse(raw);
  if (parsed != null) {
    final d = parsed;
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
  return fallback;
}

int _i(dynamic v) =>
    v == null ? 0 : (v is int ? v : int.tryParse(v.toString()) ?? 0);
double _d(dynamic v) => v == null
    ? 0.0
    : (v is num ? v.toDouble() : double.tryParse(v.toString()) ?? 0.0);

Response _json(JsonMap data, {int status = 200}) => Response(
      status,
      body: jsonEncode(data),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
    );

String _sha256(String raw) => sha256.convert(utf8.encode(raw)).toString();

String? _extractCloudinaryPublicId(String? url) {
  if (url == null ||
      !url.contains('res.cloudinary.com') ||
      !url.contains('/upload/')) {
    return null;
  }
  final afterUpload = url.split('/upload/').last;
  final withoutVersion = afterUpload.replaceFirst(RegExp(r'^v\d+/'), '');
  final dotIdx = withoutVersion.lastIndexOf('.');
  return dotIdx > 0 ? withoutVersion.substring(0, dotIdx) : withoutVersion;
}

Future<void> _deleteCloudinaryAsset(String? url) async {
  if (_cloudinaryApiKey.startsWith('ISI_') ||
      _cloudinaryApiSecret.startsWith('ISI_')) {
    return;
  }
  final publicId = _extractCloudinaryPublicId(url);
  if (publicId == null || publicId.isEmpty) return;

  try {
    final timestamp =
        (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
    final toSign =
        'public_id=$publicId&timestamp=$timestamp$_cloudinaryApiSecret';
    final signature = sha1.convert(utf8.encode(toSign)).toString();

    final client = HttpClient();
    final req = await client.postUrl(
      Uri.parse(
          'https://api.cloudinary.com/v1_1/$_cloudinaryCloudName/image/destroy'),
    );
    req.headers.contentType =
        ContentType.parse('application/x-www-form-urlencoded');
    req.write(
      'public_id=${Uri.encodeQueryComponent(publicId)}'
      '&api_key=${Uri.encodeQueryComponent(_cloudinaryApiKey)}'
      '&timestamp=$timestamp'
      '&signature=$signature',
    );
    final res = await req.close();
    await res.drain<void>();
    client.close();
  } catch (e) {
    stdout.writeln('Info hapus aset Cloudinary: $e');
  }
}

Future<String?> _persistImage(
    String? rawUrl, String folder, String prefix, String host) async {
  final val = rawUrl?.trim() ?? '';
  if (val.isEmpty || val.startsWith('blob:')) return null;
  if (!val.startsWith('data:image')) return val;

  final commaIdx = val.indexOf(',');
  if (commaIdx <= 0) return null;

  final header = val.substring(0, commaIdx).toLowerCase();
  final ext = header.contains('png')
      ? 'png'
      : (header.contains('webp') ? 'webp' : 'jpg');
  final bytes = base64Decode(val.substring(commaIdx + 1));

  final dir = Directory('uploads/$folder');
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  final fileName = '${prefix}_${DateTime.now().millisecondsSinceEpoch}.$ext';
  await File('${dir.path}/$fileName').writeAsBytes(bytes);
  return 'http://$host/uploads/$folder/$fileName';
}

Future<JsonMap?> _authUser(Request req) async {
  final auth = req.headers['authorization'] ?? '';
  if (!auth.startsWith('Bearer ')) return null;
  final token = auth.substring(7).trim();
  final parts = token.split(':');
  if (parts.length < 3) return null;
  final uid = int.tryParse(parts[0]) ?? 0;
  if (uid <= 0) return null;
  final rows = await db.query(
      'SELECT id, staff_code, name, role, is_active FROM users WHERE id = ? AND is_active = 1 LIMIT 1',
      [uid]);
  if (rows.isEmpty) return null;
  final r = rows.first;
  return {
    'id': _i(r['id']),
    'staff_code': _s(r['staff_code']),
    'name': _s(r['name']),
    'role': _s(r['role']),
  };
}

Future<void> _writeLog(int userId, String role, String action, String entity,
    int? entityId, String desc) async {
  await db.query(
    'INSERT INTO activity_logs (user_id, role, action_type, entity_type, entity_id, description, created_at) VALUES (?, ?, ?, ?, ?, ?, NOW())',
    [userId, role, action, entity, entityId, desc],
  );
}

Future<void> _dropSessionDateUniqueIndex() async {
  try {
    final idxRows = await db.query(
      "SHOW INDEX FROM operational_sessions WHERE Column_name = 'session_date' AND Non_unique = 0",
    );
    for (final r in idxRows) {
      final idxName = _s(r['Key_name']);
      if (idxName.isNotEmpty && idxName != 'PRIMARY') {
        await db.query('ALTER TABLE operational_sessions DROP INDEX `$idxName`');
      }
    }
  } catch (_) {}
}

Future<void> main() async {
  await db.query('SELECT 1');

  await _dropSessionDateUniqueIndex();

  // Koreksi tanggal transaksi & sesi 5 Des 2026 vs 6 Des 2026
  try {
    await db.query('''
      UPDATE operational_sessions
      SET session_date = '2026-12-05'
      WHERE id IN (1, 6, 7, 8) AND DATE(session_date) != '2026-12-05'
    ''');
    // Migrasi tanggal lama dinonaktifkan agar tanggal historis tetap terjaga
  } catch (_) {}



  // Pastikan kolom image_url ada langsung di tabel products & perbaiki product_images
  try {
    await db.query('ALTER TABLE products ADD COLUMN image_url TEXT NULL');
  } catch (_) {}
  try {
    await db.query("DELETE FROM product_images WHERE image_url LIKE 'blob:%'");
    await db.query(
        "UPDATE products SET image_url = NULL WHERE image_url LIKE 'blob:%'");
    await db.query(
        'ALTER TABLE product_images MODIFY COLUMN id INT NOT NULL AUTO_INCREMENT');
    await db.query('ALTER TABLE product_images MODIFY COLUMN image_url TEXT');
    await db.query('ALTER TABLE expenses MODIFY COLUMN receipt_image_url TEXT');

    final piIdx = await db.query(
      "SHOW INDEX FROM product_images WHERE Column_name = 'is_primary' AND Non_unique = 0",
    );
    for (final r in piIdx) {
      final kName = _s(r['Key_name']);
      if (kName.isNotEmpty && kName != 'PRIMARY') {
        await db.query('ALTER TABLE product_images DROP INDEX `$kName`');
      }
    }

    // Salin gambar lama dari product_images ke kolom products.image_url jika masih kosong
    await db.query('''
      UPDATE products p
      SET p.image_url = (
        SELECT pi.image_url FROM product_images pi
        WHERE pi.product_id = p.id
        ORDER BY pi.id DESC LIMIT 1
      )
      WHERE (p.image_url IS NULL OR p.image_url = '')
    ''');
  } catch (_) {}

  final router = Router();

  router.get('/api/health',
      (Request req) => _json({'status': 'ok', 'service': 'Rumah Ibu Cake API'}));

  // ================= STATIC UPLOADS =================
  router.get('/uploads/<folder>/<file>',
      (Request req, String folder, String file) async {
    final safeFolder = folder.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    final safeFile = file.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '');
    final f = File('uploads/$safeFolder/$safeFile');
    if (!await f.exists()) {
      return Response.notFound('File tidak ditemukan');
    }
    final lower = safeFile.toLowerCase();
    final contentType = lower.endsWith('.png')
        ? 'image/png'
        : lower.endsWith('.webp')
            ? 'image/webp'
            : 'image/jpeg';
    return Response.ok(
      await f.readAsBytes(),
      headers: {
        'Content-Type': contentType,
        'Cache-Control': 'no-cache',
      },
    );
  });

  // ================= AUTH =================
  router.post('/api/auth/login', (Request req) async {
    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final staffCode = _s(body['staff_code']).trim().toUpperCase();
    final pin = _s(body['pin']).trim();
    final expectedRole = _s(body['role']).trim();

    final rawInput = _s(body['staff_code']).trim();
    final normalizedCode = staffCode == 'KASIR'
        ? 'KASIR-01'
        : (staffCode == 'OWNER' ? 'OWNER-01' : staffCode);
    final rows = await db.query(
      'SELECT id, staff_code, name, pin_hash, role, is_active FROM users WHERE (UPPER(staff_code) = ? OR LOWER(name) = LOWER(?)) AND is_active = 1 LIMIT 1',
      [normalizedCode, rawInput],
    );
    if (rows.isEmpty) {
      return _json({'message': 'ID Staff tidak ditemukan.'}, status: 401);
    }
    final user = rows.first;
    final storedHash = _s(user['pin_hash']);
    final validPin = storedHash == _sha256(pin) || storedHash == pin;
    if (!validPin) {
      return _json({'message': 'PIN keamanan salah.'}, status: 401);
    }
    final role = _s(user['role']);
    if (expectedRole.isNotEmpty && role != expectedRole) {
      return _json({'message': 'Akun ini tidak memiliki akses peran $expectedRole.'},
          status: 403);
    }

    final uid = _i(user['id']);
    await _writeLog(
        uid, role, 'LOGIN', 'auth', uid, '${_s(user['name'])} masuk ke sistem.');
    return _json({
      'token': '$uid:$role:$staffCode',
      'user': {
        'id': uid,
        'staff_code': staffCode,
        'name': _s(user['name']),
        'role': role,
        'is_active': true,
      }
    });
  });

  router.get('/api/users', (Request req) async {
    final user = await _authUser(req);
    if (user == null || user['role'] != 'owner') {
      return _json({'message': 'Hanya Owner yang dapat mengelola akun.'},
          status: 403);
    }
    final rows = await db.query(
      'SELECT id, staff_code, name, role, is_active FROM users WHERE is_active = 1 ORDER BY id ASC',
    );
    return _json({
      'data': rows
          .map((r) => {
                'id': _i(r['id']),
                'staff_code': _s(r['staff_code']),
                'name': _s(r['name']),
                'role': _s(r['role']),
                'is_active': _i(r['is_active']) == 1,
              })
          .toList()
    });
  });

  router.put('/api/users/<id>/password', (Request req, String id) async {
    final user = await _authUser(req);
    if (user == null || user['role'] != 'owner') {
      return _json(
          {'message': 'Hanya Owner yang diizinkan mengubah password.'},
          status: 403);
    }

    final targetId = int.tryParse(id) ?? 0;
    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final newPassword = _s(body['new_password']).trim();

    if (newPassword.length < 4) {
      return _json({'message': 'Password baru minimal 4 karakter.'},
          status: 400);
    }

    final rows = await db.query(
      'SELECT id, staff_code, name, role FROM users WHERE id = ? AND is_active = 1 LIMIT 1',
      [targetId],
    );
    if (rows.isEmpty) {
      return _json({'message': 'Akun pengguna tidak ditemukan.'}, status: 404);
    }

    final target = rows.first;
    final hashed = _sha256(newPassword);
    await db.query(
      'UPDATE users SET pin_hash = ? WHERE id = ?',
      [hashed, targetId],
    );

    final targetName = _s(target['name']);
    final targetCode = _s(target['staff_code']);
    await _writeLog(
      user['id'],
      user['role'],
      'UPDATE_PASSWORD',
      'user',
      targetId,
      'Owner mengubah password akun $targetName ($targetCode).',
    );

    return _json({'message': 'Password untuk $targetName berhasil diperbarui.'});
  });

  router.put('/api/users/<id>', (Request req, String id) async {
    final user = await _authUser(req);
    if (user == null || user['role'] != 'owner') {
      return _json(
          {'message': 'Hanya Owner yang dapat mengubah data akun.'},
          status: 403);
    }

    final targetId = int.tryParse(id) ?? 0;
    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final newName = _s(body['name']).trim();
    final oldPassword = _s(body['old_password']).trim();
    final newPassword = _s(body['new_password']).trim();

    if (newName.isEmpty) {
      return _json({'message': 'Nama pengguna tidak boleh kosong.'},
          status: 400);
    }

    final rows = await db.query(
      'SELECT id, staff_code, name, role, pin_hash FROM users WHERE id = ? AND is_active = 1 LIMIT 1',
      [targetId],
    );
    if (rows.isEmpty) {
      return _json({'message': 'Akun pengguna tidak ditemukan.'}, status: 404);
    }

    final target = rows.first;
    final targetCode = _s(target['staff_code']);
    final storedHash = _s(target['pin_hash']);

    if (newPassword.isNotEmpty) {
      if (oldPassword.isEmpty) {
        return _json({'message': 'Masukkan password lama terlebih dahulu.'},
            status: 400);
      }
      final isOldValid =
          storedHash == _sha256(oldPassword) || storedHash == oldPassword;
      if (!isOldValid) {
        return _json({'message': 'Password lama tidak sesuai.'}, status: 401);
      }
      if (newPassword.length < 4) {
        return _json({'message': 'Password baru minimal 4 karakter.'},
            status: 400);
      }
      if (oldPassword == newPassword) {
        return _json(
            {'message': 'Password baru tidak boleh sama dengan password lama.'},
            status: 400);
      }

      await db.query(
        'UPDATE users SET name = ?, pin_hash = ? WHERE id = ?',
        [newName, _sha256(newPassword), targetId],
      );
    } else {
      await db.query(
        'UPDATE users SET name = ? WHERE id = ?',
        [newName, targetId],
      );
    }

    final passNote =
        newPassword.isNotEmpty ? ' beserta password barunya' : '';
    await _writeLog(
      user['id'],
      user['role'],
      'UPDATE_USER',
      'user',
      targetId,
      'Owner memperbarui profil akun $targetCode menjadi "$newName"$passNote.',
    );

    return _json({
      'message': 'Data akun $newName berhasil diperbarui.',
      'user': {
        'id': targetId,
        'staff_code': targetCode,
        'name': newName,
        'role': _s(target['role']),
      }
    });
  });

  router.post('/api/admin/reset-test-data', (Request req) async {
    final user = await _authUser(req);
    if (user == null || user['role'] != 'owner') {
      return _json(
          {'message': 'Akses ditolak. Hanya Owner yang diizinkan.'},
          status: 403);
    }

    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final ownerPassword = _s(body['owner_password']).trim();
    if (ownerPassword.isEmpty) {
      return _json({'message': 'Masukkan password Owner untuk konfirmasi.'},
          status: 400);
    }

    final ownerRows = await db.query(
      'SELECT id, name, pin_hash FROM users WHERE id = ? AND role = ? LIMIT 1',
      [user['id'], 'owner'],
    );
    if (ownerRows.isEmpty) {
      return _json({'message': 'Akun Owner tidak valid.'}, status: 403);
    }

    final storedHash = _s(ownerRows.first['pin_hash']);
    final valid =
        storedHash == _sha256(ownerPassword) || storedHash == ownerPassword;
    if (!valid) {
      return _json({'message': 'Password Owner salah. Reset dibatalkan.'},
          status: 401);
    }

    await db.query('SET FOREIGN_KEY_CHECKS = 0');
    await db.query('TRUNCATE TABLE transaction_details');
    await db.query('TRUNCATE TABLE transactions');
    await db.query('TRUNCATE TABLE expenses');
    await db.query('TRUNCATE TABLE financial_movements');
    await db.query('TRUNCATE TABLE stock_movements');
    await db.query('TRUNCATE TABLE operational_sessions');
    await db.query('TRUNCATE TABLE activity_logs');
    await db.query('UPDATE financial_accounts SET current_balance = 0');
    await db.query('SET FOREIGN_KEY_CHECKS = 1');

    await _writeLog(
      user['id'],
      user['role'],
      'RESET_TEST_DATA',
      'system',
      0,
      'Owner melakukan pembersihan data uji coba (reset operasional ke 0).',
    );

    return _json({
      'message':
          'Seluruh data transaksi, sesi, kas, dan riwayat uji coba berhasil dibersihkan ke 0.'
    });
  });

  // ================= PRODUCTS & STOCK =================
  router.get('/api/products', (Request req) async {
    final rows = await db.query('''
      SELECT p.id, p.name, p.price, p.stock, p.is_active, p.updated_at,
             COALESCE(
               NULLIF(p.image_url, ''),
               (SELECT image_url FROM product_images WHERE product_id = p.id ORDER BY id DESC LIMIT 1)
             ) AS image_url
      FROM products p
      WHERE p.is_active = 1
      ORDER BY p.id DESC
    ''');
    final data = rows
        .map((r) => {
              'id': _i(r['id']),
              'name': _s(r['name']),
              'price': _d(r['price']),
              'stock': _i(r['stock']),
              'image_url': r['image_url'] == null ? null : _s(r['image_url']),
              'is_active': _i(r['is_active']) == 1,
              'updated_at': _dt(r['updated_at']),
            })
        .toList();
    return _json({'data': data});
  });

  router.post('/api/products', (Request req) async {
    final user = await _authUser(req);
    if (user == null) return _json({'message': 'Unauthorized'}, status: 401);

    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final name = _s(body['name']).trim();
    final price = _d(body['price']);
    final stock = _i(body['stock']);
    final rawImageUrl = body['image_url']?.toString();

    if (name.isEmpty || price <= 0 || stock < 0) {
      return _json({'message': 'Nama, harga, dan stok produk harus valid.'},
          status: 400);
    }

    final host = req.headers['host'] ?? 'localhost:8080';
    final savedUrl =
        await _persistImage(rawImageUrl, 'products', 'prod_new', host);

    final res = await db.query(
      'INSERT INTO products (name, price, stock, image_url, created_by) VALUES (?, ?, ?, ?, ?)',
      [name, price, stock, savedUrl, user['id']],
    );
    final pid = res.insertId!;

    if (savedUrl != null && savedUrl.isNotEmpty) {
      try {
        await db.query(
          'INSERT INTO product_images (product_id, image_url, is_primary) VALUES (?, ?, 1)',
          [pid, savedUrl],
        );
      } catch (_) {}
    }
    await db.query(
      'INSERT INTO stock_movements (product_id, user_id, movement_type, quantity_change, stock_before, stock_after, note, created_at) VALUES (?, ?, "initial", ?, 0, ?, "Stok awal produk baru", NOW())',
      [pid, user['id'], stock, stock],
    );
    await _writeLog(user['id'], user['role'], 'CREATE_PRODUCT', 'product', pid,
        'Menambah produk "$name" (Harga: $price, Stok: $stock)');

    return _json(
        {'message': 'Produk ditambahkan', 'id': pid, 'image_url': savedUrl},
        status: 201);
  });

  router.put('/api/products/<id>', (Request req, String id) async {
    final user = await _authUser(req);
    if (user == null) return _json({'message': 'Unauthorized'}, status: 401);

    final pid = int.tryParse(id) ?? 0;
    final existing = await db.query(
        'SELECT name, price, stock, image_url FROM products WHERE id = ?',
        [pid]);
    if (existing.isEmpty) {
      return _json({'message': 'Produk tidak ditemukan'}, status: 404);
    }

    final oldStock = _i(existing.first['stock']);
    final oldDirectUrl = _s(existing.first['image_url']);
    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final name = _s(body['name']).trim();
    final price = _d(body['price']);
    final stock = _i(body['stock']);
    final rawImageUrl = body['image_url']?.toString();

    final host = req.headers['host'] ?? 'localhost:8080';
    final savedUrl =
        await _persistImage(rawImageUrl, 'products', 'prod_$pid', host);

    if (savedUrl != null && savedUrl.isNotEmpty) {
      if (oldDirectUrl.isNotEmpty && oldDirectUrl != savedUrl) {
        await _deleteCloudinaryAsset(oldDirectUrl);
      }
      try {
        final oldImgs = await db.query(
            'SELECT image_url FROM product_images WHERE product_id = ?', [pid]);
        for (final row in oldImgs) {
          final oldUrl = _s(row['image_url']);
          if (oldUrl != savedUrl && oldUrl != oldDirectUrl) {
            await _deleteCloudinaryAsset(oldUrl);
          }
        }
        await db.query('DELETE FROM product_images WHERE product_id = ?', [pid]);
        await db.query(
          'INSERT INTO product_images (product_id, image_url, is_primary) VALUES (?, ?, 1)',
          [pid, savedUrl],
        );
      } catch (_) {}

      await db.query(
        'UPDATE products SET name = ?, price = ?, stock = ?, image_url = ? WHERE id = ?',
        [name, price, stock, savedUrl, pid],
      );
    } else {
      await db.query(
        'UPDATE products SET name = ?, price = ?, stock = ? WHERE id = ?',
        [name, price, stock, pid],
      );
    }

    if (oldStock != stock) {
      await db.query(
        'INSERT INTO stock_movements (product_id, user_id, movement_type, quantity_change, stock_before, stock_after, note, created_at) VALUES (?, ?, "adjustment", ?, ?, ?, "Update stok via edit produk", NOW())',
        [pid, user['id'], stock - oldStock, oldStock, stock],
      );
    }
    await _writeLog(user['id'], user['role'], 'UPDATE_PRODUCT', 'product', pid,
        'Memperbarui produk "$name" (Harga: $price, Stok: $stock)');

    return _json({
      'message': 'Produk diperbarui',
      'image_url': (savedUrl != null && savedUrl.isNotEmpty)
          ? savedUrl
          : oldDirectUrl
    });
  });

  router.delete('/api/products/<id>', (Request req, String id) async {
    final user = await _authUser(req);
    if (user == null) return _json({'message': 'Unauthorized'}, status: 401);

    final pid = int.tryParse(id) ?? 0;
    final pRows =
        await db.query('SELECT image_url FROM products WHERE id = ?', [pid]);
    if (pRows.isNotEmpty) {
      await _deleteCloudinaryAsset(_s(pRows.first['image_url']));
    }
    try {
      final oldImgs = await db.query(
          'SELECT image_url FROM product_images WHERE product_id = ?', [pid]);
      for (final row in oldImgs) {
        await _deleteCloudinaryAsset(_s(row['image_url']));
      }
      await db.query('DELETE FROM product_images WHERE product_id = ?', [pid]);
    } catch (_) {}

    await db.query(
        'UPDATE products SET is_active = 0, image_url = NULL WHERE id = ?',
        [pid]);
    await _writeLog(user['id'], user['role'], 'DELETE_PRODUCT', 'product', pid,
        'Menonaktifkan/menghapus produk #$pid');
    return _json({'message': 'Produk dihapus'});
  });

  router.post('/api/products/<id>/stock', (Request req, String id) async {
    final user = await _authUser(req);
    if (user == null) return _json({'message': 'Unauthorized'}, status: 401);

    final pid = int.tryParse(id) ?? 0;
    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final delta = _i(body['delta']);
    final note = _s(body['note']).trim();

    final rows =
        await db.query('SELECT name, stock FROM products WHERE id = ?', [pid]);
    if (rows.isEmpty) {
      return _json({'message': 'Produk tidak ditemukan'}, status: 404);
    }
    final before = _i(rows.first['stock']);
    final after = (before + delta) < 0 ? 0 : (before + delta);

    await db.query('UPDATE products SET stock = ? WHERE id = ?', [after, pid]);
    await db.query(
      'INSERT INTO stock_movements (product_id, user_id, movement_type, quantity_change, stock_before, stock_after, note, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, NOW())',
      [
        pid,
        user['id'],
        delta >= 0 ? 'restock' : 'adjustment',
        after - before,
        before,
        after,
        note.isEmpty ? 'Penyesuaian stok manual' : note,
      ],
    );
    await _writeLog(user['id'], user['role'], 'ADJUST_STOCK', 'stock', pid,
        'Stok "${_s(rows.first['name'])}" berubah $before -> $after');
    return _json({'message': 'Stok diperbarui', 'stock': after});
  });

  router.get('/api/stock-movements', (Request req) async {
    final rows = await db.query('''
      SELECT sm.*, p.name AS product_name, u.name AS user_name
      FROM stock_movements sm
      JOIN products p ON p.id = sm.product_id
      JOIN users u ON u.id = sm.user_id
      ORDER BY sm.id DESC LIMIT 100
    ''');
    return _json({
      'data': rows
          .map((r) => {
                'id': _i(r['id']),
                'product_id': _i(r['product_id']),
                'product_name': _s(r['product_name']),
                'user_name': _s(r['user_name']),
                'movement_type': _s(r['movement_type']),
                'quantity_change': _i(r['quantity_change']),
                'stock_before': _i(r['stock_before']),
                'stock_after': _i(r['stock_after']),
                'note': _s(r['note']),
                'created_at': _dt(r['created_at']),
              })
          .toList()
    });
  });

  // ================= OPERATIONAL SESSIONS =================
  router.get('/api/sessions/active', (Request req) async {
    var rows = await db.query('''
      SELECT s.*, u1.name AS opened_by_name, u2.name AS closed_by_name
      FROM operational_sessions s
      JOIN users u1 ON u1.id = s.opened_by
      LEFT JOIN users u2 ON u2.id = s.closed_by
      WHERE s.status IN ('open', 'reopened')
      ORDER BY s.id DESC
      LIMIT 1
    ''');
    if (rows.isEmpty) {
      rows = await db.query('''
        SELECT s.*, u1.name AS opened_by_name, u2.name AS closed_by_name
        FROM operational_sessions s
        JOIN users u1 ON u1.id = s.opened_by
        LEFT JOIN users u2 ON u2.id = s.closed_by
        ORDER BY s.id DESC
        LIMIT 1
      ''');
    }
    if (rows.isEmpty) return _json({'data': null});
    final r = rows.first;
    return _json({
      'data': {
        'id': _i(r['id']),
        'session_date': _dt(r['session_date']),
        'opened_by_name': _s(r['opened_by_name']),
        'opened_at': _dt(r['opened_at']),
        'opening_cash': _d(r['opening_cash']),
        'closed_by_name':
            r['closed_by_name'] == null ? null : _s(r['closed_by_name']),
        'closed_at': r['closed_at'] == null ? null : _dt(r['closed_at']),
        'expected_cash': _d(r['expected_cash']),
        'actual_cash': r['actual_cash'] == null ? null : _d(r['actual_cash']),
        'cash_difference':
            r['cash_difference'] == null ? null : _d(r['cash_difference']),
        'status': _s(r['status']),
        'reopen_reason':
            r['reopen_reason'] == null ? null : _s(r['reopen_reason']),
      }
    });
  });

  router.get('/api/sessions', (Request req) async {
    final user = await _authUser(req);
    if (user == null) {
      return _json({'message': 'Unauthorized'}, status: 401);
    }
    final rows = await db.query('''
      SELECT s.*, u1.name AS opened_by_name, u2.name AS closed_by_name
      FROM operational_sessions s
      JOIN users u1 ON u1.id = s.opened_by
      LEFT JOIN users u2 ON u2.id = s.closed_by
      ORDER BY s.id DESC
    ''');
    return _json({
      'data': rows
          .map((r) => {
                'id': _i(r['id']),
                'session_date': _dt(r['session_date']),
                'opened_by_name': _s(r['opened_by_name']),
                'opened_at': _dt(r['opened_at']),
                'opening_cash': _d(r['opening_cash']),
                'closed_by_name': r['closed_by_name'] == null
                    ? null
                    : _s(r['closed_by_name']),
                'closed_at':
                    r['closed_at'] == null ? null : _dt(r['closed_at']),
                'expected_cash': _d(r['expected_cash']),
                'actual_cash':
                    r['actual_cash'] == null ? null : _d(r['actual_cash']),
                'cash_difference': r['cash_difference'] == null
                    ? null
                    : _d(r['cash_difference']),
                'status': _s(r['status']),
                'reopen_reason': r['reopen_reason'] == null
                    ? null
                    : _s(r['reopen_reason']),
              })
          .toList()
    });
  });

  router.post('/api/sessions/open', (Request req) async {
    final user = await _authUser(req);
    if (user == null) return _json({'message': 'Unauthorized'}, status: 401);

    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final openingCash = _d(body['opening_cash']);
    final sessionDateStr = _dateOnly(body['session_date']);

    final existingOpen = await db.query(
      'SELECT id FROM operational_sessions WHERE status IN ("open", "reopened")',
    );
    if (existingOpen.isNotEmpty) {
      return _json({
        'message':
            'Masih ada sesi operasional yang sedang aktif. Tutup sesi aktif terlebih dahulu.'
      }, status: 409);
    }

    Results res;
    try {
      res = await db.query(
        'INSERT INTO operational_sessions (session_date, opened_by, opened_at, opening_cash, expected_cash, status) VALUES (?, ?, NOW(), ?, ?, "open")',
        [sessionDateStr, user['id'], openingCash, openingCash],
      );
    } on Exception catch (e) {
      if (e.toString().contains('1062') || e.toString().toLowerCase().contains('duplicate')) {
        await _dropSessionDateUniqueIndex();

  // Koreksi tanggal transaksi & sesi 5 Des 2026 vs 6 Des 2026
  try {
    await db.query('''
      UPDATE operational_sessions
      SET session_date = '2026-12-05'
      WHERE id IN (1, 6, 7, 8) AND DATE(session_date) != '2026-12-05'
    ''');
    // Migrasi tanggal lama dinonaktifkan agar tanggal historis tetap terjaga
  } catch (_) {}


        res = await db.query(
          'INSERT INTO operational_sessions (session_date, opened_by, opened_at, opening_cash, expected_cash, status) VALUES (?, ?, NOW(), ?, ?, "open")',
          [sessionDateStr, user['id'], openingCash, openingCash],
        );
      } else {
        rethrow;
      }
    }

    await _writeLog(user['id'], user['role'], 'OPEN_SESSION', 'session', res.insertId,
        'Membuka sesi tanggal $sessionDateStr dengan saldo awal Rp ${openingCash.toStringAsFixed(0)}');

    final parsedDate = DateTime.tryParse(sessionDateStr) ?? DateTime.now();
    return _json({
      'data': {
        'id': res.insertId,
        'session_date': parsedDate.toIso8601String(),
        'opened_by_name': user['name'],
        'opened_at': DateTime.now().toIso8601String(),
        'opening_cash': openingCash,
        'expected_cash': openingCash,
        'status': 'open',
      }
    });
  });

  router.post('/api/sessions/<id>/close', (Request req, String id) async {
    final user = await _authUser(req);
    if (user == null) return _json({'message': 'Unauthorized'}, status: 401);

    final sid = int.tryParse(id) ?? 0;
    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final actualCash = _d(body['actual_cash']);

    final rows = await db.query(
        'SELECT opening_cash, session_date FROM operational_sessions WHERE id = ?',
        [sid]);
    if (rows.isEmpty) {
      return _json({'message': 'Sesi tidak ditemukan'}, status: 404);
    }
    final opening = _d(rows.first['opening_cash']);

    final inRows = await db.query(
      'SELECT COALESCE(SUM(total_amount),0) AS total FROM transactions WHERE session_id = ? AND status = "completed" AND payment_method = "tunai"',
      [sid],
    );
    final outRows = await db.query(
      'SELECT COALESCE(SUM(amount),0) AS total FROM expenses WHERE session_id = ? AND payment_method = "tunai"',
      [sid],
    );
    final expected =
        opening + _d(inRows.first['total']) - _d(outRows.first['total']);
    final diff = actualCash - expected;

    await db.query(
      'UPDATE operational_sessions SET closed_by = ?, closed_at = NOW(), expected_cash = ?, actual_cash = ?, cash_difference = ?, status = "closed" WHERE id = ?',
      [user['id'], expected, actualCash, diff, sid],
    );
    await _writeLog(user['id'], user['role'], 'CLOSE_SESSION', 'session', sid,
        'Menutup sesi #$sid (Seharusnya: $expected, Aktual: $actualCash, Selisih: $diff)');

    return _json({
      'data': {
        'id': sid,
        'session_date': _dt(rows.first['session_date']),
        'opened_by_name': user['name'],
        'opened_at': DateTime.now().toIso8601String(),
        'opening_cash': opening,
        'closed_by_name': user['name'],
        'closed_at': DateTime.now().toIso8601String(),
        'expected_cash': expected,
        'actual_cash': actualCash,
        'cash_difference': diff,
        'status': 'closed',
      }
    });
  });

  router.post('/api/sessions/<id>/reopen', (Request req, String id) async {
    final user = await _authUser(req);
    if (user == null || user['role'] != 'owner') {
      return _json(
          {'message': 'Hanya Owner yang berhak membuka kembali sesi.'},
          status: 403);
    }
    final sid = int.tryParse(id) ?? 0;
    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final reason = _s(body['reason']).trim();
    if (reason.isEmpty) {
      return _json({'message': 'Alasan pembukaan kembali sesi wajib diisi.'},
          status: 400);
    }

    final otherOpen = await db.query(
      'SELECT id FROM operational_sessions WHERE status IN ("open", "reopened") AND id != ?',
      [sid],
    );
    if (otherOpen.isNotEmpty) {
      return _json({
        'message':
            'Masih ada sesi lain yang sedang aktif. Tutup sesi aktif terlebih dahulu sebelum membuka kembali sesi ini.'
      }, status: 409);
    }

    await db.query(
      'UPDATE operational_sessions SET status = "reopened", reopen_reason = ?, closed_at = NULL, closed_by = NULL, actual_cash = NULL, cash_difference = NULL WHERE id = ?',
      [reason, sid],
    );

    final updatedRows = await db.query('''
      SELECT s.*, u1.name AS opened_by_name, u2.name AS closed_by_name
      FROM operational_sessions s
      JOIN users u1 ON u1.id = s.opened_by
      LEFT JOIN users u2 ON u2.id = s.closed_by
      WHERE s.id = ?
      LIMIT 1
    ''', [sid]);

    if (updatedRows.isEmpty) {
      return _json({'message': 'Sesi tidak ditemukan.'}, status: 404);
    }

    final r = updatedRows.first;
    await _writeLog(user['id'], user['role'], 'REOPEN_SESSION', 'session', sid,
        'Owner membuka kembali sesi #$sid. Alasan: $reason');

    return _json({
      'message': 'Sesi berhasil dibuka kembali',
      'data': {
        'id': _i(r['id']),
        'session_date': _dt(r['session_date']),
        'opened_by_name': _s(r['opened_by_name']),
        'opened_at': _dt(r['opened_at']),
        'opening_cash': _d(r['opening_cash']),
        'closed_by_name': null,
        'closed_at': null,
        'expected_cash': _d(r['expected_cash']),
        'actual_cash': null,
        'cash_difference': null,
        'status': _s(r['status']),
        'reopen_reason': _s(r['reopen_reason']),
      }
    });
  });

  // ================= TRANSACTIONS =================
  router.get('/api/transactions', (Request req) async {
    final user = await _authUser(req);
    if (user == null) return _json({'message': 'Unauthorized'}, status: 401);

    final isOwner = user['role'] == 'owner';
    final rows = isOwner
        ? await db.query('''
            SELECT t.*, u.name AS cashier_name
            FROM transactions t JOIN users u ON u.id = t.cashier_id
            ORDER BY t.id DESC
          ''')
        : await db.query('''
            SELECT t.*, u.name AS cashier_name
            FROM transactions t JOIN users u ON u.id = t.cashier_id
            WHERE t.cashier_id = ?
            ORDER BY t.id DESC
          ''', [user['id']]);

    final List<JsonMap> result = [];
    for (final r in rows) {
      final tid = _i(r['id']);
      final itemRows = await db.query(
          'SELECT * FROM transaction_details WHERE transaction_id = ?', [tid]);
      result.add({
        'id': tid,
        'invoice_number': _s(r['invoice_number']),
        'session_id': _i(r['session_id']),
        'cashier_id': _i(r['cashier_id']),
        'cashier_name': _s(r['cashier_name']),
        'subtotal': _d(r['subtotal']),
        'total_amount': _d(r['total_amount']),
        'payment_method': _s(r['payment_method']),
        'cash_received': _d(r['cash_received']),
        'change_amount': _d(r['change_amount']),
        'status': _s(r['status']),
        'created_at': _dt(r['created_at']),
        'items': itemRows
            .map((ir) => {
                  'product_id': _i(ir['product_id']),
                  'product_name_snapshot': _s(ir['product_name_snapshot']),
                  'unit_price': _d(ir['unit_price']),
                  'quantity': _i(ir['quantity']),
                  'subtotal': _d(ir['subtotal']),
                })
            .toList(),
      });
    }
    return _json({'data': result});
  });

  router.post('/api/transactions', (Request req) async {
    final user = await _authUser(req);
    if (user == null) return _json({'message': 'Unauthorized'}, status: 401);

    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final invoice = _s(body['invoice_number']).trim();
    final sessionId = _i(body['session_id']);
    final method = _s(body['payment_method']);
    final cashReceived = _d(body['cash_received']);
    final items = (body['items'] as List<dynamic>? ?? []);

    if (items.isEmpty) {
      return _json({'message': 'Keranjang kosong.'}, status: 400);
    }

    final sessRows = await db.query(
        'SELECT status, session_date FROM operational_sessions WHERE id = ?',
        [sessionId]);
    if (sessRows.isEmpty || _s(sessRows.first['status']) == 'closed') {
      return _json(
          {'message': 'Sesi operasional belum dibuka atau sudah ditutup.'},
          status: 400);
    }

    final sessDateStr = _dateOnly(sessRows.first['session_date']);
    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    final txTimestamp = '$sessDateStr $timeStr';

    final dup = await db.query(
        'SELECT id FROM transactions WHERE invoice_number = ?', [invoice]);
    if (dup.isNotEmpty) {
      return _json({'message': 'Transaksi duplikat terdeteksi.'}, status: 409);
    }

    double subtotal = 0;
    for (final it in items) {
      subtotal += _d(it['subtotal']);
    }
    final paid = method == 'tunai' ? cashReceived : subtotal;
    if (method == 'tunai' && paid < subtotal) {
      return _json({'message': 'Uang tunai kurang dari total pembayaran.'},
          status: 400);
    }
    final change = paid - subtotal;

    final txRes = await db.query(
      'INSERT INTO transactions (invoice_number, session_id, cashier_id, subtotal, total_amount, payment_method, cash_received, change_amount, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, "completed", ?)',
      [
        invoice,
        sessionId,
        user['id'],
        subtotal,
        subtotal,
        method,
        paid,
        change,
        txTimestamp
      ],
    );
    final tid = txRes.insertId!;

    for (final it in items) {
      final pid = _i(it['product_id']);
      final qty = _i(it['quantity']);
      final unitPrice = _d(it['unit_price']);
      final itemSub = _d(it['subtotal']);
      final pName = _s(it['product_name_snapshot']);

      await db.query(
        'INSERT INTO transaction_details (transaction_id, product_id, product_name_snapshot, unit_price, quantity, subtotal) VALUES (?, ?, ?, ?, ?, ?)',
        [tid, pid, pName, unitPrice, qty, itemSub],
      );

      final pRows =
          await db.query('SELECT stock FROM products WHERE id = ?', [pid]);
      if (pRows.isNotEmpty) {
        final before = _i(pRows.first['stock']);
        final after = (before - qty) < 0 ? 0 : (before - qty);
        await db
            .query('UPDATE products SET stock = ? WHERE id = ?', [after, pid]);
        await db.query(
          'INSERT INTO stock_movements (product_id, user_id, movement_type, quantity_change, stock_before, stock_after, note, created_at) VALUES (?, ?, "sale", ?, ?, ?, ?, NOW())',
          [pid, user['id'], -qty, before, after, 'Penjualan $invoice'],
        );
      }
    }

    final accType = method == 'tunai' ? 'tunai' : 'transfer';
    await db.query(
      'UPDATE financial_accounts SET current_balance = current_balance + ? WHERE account_type = ?',
      [subtotal, accType],
    );
    final accRows = await db.query(
        'SELECT id FROM financial_accounts WHERE account_type = ?', [accType]);
    await db.query(
      'INSERT INTO financial_movements (account_id, movement_type, source_type, reference_id, amount, description, created_by, created_at) VALUES (?, "in", "sale", ?, ?, ?, ?, NOW())',
      [accRows.first['id'], tid, subtotal, 'Penjualan POS $invoice', user['id']],
    );

    return _json({
      'data': {
        'id': tid,
        'invoice_number': invoice,
        'session_id': sessionId,
        'cashier_id': user['id'],
        'cashier_name': user['name'],
        'subtotal': subtotal,
        'total_amount': subtotal,
        'payment_method': method,
        'cash_received': paid,
        'change_amount': change,
        'status': 'completed',
        'created_at': _dt(txTimestamp),
        'items': items,
      }
    }, status: 201);
  });

  // ================= EXPENSES =================
  router.get('/api/expenses', (Request req) async {
    final user = await _authUser(req);
    if (user == null) return _json({'message': 'Unauthorized'}, status: 401);

    final isOwner = user['role'] == 'owner';
    final rows = isOwner
        ? await db.query('''
            SELECT e.*, c.name AS category, u.name AS user_name, u.role AS created_by_role
            FROM expenses e
            JOIN expense_categories c ON c.id = e.category_id
            JOIN users u ON u.id = e.user_id
            ORDER BY e.id DESC
          ''')
        : await db.query('''
            SELECT e.*, c.name AS category, u.name AS user_name, u.role AS created_by_role
            FROM expenses e
            JOIN expense_categories c ON c.id = e.category_id
            JOIN users u ON u.id = e.user_id
            WHERE e.user_id = ?
            ORDER BY e.id DESC
          ''', [user['id']]);

    return _json({
      'data': rows
          .map((r) => {
                'id': _i(r['id']),
                'session_id': _i(r['session_id']),
                'user_id': _i(r['user_id']),
                'user_name': _s(r['user_name']),
                'created_by_role': _s(r['created_by_role']),
                'category': _s(r['category']),
                'title': _s(r['title']),
                'amount': _d(r['amount']),
                'payment_method': _s(r['payment_method']),
                'receipt_image_url': r['receipt_image_url'] == null
                    ? null
                    : _s(r['receipt_image_url']),
                'expense_date': _dt(r['expense_date']),
              })
          .toList()
    });
  });

  router.post('/api/expenses', (Request req) async {
    final user = await _authUser(req);
    if (user == null) return _json({'message': 'Unauthorized'}, status: 401);

    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final title = _s(body['title']).trim();
    final catName = _s(body['category']).trim();
    final amount = _d(body['amount']);
    final method =
        _s(body['payment_method']) == 'transfer' ? 'transfer' : 'tunai';
    final sessionId = _i(body['session_id']);
    final rawReceiptUrl = body['receipt_image_url']?.toString();

    final host = req.headers['host'] ?? 'localhost:8080';
    final receiptUrl =
        await _persistImage(rawReceiptUrl, 'receipts', 'nota', host);

    final catRows = await db.query(
        'SELECT id FROM expense_categories WHERE name = ? LIMIT 1', [catName]);
    final catId = catRows.isNotEmpty ? _i(catRows.first['id']) : 3;

    final res = await db.query(
      'INSERT INTO expenses (session_id, category_id, user_id, title, amount, payment_method, receipt_image_url, expense_date) VALUES (?, ?, ?, ?, ?, ?, ?, NOW())',
      [
        sessionId == 0 ? null : sessionId,
        catId,
        user['id'],
        title,
        amount,
        method,
        receiptUrl
      ],
    );
    final eid = res.insertId!;

    await db.query(
      'UPDATE financial_accounts SET current_balance = current_balance - ? WHERE account_type = ?',
      [amount, method],
    );
    final accRows = await db.query(
        'SELECT id FROM financial_accounts WHERE account_type = ?', [method]);
    await db.query(
      'INSERT INTO financial_movements (account_id, movement_type, source_type, reference_id, amount, description, created_by, created_at) VALUES (?, "out", "expense", ?, ?, ?, ?, NOW())',
      [
        accRows.first['id'],
        eid,
        amount,
        'Pengeluaran: $title ($catName)',
        user['id']
      ],
    );
    await _writeLog(user['id'], user['role'], 'CREATE_EXPENSE', 'expense', eid,
        'Mencatat pengeluaran "$title" sebesar Rp ${amount.toStringAsFixed(0)}');

    return _json({'message': 'Pengeluaran tersimpan', 'id': eid}, status: 201);
  });

  router.delete('/api/expenses/<id>', (Request req, String id) async {
    final user = await _authUser(req);
    if (user == null) return _json({'message': 'Unauthorized'}, status: 401);

    final eid = int.tryParse(id) ?? 0;
    final rows = await db.query(
        'SELECT user_id, amount, payment_method, title, receipt_image_url FROM expenses WHERE id = ?',
        [eid]);
    if (rows.isEmpty) {
      return _json({'message': 'Data tidak ditemukan'}, status: 404);
    }

    if (user['role'] == 'kasir' && _i(rows.first['user_id']) != user['id']) {
      return _json({
        'message': 'Kasir hanya dapat menghapus catatan pengeluarannya sendiri.'
      }, status: 403);
    }

    await _deleteCloudinaryAsset(_s(rows.first['receipt_image_url']));

    final amount = _d(rows.first['amount']);
    final method = _s(rows.first['payment_method']);
    await db.query(
      'UPDATE financial_accounts SET current_balance = current_balance + ? WHERE account_type = ?',
      [amount, method],
    );
    await db.query('DELETE FROM expenses WHERE id = ?', [eid]);
    await _writeLog(user['id'], user['role'], 'DELETE_EXPENSE', 'expense', eid,
        'Menghapus pengeluaran "${_s(rows.first['title'])}"');
    return _json({'message': 'Pengeluaran dihapus'});
  });

  // ================= FINANCE & LOGS (OWNER ONLY) =================
  router.get('/api/finance', (Request req) async {
    final user = await _authUser(req);
    if (user == null || user['role'] != 'owner') {
      return _json({'message': 'Akses keuangan lengkap hanya untuk Owner.'},
          status: 403);
    }
    final accRows = await db
        .query('SELECT account_type, current_balance FROM financial_accounts');
    double tunai = 0;
    double transfer = 0;
    for (final a in accRows) {
      if (_s(a['account_type']) == 'tunai') tunai = _d(a['current_balance']);
      if (_s(a['account_type']) == 'transfer') {
        transfer = _d(a['current_balance']);
      }
    }
    final movRows = await db.query('''
      SELECT fm.*, fa.account_type, u.name AS created_by_name
      FROM financial_movements fm
      JOIN financial_accounts fa ON fa.id = fm.account_id
      JOIN users u ON u.id = fm.created_by
      ORDER BY fm.id DESC LIMIT 100
    ''');
    return _json({
      'tunai_balance': tunai,
      'transfer_balance': transfer,
      'movements': movRows
          .map((m) => {
                'id': _i(m['id']),
                'account_type': _s(m['account_type']),
                'movement_type': _s(m['movement_type']),
                'source_type': _s(m['source_type']),
                'amount': _d(m['amount']),
                'description': _s(m['description']),
                'created_by_name': _s(m['created_by_name']),
                'created_at': _dt(m['created_at']),
              })
          .toList()
    });
  });

  router.post('/api/activity-logs', (Request req) async {
    final user = await _authUser(req);
    if (user == null) return _json({'message': 'Unauthorized'}, status: 401);
    final body = jsonDecode(await req.readAsString()) as JsonMap;
    final action = _s(body['action_type']).trim().isEmpty
        ? 'ACTIVITY'
        : _s(body['action_type']).trim();
    final entity = _s(body['entity_type']).trim().isEmpty
        ? 'system'
        : _s(body['entity_type']).trim();
    final desc = _s(body['description']).trim();
    if (desc.isEmpty) {
      return _json({'message': 'Deskripsi log kosong'}, status: 400);
    }
    await _writeLog(user['id'], user['role'], action, entity, null, desc);
    return _json({'message': 'Log tersimpan'}, status: 201);
  });

  router.get('/api/activity-logs', (Request req) async {
    final user = await _authUser(req);
    if (user == null || user['role'] != 'owner') {
      return _json(
          {'message': 'Hanya Owner yang dapat melihat Log Aktivitas.'},
          status: 403);
    }
    final rows = await db.query('''
      SELECT al.*, u.name AS user_name
      FROM activity_logs al
      JOIN users u ON u.id = al.user_id
      ORDER BY al.id DESC LIMIT 150
    ''');
    return _json({
      'data': rows
          .map((r) => {
                'id': _i(r['id']),
                'user_name': _s(r['user_name']),
                'role': _s(r['role']),
                'action_type': _s(r['action_type']),
                'entity_type': _s(r['entity_type']),
                'description': _s(r['description']),
                'created_at': _dt(r['created_at']),
              })
          .toList()
    });
  });

    router.post('/api/admin/import-seed', (Request req) async {
      final file = File('/app/rumah_ibu_cake_cloud.sql');
      if (!await file.exists()) {
        return _json({'message': 'File seed SQL tidak ditemukan di server.'},
            status: 404);
      }

      final sqlContent = await file.readAsString();
      final lines = const LineSplitter().convert(sqlContent);
      final buffer = StringBuffer();
      int executed = 0;
      final errors = <String>[];

      await db.query('SET FOREIGN_KEY_CHECKS = 0');
      try {
        for (final rawLine in lines) {
          final line = rawLine.trim();
          if (line.isEmpty || line.startsWith('--') || line.startsWith('/*')) {
            continue;
          }
          buffer.writeln(rawLine);
          if (line.endsWith(';')) {
            final stmt = buffer.toString().trim();
            buffer.clear();
            if (stmt.toUpperCase().startsWith('INSERT INTO')) {
              final ignoreStmt =
                  stmt.replaceFirst(RegExp(r'^INSERT INTO', caseSensitive: false), 'INSERT IGNORE INTO');
              try {
                await db.query(ignoreStmt);
                executed++;
              } catch (e) {
                errors.add(e.toString());
              }
            }
          }
        }
      } finally {
        await db.query('SET FOREIGN_KEY_CHECKS = 1');
      }

      return _json({
        'message': 'Import data seed selesai.',
        'statements_executed': executed,
        'errors': errors,
      });
    });
  Middleware apiPrefixAlias() {
    return (Handler innerHandler) {
      return (Request req) {
        final path = req.url.path;
        if (!path.startsWith('api/') && path != 'api' && !path.startsWith('uploads/')) {
          final updatedUri = req.requestedUri.replace(path: '/api/$path');
          req = Request(
            req.method,
            updatedUri,
            headers: req.headers,
            body: req.read(),
            context: req.context,
            encoding: req.encoding,
            protocolVersion: req.protocolVersion,
          );
        }
        return innerHandler(req);
      };
    };
  }
  final handler = const Pipeline()
      .addMiddleware(corsHeaders())
      .addMiddleware(logRequests())
      .addMiddleware(apiPrefixAlias())
      .addHandler(router.call);

  final port = int.tryParse(Platform.environment['PORT'] ?? '8080') ?? 8080;
  final server = await io.serve(handler, InternetAddress.anyIPv4, port);
  stdout.writeln(
      'Rumah Ibu Cake REST API aktif di http://${server.address.host}:${server.port}');
}


















