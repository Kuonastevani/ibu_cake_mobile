-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: rumah_ibu_cake
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `activity_logs`
--

DROP TABLE IF EXISTS `activity_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `activity_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `role` enum('kasir','owner') NOT NULL,
  `action_type` varchar(50) NOT NULL,
  `entity_type` varchar(50) NOT NULL,
  `entity_id` int(11) DEFAULT NULL,
  `description` text NOT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `activity_logs_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=125 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `activity_logs`
--

LOCK TABLES `activity_logs` WRITE;
/*!40000 ALTER TABLE `activity_logs` DISABLE KEYS */;
INSERT INTO `activity_logs` VALUES (1,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 19:46:00'),(2,2,'kasir','OPEN_SESSION','session',1,'Membuka sesi operasional dengan saldo awal Rp 211000','2026-12-05 19:46:38'),(3,2,'kasir','CLOSE_SESSION','session',1,'Menutup sesi #1 (Seharusnya: 227000.0, Aktual: 200000.0, Selisih: -27000.0)','2026-12-05 19:53:00'),(4,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 19:59:46'),(5,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:05:32'),(6,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:13:01'),(7,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:13:54'),(8,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:14:41'),(9,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:15:25'),(10,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:20:38'),(11,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:21:03'),(12,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:31:23'),(13,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:31:36'),(14,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:32:39'),(15,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:33:59'),(16,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:38:33'),(17,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:41:30'),(18,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:41:53'),(19,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:42:14'),(20,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:47:36'),(21,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:57:43'),(22,2,'kasir','OPEN_SESSION','session',6,'Membuka sesi operasional dengan saldo awal Rp 200000','2026-12-05 21:16:23'),(23,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 21:17:21'),(24,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 21:18:24'),(25,2,'kasir','CLOSE_SESSION','session',6,'Menutup sesi #6 (Seharusnya: 331000.0, Aktual: 180000.0, Selisih: -151000.0)','2026-12-05 21:18:39'),(26,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 21:19:15'),(27,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 21:20:13'),(28,2,'kasir','OPEN_SESSION','session',7,'Membuka sesi operasional dengan saldo awal Rp 200000','2026-12-05 21:25:27'),(29,2,'kasir','CLOSE_SESSION','session',7,'Menutup sesi #7 (Seharusnya: 200000.0, Aktual: 20000.0, Selisih: -180000.0)','2026-12-05 21:25:37'),(30,2,'kasir','OPEN_SESSION','session',8,'Membuka sesi operasional dengan saldo awal Rp 200000','2026-12-05 21:29:21'),(31,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 21:29:57'),(32,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 21:46:27'),(33,2,'kasir','CLOSE_SESSION','session',8,'Menutup sesi #8 (Seharusnya: 200000.0, Aktual: 200000.0, Selisih: 0.0)','2026-12-05 21:46:42'),(34,2,'kasir','OPEN_SESSION','session',9,'Membuka sesi tanggal 2026-12-06 dengan saldo awal Rp 200000','2026-12-05 21:46:48'),(35,2,'kasir','CLOSE_SESSION','session',9,'Menutup sesi #9 (Seharusnya: 200000.0, Aktual: 200000.0, Selisih: 0.0)','2026-12-05 21:46:57'),(36,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 21:47:49'),(37,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 21:51:08'),(38,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 21:51:25'),(39,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 21:51:58'),(40,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 21:52:35'),(41,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 21:52:52'),(42,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 15:19:40'),(43,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:01:34'),(44,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:02:27'),(45,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:19:18'),(46,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:20:12'),(47,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:22:28'),(48,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:29:00'),(49,2,'kasir','UPDATE_PRODUCT','product',8,'Memperbarui produk \"Sus Vla Vanilla\" (Harga: 24000.0, Stok: 27)','2026-12-06 16:29:31'),(50,2,'kasir','UPDATE_PRODUCT','product',7,'Memperbarui produk \"Lapis Legit Spesial\" (Harga: 220000.0, Stok: 9)','2026-12-06 16:29:40'),(51,2,'kasir','UPDATE_PRODUCT','product',6,'Memperbarui produk \"Bolu Marmer Jadul\" (Harga: 120000.0, Stok: 14)','2026-12-06 16:29:47'),(52,2,'kasir','UPDATE_PRODUCT','product',5,'Memperbarui produk \"Roti Sobek Keju\" (Harga: 22000.0, Stok: 24)','2026-12-06 16:29:54'),(53,2,'kasir','UPDATE_PRODUCT','product',4,'Memperbarui produk \"Dessert Box Belgian\" (Harga: 35000.0, Stok: 17)','2026-12-06 16:30:03'),(54,2,'kasir','UPDATE_PRODUCT','product',3,'Memperbarui produk \"Kue Kering Nastar\" (Harga: 75000.0, Stok: 18)','2026-12-06 16:30:11'),(55,2,'kasir','UPDATE_PRODUCT','product',2,'Memperbarui produk \"Donat Kampung\" (Harga: 8000.0, Stok: 39)','2026-12-06 16:30:19'),(56,2,'kasir','UPDATE_PRODUCT','product',1,'Memperbarui produk \"Cake Ulang Tahun\" (Harga: 185000.0, Stok: 10)','2026-12-06 16:30:25'),(57,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:30:34'),(58,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:30:48'),(59,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:36:14'),(60,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:37:59'),(61,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:39:17'),(62,2,'kasir','OPEN_SESSION','session',10,'Membuka sesi tanggal 2026-12-06 dengan saldo awal Rp 200000','2026-12-06 16:39:20'),(63,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:39:46'),(64,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:42:56'),(65,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:43:03'),(66,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:43:21'),(67,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:43:56'),(68,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:44:38'),(69,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:46:26'),(70,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:50:09'),(71,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:50:21'),(72,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:50:31'),(73,2,'kasir','CLOSE_SESSION','session',10,'Menutup sesi #10 (Seharusnya: 1540000.0, Aktual: 250000.0, Selisih: -1290000.0)','2026-12-06 16:50:42'),(74,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:51:07'),(75,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:51:36'),(76,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:52:08'),(77,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:53:56'),(78,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 17:03:02'),(79,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:03:15'),(80,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:04:38'),(81,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:05:08'),(82,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:05:29'),(83,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:11:06'),(84,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:13:37'),(85,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngtet','2026-12-06 17:14:04'),(86,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:09'),(87,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:09'),(88,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:09'),(89,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:10'),(90,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:10'),(91,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:10'),(92,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:10'),(93,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:10'),(94,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:10'),(95,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:11'),(96,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:11'),(97,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:11'),(98,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:11'),(99,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:11'),(100,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:11'),(101,1,'owner','REOPEN_SESSION','session',10,'Owner membuka kembali sesi #10. Alasan: test','2026-12-06 17:16:00'),(102,1,'owner','REOPEN_SESSION','session',10,'Owner membuka kembali sesi #10. Alasan: test','2026-12-06 17:16:01'),(103,1,'owner','REOPEN_SESSION','session',10,'Owner membuka kembali sesi #10. Alasan: test','2026-12-06 17:16:01'),(104,1,'owner','REOPEN_SESSION','session',10,'Owner membuka kembali sesi #10. Alasan: test','2026-12-06 17:16:01'),(105,1,'owner','REOPEN_SESSION','session',10,'Owner membuka kembali sesi #10. Alasan: test','2026-12-06 17:16:02'),(106,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 17:22:42'),(107,2,'kasir','CLOSE_SESSION','session',10,'Menutup sesi #10 (Seharusnya: 1540000.0, Aktual: 1540000.0, Selisih: 0.0)','2026-12-06 17:23:03'),(108,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:23:26'),(109,1,'owner','REOPEN_SESSION','session',7,'Owner membuka kembali sesi #7. Alasan: ter','2026-12-06 17:23:48'),(110,1,'owner','REOPEN_SESSION','session',7,'Owner membuka kembali sesi #7. Alasan: ter','2026-12-06 17:23:49'),(111,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 17:23:57'),(112,2,'kasir','CLOSE_SESSION','session',8,'Menutup sesi #8 (Seharusnya: 468000.0, Aktual: 468000.0, Selisih: 0.0)','2026-12-06 17:24:24'),(113,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:24:33'),(114,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 20:24:27'),(115,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 20:26:17'),(116,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 20:26:54'),(117,2,'kasir','CLOSE_SESSION','session',7,'Menutup sesi #7 (Seharusnya: 200000.0, Aktual: 200000.0, Selisih: 0.0)','2026-12-06 20:27:02'),(118,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 20:28:25'),(119,1,'owner','REOPEN_SESSION','session',10,'Owner membuka kembali sesi #10. Alasan: ketekan','2026-12-06 20:28:39'),(120,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 20:39:30'),(121,2,'kasir','CLOSE_SESSION','session',10,'Menutup sesi #10 (Seharusnya: 1540000.0, Aktual: 1540000.0, Selisih: 0.0)','2026-12-06 20:39:37'),(122,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 20:42:23'),(123,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 20:55:54'),(124,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 21:22:56');
/*!40000 ALTER TABLE `activity_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expense_categories`
--

DROP TABLE IF EXISTS `expense_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `expense_categories` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expense_categories`
--

LOCK TABLES `expense_categories` WRITE;
/*!40000 ALTER TABLE `expense_categories` DISABLE KEYS */;
INSERT INTO `expense_categories` VALUES (1,'Bahan Baku'),(2,'Kemasan'),(4,'Lainnya'),(3,'Operasional');
/*!40000 ALTER TABLE `expense_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses`
--

DROP TABLE IF EXISTS `expenses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `expenses` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `session_id` int(11) DEFAULT NULL,
  `category_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `title` varchar(150) NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `payment_method` enum('tunai','transfer') NOT NULL DEFAULT 'tunai',
  `receipt_image_url` text DEFAULT NULL,
  `expense_date` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `session_id` (`session_id`),
  KEY `category_id` (`category_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `expenses_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `operational_sessions` (`id`) ON DELETE SET NULL,
  CONSTRAINT `expenses_ibfk_2` FOREIGN KEY (`category_id`) REFERENCES `expense_categories` (`id`),
  CONSTRAINT `expenses_ibfk_3` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses`
