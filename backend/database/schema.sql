CREATE DATABASE IF NOT EXISTS rumah_ibu_cake CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE rumah_ibu_cake;

-- 1. Tabel Users (1 Owner & 1 Kasir)
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  staff_code VARCHAR(30) NOT NULL UNIQUE,
  name VARCHAR(100) NOT NULL,
  pin_hash VARCHAR(255) NOT NULL,
  role ENUM('kasir', 'owner') NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Tabel Products
CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  price DECIMAL(12,2) NOT NULL DEFAULT 0,
  stock INT NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_by INT NULL,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
);

-- 3. Tabel Product Images
CREATE TABLE IF NOT EXISTS product_images (
  id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  image_url TEXT NOT NULL,
  is_primary TINYINT(1) NOT NULL DEFAULT 1,
  uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- 4. Tabel Operational Sessions (1 Sesi Operasional per Hari)
CREATE TABLE IF NOT EXISTS operational_sessions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  session_date DATE NOT NULL UNIQUE,
  opened_by INT NOT NULL,
  opened_at DATETIME NOT NULL,
  opening_cash DECIMAL(12,2) NOT NULL DEFAULT 0,
  closed_by INT NULL,
  closed_at DATETIME NULL,
  expected_cash DECIMAL(12,2) NOT NULL DEFAULT 0,
  actual_cash DECIMAL(12,2) NULL,
  cash_difference DECIMAL(12,2) NULL,
  status ENUM('open', 'closed', 'reopened') NOT NULL DEFAULT 'open',
  reopen_reason TEXT NULL,
  FOREIGN KEY (opened_by) REFERENCES users(id),
  FOREIGN KEY (closed_by) REFERENCES users(id)
);

-- 5. Tabel Transactions
CREATE TABLE IF NOT EXISTS transactions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  invoice_number VARCHAR(50) NOT NULL UNIQUE,
  session_id INT NOT NULL,
  cashier_id INT NOT NULL,
  subtotal DECIMAL(12,2) NOT NULL,
  total_amount DECIMAL(12,2) NOT NULL,
  payment_method ENUM('tunai', 'qris_transfer') NOT NULL,
  cash_received DECIMAL(12,2) NOT NULL DEFAULT 0,
  change_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  status ENUM('completed', 'cancelled') NOT NULL DEFAULT 'completed',
  created_at DATETIME NOT NULL,
  FOREIGN KEY (session_id) REFERENCES operational_sessions(id),
  FOREIGN KEY (cashier_id) REFERENCES users(id)
);

-- 6. Tabel Transaction Details
CREATE TABLE IF NOT EXISTS transaction_details (
  id INT AUTO_INCREMENT PRIMARY KEY,
  transaction_id INT NOT NULL,
  product_id INT NOT NULL,
  product_name_snapshot VARCHAR(120) NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  quantity INT NOT NULL,
  subtotal DECIMAL(12,2) NOT NULL,
  FOREIGN KEY (transaction_id) REFERENCES transactions(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id)
);

-- 7. Tabel Expense Categories
CREATE TABLE IF NOT EXISTS expense_categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(60) NOT NULL UNIQUE
);

-- 8. Tabel Expenses
CREATE TABLE IF NOT EXISTS expenses (
  id INT AUTO_INCREMENT PRIMARY KEY,
  session_id INT NULL,
  category_id INT NOT NULL,
  user_id INT NOT NULL,
  title VARCHAR(150) NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  payment_method ENUM('tunai', 'transfer') NOT NULL DEFAULT 'tunai',
  receipt_image_url TEXT NULL,
  expense_date DATETIME NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (session_id) REFERENCES operational_sessions(id) ON DELETE SET NULL,
  FOREIGN KEY (category_id) REFERENCES expense_categories(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 9. Tabel Financial Accounts (Tunai & Rekening/Transfer Terpisah)
CREATE TABLE IF NOT EXISTS financial_accounts (
  id INT AUTO_INCREMENT PRIMARY KEY,
  account_type ENUM('tunai', 'transfer') NOT NULL UNIQUE,
  account_name VARCHAR(80) NOT NULL,
  current_balance DECIMAL(14,2) NOT NULL DEFAULT 0,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 10. Tabel Financial Movements
CREATE TABLE IF NOT EXISTS financial_movements (
  id INT AUTO_INCREMENT PRIMARY KEY,
  account_id INT NOT NULL,
  movement_type ENUM('in', 'out', 'transfer_in', 'transfer_out') NOT NULL,
  source_type ENUM('opening_balance', 'sale', 'expense', 'manual', 'internal_transfer') NOT NULL,
  reference_id INT NULL,
  amount DECIMAL(14,2) NOT NULL,
  description VARCHAR(255) NOT NULL,
  created_by INT NOT NULL,
  created_at DATETIME NOT NULL,
  FOREIGN KEY (account_id) REFERENCES financial_accounts(id),
  FOREIGN KEY (created_by) REFERENCES users(id)
);

-- 11. Tabel Stock Movements
CREATE TABLE IF NOT EXISTS stock_movements (
  id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  user_id INT NOT NULL,
  movement_type ENUM('initial', 'restock', 'adjustment', 'sale') NOT NULL,
  quantity_change INT NOT NULL,
  stock_before INT NOT NULL,
  stock_after INT NOT NULL,
  note VARCHAR(255) NULL,
  created_at DATETIME NOT NULL,
  FOREIGN KEY (product_id) REFERENCES products(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 12. Tabel Activity Logs
CREATE TABLE IF NOT EXISTS activity_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  role ENUM('kasir', 'owner') NOT NULL,
  action_type VARCHAR(50) NOT NULL,
  entity_type VARCHAR(50) NOT NULL,
  entity_id INT NULL,
  description TEXT NOT NULL,
  created_at DATETIME NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- SEED DATA AWAL (PIN Default: 123456)
INSERT IGNORE INTO users (id, staff_code, name, pin_hash, role) VALUES
(1, 'OWNER-01', 'Ibu Rina', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'owner'),
(2, 'KASIR-01', 'Kasir Counter', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'kasir');

INSERT IGNORE INTO expense_categories (id, name) VALUES
(1, 'Bahan Baku'),
(2, 'Kemasan'),
(3, 'Operasional'),
(4, 'Lainnya');

INSERT IGNORE INTO financial_accounts (id, account_type, account_name, current_balance) VALUES
(1, 'tunai', 'Kas Tunai Toko', 1500000),
(2, 'transfer', 'Rekening Bank & QRIS', 4250000);

INSERT IGNORE INTO products (id, name, price, stock, created_by) VALUES
(1, 'Cake Ulang Tahun', 185000, 12, 1),
(2, 'Donat Kampung', 8000, 45, 1),
(3, 'Kue Kering Nastar', 75000, 20, 1),
(4, 'Dessert Box Belgian', 35000, 18, 1),
(5, 'Roti Sobek Keju', 22000, 25, 1),
(6, 'Bolu Marmer Jadul', 120000, 15, 1),
(7, 'Lapis Legit Spesial', 220000, 10, 1),
(8, 'Sus Vla Vanilla', 24000, 30, 1);