--

LOCK TABLES `expenses` WRITE;
/*!40000 ALTER TABLE `expenses` DISABLE KEYS */;
/*!40000 ALTER TABLE `expenses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `financial_accounts`
--

DROP TABLE IF EXISTS `financial_accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `financial_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `account_type` enum('tunai','transfer') NOT NULL,
  `account_name` varchar(80) NOT NULL,
  `current_balance` decimal(14,2) NOT NULL DEFAULT 0.00,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `account_type` (`account_type`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `financial_accounts`
--

LOCK TABLES `financial_accounts` WRITE;
/*!40000 ALTER TABLE `financial_accounts` DISABLE KEYS */;
INSERT INTO `financial_accounts` VALUES (1,'tunai','Kas Tunai Toko',3255000.00,'2026-12-06 10:24:12'),(2,'transfer','Rekening Bank & QRIS',5140000.00,'2026-12-05 14:17:01');
/*!40000 ALTER TABLE `financial_accounts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `financial_movements`
--

DROP TABLE IF EXISTS `financial_movements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `financial_movements` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `account_id` int(11) NOT NULL,
  `movement_type` enum('in','out','transfer_in','transfer_out') NOT NULL,
  `source_type` enum('opening_balance','sale','expense','manual','internal_transfer') NOT NULL,
  `reference_id` int(11) DEFAULT NULL,
  `amount` decimal(14,2) NOT NULL,
  `description` varchar(255) NOT NULL,
  `created_by` int(11) NOT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `account_id` (`account_id`),
  KEY `created_by` (`created_by`),
  CONSTRAINT `financial_movements_ibfk_1` FOREIGN KEY (`account_id`) REFERENCES `financial_accounts` (`id`),
  CONSTRAINT `financial_movements_ibfk_2` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `financial_movements`
--

LOCK TABLES `financial_movements` WRITE;
/*!40000 ALTER TABLE `financial_movements` DISABLE KEYS */;
INSERT INTO `financial_movements` VALUES (1,1,'in','sale',1,8000.00,'Penjualan POS ORD-194818',2,'2026-12-05 19:48:18'),(2,1,'in','sale',2,8000.00,'Penjualan POS ORD-194836',2,'2026-12-05 19:48:36'),(3,2,'in','sale',3,461000.00,'Penjualan POS ORD-195201',2,'2026-12-05 19:52:01'),(4,1,'in','sale',4,48000.00,'Penjualan POS ORD-211640',2,'2026-12-05 21:16:41'),(5,2,'in','sale',5,185000.00,'Penjualan POS ORD-211648',2,'2026-12-05 21:16:49'),(6,1,'in','sale',6,83000.00,'Penjualan POS ORD-211655',2,'2026-12-05 21:16:55'),(7,2,'in','sale',7,244000.00,'Penjualan POS ORD-211701',2,'2026-12-05 21:17:01'),(8,1,'in','sale',8,107000.00,'Penjualan POS ORD-163928',2,'2026-12-06 16:39:28'),(9,1,'in','sale',9,453000.00,'Penjualan POS ORD-163933',2,'2026-12-06 16:39:33'),(10,1,'in','sale',10,780000.00,'Penjualan POS ORD-163938',2,'2026-12-06 16:39:38'),(11,1,'in','sale',11,268000.00,'Penjualan POS ORD-172412',2,'2026-12-06 17:24:12');
/*!40000 ALTER TABLE `financial_movements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `operational_sessions`
--

DROP TABLE IF EXISTS `operational_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `operational_sessions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `session_date` date NOT NULL,
  `opened_by` int(11) NOT NULL,
  `opened_at` datetime NOT NULL,
  `opening_cash` decimal(12,2) NOT NULL DEFAULT 0.00,
  `closed_by` int(11) DEFAULT NULL,
  `closed_at` datetime DEFAULT NULL,
  `expected_cash` decimal(12,2) NOT NULL DEFAULT 0.00,
  `actual_cash` decimal(12,2) DEFAULT NULL,
  `cash_difference` decimal(12,2) DEFAULT NULL,
  `status` enum('open','closed','reopened') NOT NULL DEFAULT 'open',
  `reopen_reason` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `opened_by` (`opened_by`),
  KEY `closed_by` (`closed_by`),
  CONSTRAINT `operational_sessions_ibfk_1` FOREIGN KEY (`opened_by`) REFERENCES `users` (`id`),
  CONSTRAINT `operational_sessions_ibfk_2` FOREIGN KEY (`closed_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `operational_sessions`
--

LOCK TABLES `operational_sessions` WRITE;
/*!40000 ALTER TABLE `operational_sessions` DISABLE KEYS */;
INSERT INTO `operational_sessions` VALUES (1,'2026-12-05',2,'2026-12-05 19:46:38',211000.00,2,'2026-12-05 19:53:00',227000.00,200000.00,-27000.00,'closed',NULL),(6,'2026-12-05',2,'2026-12-05 21:16:23',200000.00,2,'2026-12-05 21:18:39',331000.00,180000.00,-151000.00,'closed',NULL),(7,'2026-12-05',2,'2026-12-05 21:25:27',200000.00,2,'2026-12-06 20:27:02',200000.00,200000.00,0.00,'closed','ter'),(8,'2026-12-05',2,'2026-12-05 21:29:21',200000.00,2,'2026-12-06 17:24:24',468000.00,468000.00,0.00,'closed','ngetes'),(9,'2026-12-06',2,'2026-12-05 21:46:48',200000.00,2,'2026-12-05 21:46:57',200000.00,200000.00,0.00,'closed',NULL),(10,'2026-12-06',2,'2026-12-06 16:39:20',200000.00,2,'2026-12-06 20:39:37',1540000.00,1540000.00,0.00,'closed','ketekan');
/*!40000 ALTER TABLE `operational_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_images`
--

DROP TABLE IF EXISTS `product_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `product_images` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `product_id` int(11) NOT NULL,
  `image_url` text DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT 1,
  `uploaded_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `product_images_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_images`
--

LOCK TABLES `product_images` WRITE;
/*!40000 ALTER TABLE `product_images` DISABLE KEYS */;
INSERT INTO `product_images` VALUES (1,8,'https://res.cloudinary.com/eco4aq1z/image/upload/v1796549372/ibu_cake/products/pakaupef78igsjgzlsrq.webp',1,'2026-12-06 09:29:31'),(2,7,'https://res.cloudinary.com/eco4aq1z/image/upload/v1796549381/ibu_cake/products/juzzddfjdzwhk2dumyrp.webp',1,'2026-12-06 09:29:40'),(3,6,'https://res.cloudinary.com/eco4aq1z/image/upload/v1796549388/ibu_cake/products/hnviu8djhimxxsrgx1vf.webp',1,'2026-12-06 09:29:47'),(4,5,'https://res.cloudinary.com/eco4aq1z/image/upload/v1796549395/ibu_cake/products/gcz11f6cb9gbyllgurpz.jpg',1,'2026-12-06 09:29:54'),(5,4,'https://res.cloudinary.com/eco4aq1z/image/upload/v1796549404/ibu_cake/products/zzcmtbfngm632xrctjmb.webp',1,'2026-12-06 09:30:03'),(6,3,'https://res.cloudinary.com/eco4aq1z/image/upload/v1796549412/ibu_cake/products/dmmimdvlfzzlcwezxbji.webp',1,'2026-12-06 09:30:11'),(7,2,'https://res.cloudinary.com/eco4aq1z/image/upload/v1796549420/ibu_cake/products/awecwg5iftut0e3vbobi.webp',1,'2026-12-06 09:30:19'),(8,1,'https://res.cloudinary.com/eco4aq1z/image/upload/v1796549426/ibu_cake/products/x4vkq7apokgq8dmj4an7.webp',1,'2026-12-06 09:30:25');
/*!40000 ALTER TABLE `product_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `products` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `price` decimal(12,2) NOT NULL DEFAULT 0.00,
  `stock` int(11) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_by` int(11) DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `image_url` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `created_by` (`created_by`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,'Cake Ulang Tahun',185000.00,7,1,1,'2026-12-06 10:24:12','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549426/ibu_cake/products/x4vkq7apokgq8dmj4an7.webp'),(2,'Donat Kampung',8000.00,37,1,1,'2026-12-06 10:24:12','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549420/ibu_cake/products/awecwg5iftut0e3vbobi.webp'),(3,'Kue Kering Nastar',75000.00,16,1,1,'2026-12-06 10:24:12','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549412/ibu_cake/products/dmmimdvlfzzlcwezxbji.webp'),(4,'Dessert Box Belgian',35000.00,16,1,1,'2026-12-06 09:39:28','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549404/ibu_cake/products/zzcmtbfngm632xrctjmb.webp'),(5,'Roti Sobek Keju',22000.00,24,1,1,'2026-12-06 09:29:54','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549395/ibu_cake/products/gcz11f6cb9gbyllgurpz.jpg'),(6,'Bolu Marmer Jadul',120000.00,13,1,1,'2026-12-06 09:39:38','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549388/ibu_cake/products/hnviu8djhimxxsrgx1vf.webp'),(7,'Lapis Legit Spesial',220000.00,6,1,1,'2026-12-06 09:39:38','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549381/ibu_cake/products/juzzddfjdzwhk2dumyrp.webp'),(8,'Sus Vla Vanilla',24000.00,24,1,1,'2026-12-06 09:39:28','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549372/ibu_cake/products/pakaupef78igsjgzlsrq.webp');
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stock_movements`
--

DROP TABLE IF EXISTS `stock_movements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `stock_movements` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `product_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `movement_type` enum('initial','restock','adjustment','sale') NOT NULL,
  `quantity_change` int(11) NOT NULL,
  `stock_before` int(11) NOT NULL,
  `stock_after` int(11) NOT NULL,
  `note` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `product_id` (`product_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `stock_movements_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`),
  CONSTRAINT `stock_movements_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock_movements`
--

LOCK TABLES `stock_movements` WRITE;
/*!40000 ALTER TABLE `stock_movements` DISABLE KEYS */;
INSERT INTO `stock_movements` VALUES (1,2,2,'sale',-1,45,44,'Penjualan ORD-194818','2026-12-05 19:48:18'),(2,2,2,'sale',-1,44,43,'Penjualan ORD-194836','2026-12-05 19:48:36'),(3,3,2,'sale',-1,20,19,'Penjualan ORD-195201','2026-12-05 19:52:01'),(4,2,2,'sale',-2,43,41,'Penjualan ORD-195201','2026-12-05 19:52:01'),(5,1,2,'sale',-2,12,10,'Penjualan ORD-195201','2026-12-05 19:52:01'),(6,8,2,'sale',-2,30,28,'Penjualan ORD-211640','2026-12-05 21:16:41'),(7,5,2,'sale',-1,25,24,'Penjualan ORD-211648','2026-12-05 21:16:48'),(8,4,2,'sale',-1,18,17,'Penjualan ORD-211648','2026-12-05 21:16:49'),(9,6,2,'sale',-1,15,14,'Penjualan ORD-211648','2026-12-05 21:16:49'),(10,2,2,'sale',-1,41,40,'Penjualan ORD-211648','2026-12-05 21:16:49'),(11,2,2,'sale',-1,40,39,'Penjualan ORD-211655','2026-12-05 21:16:55'),(12,3,2,'sale',-1,19,18,'Penjualan ORD-211655','2026-12-05 21:16:55'),(13,8,2,'sale',-1,28,27,'Penjualan ORD-211701','2026-12-05 21:17:01'),(14,7,2,'sale',-1,10,9,'Penjualan ORD-211701','2026-12-05 21:17:01'),(15,8,2,'sale',-3,27,24,'Penjualan ORD-163928','2026-12-06 16:39:28'),(16,4,2,'sale',-1,17,16,'Penjualan ORD-163928','2026-12-06 16:39:28'),(17,3,2,'sale',-1,18,17,'Penjualan ORD-163933','2026-12-06 16:39:33'),(18,2,2,'sale',-1,39,38,'Penjualan ORD-163933','2026-12-06 16:39:33'),(19,1,2,'sale',-2,10,8,'Penjualan ORD-163933','2026-12-06 16:39:33'),(20,6,2,'sale',-1,14,13,'Penjualan ORD-163938','2026-12-06 16:39:38'),(21,7,2,'sale',-3,9,6,'Penjualan ORD-163938','2026-12-06 16:39:38'),(22,2,2,'sale',-1,38,37,'Penjualan ORD-172412','2026-12-06 17:24:12'),(23,3,2,'sale',-1,17,16,'Penjualan ORD-172412','2026-12-06 17:24:12'),(24,1,2,'sale',-1,8,7,'Penjualan ORD-172412','2026-12-06 17:24:12');
/*!40000 ALTER TABLE `stock_movements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `transaction_details`
--

DROP TABLE IF EXISTS `transaction_details`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `transaction_details` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `transaction_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `product_name_snapshot` varchar(120) NOT NULL,
  `unit_price` decimal(12,2) NOT NULL,
  `quantity` int(11) NOT NULL,
  `subtotal` decimal(12,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `transaction_id` (`transaction_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `transaction_details_ibfk_1` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `transaction_details_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `transaction_details`
--

LOCK TABLES `transaction_details` WRITE;
/*!40000 ALTER TABLE `transaction_details` DISABLE KEYS */;
INSERT INTO `transaction_details` VALUES (1,1,2,'Donat Kampung',8000.00,1,8000.00),(2,2,2,'Donat Kampung',8000.00,1,8000.00),(3,3,3,'Kue Kering Nastar',75000.00,1,75000.00),(4,3,2,'Donat Kampung',8000.00,2,16000.00),(5,3,1,'Cake Ulang Tahun',185000.00,2,370000.00),(6,4,8,'Sus Vla Vanilla',24000.00,2,48000.00),(7,5,5,'Roti Sobek Keju',22000.00,1,22000.00),(8,5,4,'Dessert Box Belgian',35000.00,1,35000.00),(9,5,6,'Bolu Marmer Jadul',120000.00,1,120000.00),(10,5,2,'Donat Kampung',8000.00,1,8000.00),(11,6,2,'Donat Kampung',8000.00,1,8000.00),(12,6,3,'Kue Kering Nastar',75000.00,1,75000.00),(13,7,8,'Sus Vla Vanilla',24000.00,1,24000.00),(14,7,7,'Lapis Legit Spesial',220000.00,1,220000.00),(15,8,8,'Sus Vla Vanilla',24000.00,3,72000.00),(16,8,4,'Dessert Box Belgian',35000.00,1,35000.00),(17,9,3,'Kue Kering Nastar',75000.00,1,75000.00),(18,9,2,'Donat Kampung',8000.00,1,8000.00),(19,9,1,'Cake Ulang Tahun',185000.00,2,370000.00),(20,10,6,'Bolu Marmer Jadul',120000.00,1,120000.00),(21,10,7,'Lapis Legit Spesial',220000.00,3,660000.00),(22,11,2,'Donat Kampung',8000.00,1,8000.00),(23,11,3,'Kue Kering Nastar',75000.00,1,75000.00),(24,11,1,'Cake Ulang Tahun',185000.00,1,185000.00);
/*!40000 ALTER TABLE `transaction_details` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `transactions`
--

DROP TABLE IF EXISTS `transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `transactions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `invoice_number` varchar(50) NOT NULL,
  `session_id` int(11) NOT NULL,
  `cashier_id` int(11) NOT NULL,
  `subtotal` decimal(12,2) NOT NULL,
  `total_amount` decimal(12,2) NOT NULL,
  `payment_method` enum('tunai','qris_transfer') NOT NULL,
  `cash_received` decimal(12,2) NOT NULL DEFAULT 0.00,
  `change_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status` enum('completed','cancelled') NOT NULL DEFAULT 'completed',
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `invoice_number` (`invoice_number`),
  KEY `session_id` (`session_id`),
  KEY `cashier_id` (`cashier_id`),
  CONSTRAINT `transactions_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `operational_sessions` (`id`),
  CONSTRAINT `transactions_ibfk_2` FOREIGN KEY (`cashier_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `transactions`
--

LOCK TABLES `transactions` WRITE;
/*!40000 ALTER TABLE `transactions` DISABLE KEYS */;
INSERT INTO `transactions` VALUES (1,'ORD-194818',1,2,8000.00,8000.00,'tunai',8000.00,0.00,'completed','2026-12-05 19:48:18'),(2,'ORD-194836',1,2,8000.00,8000.00,'tunai',8000.00,0.00,'completed','2026-12-05 19:48:36'),(3,'ORD-195201',1,2,461000.00,461000.00,'qris_transfer',461000.00,0.00,'completed','2026-12-05 19:52:01'),(4,'ORD-211640',6,2,48000.00,48000.00,'tunai',48000.00,0.00,'completed','2026-12-05 21:16:41'),(5,'ORD-211648',6,2,185000.00,185000.00,'qris_transfer',185000.00,0.00,'completed','2026-12-05 21:16:48'),(6,'ORD-211655',6,2,83000.00,83000.00,'tunai',83000.00,0.00,'completed','2026-12-05 21:16:55'),(7,'ORD-211701',6,2,244000.00,244000.00,'qris_transfer',244000.00,0.00,'completed','2026-12-05 21:17:01'),(8,'ORD-163928',10,2,107000.00,107000.00,'tunai',107000.00,0.00,'completed','2026-12-06 16:39:28'),(9,'ORD-163933',10,2,453000.00,453000.00,'tunai',453000.00,0.00,'completed','2026-12-06 16:39:33'),(10,'ORD-163938',10,2,780000.00,780000.00,'tunai',780000.00,0.00,'completed','2026-12-06 16:39:38'),(11,'ORD-172412',8,2,268000.00,268000.00,'tunai',268000.00,0.00,'completed','2026-12-06 17:24:12');
/*!40000 ALTER TABLE `transactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `staff_code` varchar(30) NOT NULL,
  `name` varchar(100) NOT NULL,
  `pin_hash` varchar(255) NOT NULL,
  `role` enum('kasir','owner') NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `staff_code` (`staff_code`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'OWNER-01','Ibu Rina','8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92','owner',1,'2026-12-05 12:07:32'),(2,'KASIR-01','Kasir Counter','8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92','kasir',1,'2026-12-05 12:07:32');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-06 21:27:01
