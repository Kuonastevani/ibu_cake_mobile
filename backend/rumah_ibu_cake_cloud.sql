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
) ENGINE=InnoDB AUTO_INCREMENT=185 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `activity_logs`
--

LOCK TABLES `activity_logs` WRITE;
/*!40000 ALTER TABLE `activity_logs` DISABLE KEYS */;
INSERT INTO `activity_logs` VALUES (1,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 19:46:00'),(2,2,'kasir','OPEN_SESSION','session',1,'Membuka sesi operasional dengan saldo awal Rp 211000','2026-12-05 19:46:38'),(3,2,'kasir','CLOSE_SESSION','session',1,'Menutup sesi #1 (Seharusnya: 227000.0, Aktual: 200000.0, Selisih: -27000.0)','2026-12-05 19:53:00'),(4,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 19:59:46'),(5,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:05:32'),(6,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:13:01'),(7,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:13:54'),(8,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:14:41'),(9,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:15:25'),(10,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:20:38'),(11,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:21:03'),(12,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:31:23'),(13,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:31:36'),(14,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:32:39'),(15,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:33:59'),(16,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:38:33'),(17,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:41:30'),(18,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 20:41:53'),(19,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:42:14'),(20,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:47:36'),(21,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 20:57:43'),(22,2,'kasir','OPEN_SESSION','session',6,'Membuka sesi operasional dengan saldo awal Rp 200000','2026-12-05 21:16:23'),(23,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 21:17:21'),(24,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 21:18:24'),(25,2,'kasir','CLOSE_SESSION','session',6,'Menutup sesi #6 (Seharusnya: 331000.0, Aktual: 180000.0, Selisih: -151000.0)','2026-12-05 21:18:39'),(26,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 21:19:15'),(27,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 21:20:13'),(28,2,'kasir','OPEN_SESSION','session',7,'Membuka sesi operasional dengan saldo awal Rp 200000','2026-12-05 21:25:27'),(29,2,'kasir','CLOSE_SESSION','session',7,'Menutup sesi #7 (Seharusnya: 200000.0, Aktual: 20000.0, Selisih: -180000.0)','2026-12-05 21:25:37'),(30,2,'kasir','OPEN_SESSION','session',8,'Membuka sesi operasional dengan saldo awal Rp 200000','2026-12-05 21:29:21'),(31,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 21:29:57'),(32,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 21:46:27'),(33,2,'kasir','CLOSE_SESSION','session',8,'Menutup sesi #8 (Seharusnya: 200000.0, Aktual: 200000.0, Selisih: 0.0)','2026-12-05 21:46:42'),(34,2,'kasir','OPEN_SESSION','session',9,'Membuka sesi tanggal 2026-12-06 dengan saldo awal Rp 200000','2026-12-05 21:46:48'),(35,2,'kasir','CLOSE_SESSION','session',9,'Menutup sesi #9 (Seharusnya: 200000.0, Aktual: 200000.0, Selisih: 0.0)','2026-12-05 21:46:57'),(36,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 21:47:49'),(37,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 21:51:08'),(38,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 21:51:25'),(39,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 21:51:58'),(40,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-05 21:52:35'),(41,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-05 21:52:52'),(42,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 15:19:40'),(43,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:01:34'),(44,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:02:27'),(45,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:19:18'),(46,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:20:12'),(47,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:22:28'),(48,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:29:00'),(49,2,'kasir','UPDATE_PRODUCT','product',8,'Memperbarui produk \"Sus Vla Vanilla\" (Harga: 24000.0, Stok: 27)','2026-12-06 16:29:31'),(50,2,'kasir','UPDATE_PRODUCT','product',7,'Memperbarui produk \"Lapis Legit Spesial\" (Harga: 220000.0, Stok: 9)','2026-12-06 16:29:40'),(51,2,'kasir','UPDATE_PRODUCT','product',6,'Memperbarui produk \"Bolu Marmer Jadul\" (Harga: 120000.0, Stok: 14)','2026-12-06 16:29:47'),(52,2,'kasir','UPDATE_PRODUCT','product',5,'Memperbarui produk \"Roti Sobek Keju\" (Harga: 22000.0, Stok: 24)','2026-12-06 16:29:54'),(53,2,'kasir','UPDATE_PRODUCT','product',4,'Memperbarui produk \"Dessert Box Belgian\" (Harga: 35000.0, Stok: 17)','2026-12-06 16:30:03'),(54,2,'kasir','UPDATE_PRODUCT','product',3,'Memperbarui produk \"Kue Kering Nastar\" (Harga: 75000.0, Stok: 18)','2026-12-06 16:30:11'),(55,2,'kasir','UPDATE_PRODUCT','product',2,'Memperbarui produk \"Donat Kampung\" (Harga: 8000.0, Stok: 39)','2026-12-06 16:30:19'),(56,2,'kasir','UPDATE_PRODUCT','product',1,'Memperbarui produk \"Cake Ulang Tahun\" (Harga: 185000.0, Stok: 10)','2026-12-06 16:30:25'),(57,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:30:34'),(58,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:30:48'),(59,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:36:14'),(60,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:37:59'),(61,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:39:17'),(62,2,'kasir','OPEN_SESSION','session',10,'Membuka sesi tanggal 2026-12-06 dengan saldo awal Rp 200000','2026-12-06 16:39:20'),(63,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:39:46'),(64,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:42:56'),(65,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:43:03'),(66,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:43:21'),(67,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:43:56'),(68,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:44:38'),(69,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:46:26'),(70,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:50:09'),(71,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:50:21'),(72,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:50:31'),(73,2,'kasir','CLOSE_SESSION','session',10,'Menutup sesi #10 (Seharusnya: 1540000.0, Aktual: 250000.0, Selisih: -1290000.0)','2026-12-06 16:50:42'),(74,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:51:07'),(75,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 16:51:36'),(76,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:52:08'),(77,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 16:53:56'),(78,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 17:03:02'),(79,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:03:15'),(80,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:04:38'),(81,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:05:08'),(82,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:05:29'),(83,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:11:06'),(84,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:13:37'),(85,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngtet','2026-12-06 17:14:04'),(86,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:09'),(87,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:09'),(88,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:09'),(89,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:10'),(90,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:10'),(91,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:10'),(92,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:10'),(93,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:10'),(94,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:10'),(95,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:11'),(96,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:11'),(97,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:11'),(98,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:11'),(99,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:11'),(100,1,'owner','REOPEN_SESSION','session',8,'Owner membuka kembali sesi #8. Alasan: ngetes','2026-12-06 17:14:11'),(101,1,'owner','REOPEN_SESSION','session',10,'Owner membuka kembali sesi #10. Alasan: test','2026-12-06 17:16:00'),(102,1,'owner','REOPEN_SESSION','session',10,'Owner membuka kembali sesi #10. Alasan: test','2026-12-06 17:16:01'),(103,1,'owner','REOPEN_SESSION','session',10,'Owner membuka kembali sesi #10. Alasan: test','2026-12-06 17:16:01'),(104,1,'owner','REOPEN_SESSION','session',10,'Owner membuka kembali sesi #10. Alasan: test','2026-12-06 17:16:01'),(105,1,'owner','REOPEN_SESSION','session',10,'Owner membuka kembali sesi #10. Alasan: test','2026-12-06 17:16:02'),(106,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 17:22:42'),(107,2,'kasir','CLOSE_SESSION','session',10,'Menutup sesi #10 (Seharusnya: 1540000.0, Aktual: 1540000.0, Selisih: 0.0)','2026-12-06 17:23:03'),(108,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:23:26'),(109,1,'owner','REOPEN_SESSION','session',7,'Owner membuka kembali sesi #7. Alasan: ter','2026-12-06 17:23:48'),(110,1,'owner','REOPEN_SESSION','session',7,'Owner membuka kembali sesi #7. Alasan: ter','2026-12-06 17:23:49'),(111,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 17:23:57'),(112,2,'kasir','CLOSE_SESSION','session',8,'Menutup sesi #8 (Seharusnya: 468000.0, Aktual: 468000.0, Selisih: 0.0)','2026-12-06 17:24:24'),(113,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 17:24:33'),(114,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 20:24:27'),(115,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 20:26:17'),(116,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 20:26:54'),(117,2,'kasir','CLOSE_SESSION','session',7,'Menutup sesi #7 (Seharusnya: 200000.0, Aktual: 200000.0, Selisih: 0.0)','2026-12-06 20:27:02'),(118,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 20:28:25'),(119,1,'owner','REOPEN_SESSION','session',10,'Owner membuka kembali sesi #10. Alasan: ketekan','2026-12-06 20:28:39'),(120,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 20:39:30'),(121,2,'kasir','CLOSE_SESSION','session',10,'Menutup sesi #10 (Seharusnya: 1540000.0, Aktual: 1540000.0, Selisih: 0.0)','2026-12-06 20:39:37'),(122,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 20:42:23'),(123,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 20:55:54'),(124,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 21:22:56'),(125,2,'kasir','LOGIN','auth',2,'Kasir Counter masuk ke sistem.','2026-12-06 22:12:36'),(126,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 22:30:43'),(127,2,'kasir','OPEN_SESSION','session',11,'Kasir Counter membuka sesi operasional 2026-11-29.','2026-11-29 08:00:00'),(128,2,'kasir','CREATE_SALE','transaction',12,'Transaksi INV-20261129-001 sebesar Rp 249000.','2026-11-29 11:47:00'),(129,2,'kasir','CREATE_SALE','transaction',13,'Transaksi INV-20261129-002 sebesar Rp 207000.','2026-11-29 13:24:00'),(130,2,'kasir','CREATE_SALE','transaction',14,'Transaksi INV-20261129-003 sebesar Rp 273000.','2026-11-29 15:30:00'),(131,2,'kasir','CREATE_SALE','transaction',15,'Transaksi INV-20261129-004 sebesar Rp 242000.','2026-11-29 17:50:00'),(132,2,'kasir','CREATE_SALE','transaction',16,'Transaksi INV-20261129-005 sebesar Rp 44000.','2026-11-29 20:39:00'),(133,2,'kasir','CLOSE_SESSION','session',11,'Kasir Counter menutup sesi harian 2026-11-29.','2026-11-29 21:00:00'),(134,2,'kasir','OPEN_SESSION','session',12,'Kasir Counter membuka sesi operasional 2026-11-30.','2026-11-30 08:00:00'),(135,2,'kasir','CREATE_SALE','transaction',17,'Transaksi INV-20261130-001 sebesar Rp 22000.','2026-11-30 11:44:00'),(136,2,'kasir','CREATE_SALE','transaction',18,'Transaksi INV-20261130-002 sebesar Rp 68000.','2026-11-30 13:22:00'),(137,2,'kasir','CREATE_SALE','transaction',19,'Transaksi INV-20261130-003 sebesar Rp 225000.','2026-11-30 15:52:00'),(138,2,'kasir','CREATE_SALE','transaction',20,'Transaksi INV-20261130-004 sebesar Rp 465000.','2026-11-30 17:10:00'),(139,2,'kasir','CREATE_SALE','transaction',21,'Transaksi INV-20261130-005 sebesar Rp 185000.','2026-11-30 20:21:00'),(140,2,'kasir','CLOSE_SESSION','session',12,'Kasir Counter menutup sesi harian 2026-11-30.','2026-11-30 21:00:00'),(141,2,'kasir','OPEN_SESSION','session',13,'Kasir Counter membuka sesi operasional 2026-12-01.','2026-12-01 08:00:00'),(142,2,'kasir','CREATE_SALE','transaction',22,'Transaksi INV-20261201-001 sebesar Rp 8000.','2026-12-01 10:43:00'),(143,2,'kasir','CREATE_SALE','transaction',23,'Transaksi INV-20261201-002 sebesar Rp 88000.','2026-12-01 11:45:00'),(144,2,'kasir','CREATE_SALE','transaction',24,'Transaksi INV-20261201-003 sebesar Rp 306000.','2026-12-01 13:34:00'),(145,2,'kasir','CREATE_SALE','transaction',25,'Transaksi INV-20261201-004 sebesar Rp 530000.','2026-12-01 14:42:00'),(146,2,'kasir','CREATE_SALE','transaction',26,'Transaksi INV-20261201-005 sebesar Rp 66000.','2026-12-01 15:48:00'),(147,2,'kasir','CREATE_SALE','transaction',27,'Transaksi INV-20261201-006 sebesar Rp 534000.','2026-12-01 17:37:00'),(148,2,'kasir','CREATE_SALE','transaction',28,'Transaksi INV-20261201-007 sebesar Rp 305000.','2026-12-01 18:33:00'),(149,2,'kasir','CREATE_SALE','transaction',29,'Transaksi INV-20261201-008 sebesar Rp 630000.','2026-12-01 20:17:00'),(150,2,'kasir','CLOSE_SESSION','session',13,'Kasir Counter menutup sesi harian 2026-12-01.','2026-12-01 21:00:00'),(151,2,'kasir','OPEN_SESSION','session',14,'Kasir Counter membuka sesi operasional 2026-12-02.','2026-12-02 08:00:00'),(152,2,'kasir','CREATE_SALE','transaction',30,'Transaksi INV-20261202-001 sebesar Rp 185000.','2026-12-02 10:20:00'),(153,2,'kasir','CREATE_SALE','transaction',31,'Transaksi INV-20261202-002 sebesar Rp 66000.','2026-12-02 11:29:00'),(154,2,'kasir','CREATE_SALE','transaction',32,'Transaksi INV-20261202-003 sebesar Rp 82000.','2026-12-02 13:42:00'),(155,2,'kasir','CREATE_SALE','transaction',33,'Transaksi INV-20261202-004 sebesar Rp 627000.','2026-12-02 14:11:00'),(156,2,'kasir','CREATE_SALE','transaction',34,'Transaksi INV-20261202-005 sebesar Rp 907000.','2026-12-02 15:36:00'),(157,2,'kasir','CREATE_SALE','transaction',35,'Transaksi INV-20261202-006 sebesar Rp 464000.','2026-12-02 17:54:00'),(158,2,'kasir','CREATE_SALE','transaction',36,'Transaksi INV-20261202-007 sebesar Rp 16000.','2026-12-02 18:19:00'),(159,2,'kasir','CREATE_SALE','transaction',37,'Transaksi INV-20261202-008 sebesar Rp 193000.','2026-12-02 20:13:00'),(160,2,'kasir','CLOSE_SESSION','session',14,'Kasir Counter menutup sesi harian 2026-12-02.','2026-12-02 21:00:00'),(161,2,'kasir','OPEN_SESSION','session',15,'Kasir Counter membuka sesi operasional 2026-12-03.','2026-12-03 08:00:00'),(162,2,'kasir','CREATE_SALE','transaction',38,'Transaksi INV-20261203-001 sebesar Rp 804000.','2026-12-03 11:30:00'),(163,2,'kasir','CREATE_SALE','transaction',39,'Transaksi INV-20261203-002 sebesar Rp 445000.','2026-12-03 13:22:00'),(164,2,'kasir','CREATE_SALE','transaction',40,'Transaksi INV-20261203-003 sebesar Rp 220000.','2026-12-03 15:12:00'),(165,2,'kasir','CREATE_SALE','transaction',41,'Transaksi INV-20261203-004 sebesar Rp 406000.','2026-12-03 17:50:00'),(166,2,'kasir','CREATE_SALE','transaction',42,'Transaksi INV-20261203-005 sebesar Rp 255000.','2026-12-03 20:15:00'),(167,2,'kasir','CLOSE_SESSION','session',15,'Kasir Counter menutup sesi harian 2026-12-03.','2026-12-03 21:00:00'),(168,2,'kasir','OPEN_SESSION','session',16,'Kasir Counter membuka sesi operasional 2026-12-04.','2026-12-04 08:00:00'),(169,2,'kasir','CREATE_SALE','transaction',43,'Transaksi INV-20261204-001 sebesar Rp 282000.','2026-12-04 10:12:00'),(170,2,'kasir','CREATE_SALE','transaction',44,'Transaksi INV-20261204-002 sebesar Rp 475000.','2026-12-04 12:50:00'),(171,2,'kasir','CREATE_SALE','transaction',45,'Transaksi INV-20261204-003 sebesar Rp 119000.','2026-12-04 14:43:00'),(172,2,'kasir','CREATE_SALE','transaction',46,'Transaksi INV-20261204-004 sebesar Rp 509000.','2026-12-04 16:44:00'),(173,2,'kasir','CREATE_SALE','transaction',47,'Transaksi INV-20261204-005 sebesar Rp 281000.','2026-12-04 18:25:00'),(174,2,'kasir','CREATE_SALE','transaction',48,'Transaksi INV-20261204-006 sebesar Rp 70000.','2026-12-04 20:33:00'),(175,2,'kasir','CLOSE_SESSION','session',16,'Kasir Counter menutup sesi harian 2026-12-04.','2026-12-04 21:00:00'),(176,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 22:44:00'),(177,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 22:53:27'),(178,1,'owner','UPDATE_USER','user',2,'Owner memperbarui profil akun KASIR-01 menjadi \"Kasir Counter\".','2026-12-06 22:53:35'),(179,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 23:00:19'),(180,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 23:12:58'),(181,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 23:31:54'),(182,1,'owner','UPDATE_USER','user',1,'Owner memperbarui profil akun OWNER-01 menjadi \"Ibu Rina\" beserta password barunya.','2026-12-06 23:37:16'),(183,1,'owner','LOGIN','auth',1,'Ibu Rina masuk ke sistem.','2026-12-06 23:37:42'),(184,1,'owner','UPDATE_USER','user',1,'Owner memperbarui profil akun OWNER-01 menjadi \"Ibu Rina\" beserta password barunya.','2026-12-06 23:38:07');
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
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses`
--

LOCK TABLES `expenses` WRITE;
/*!40000 ALTER TABLE `expenses` DISABLE KEYS */;
INSERT INTO `expenses` VALUES (1,11,1,2,'Beli Tepung Terigu & Mentega',79000.00,'tunai',NULL,'2026-11-29 14:30:00','2026-11-29 07:30:00'),(2,12,1,2,'Beli Dus Kue & Mika Kemasan',82000.00,'tunai',NULL,'2026-11-30 14:30:00','2026-11-30 07:30:00'),(3,13,1,2,'Beli Gula Halus & Cokelat Blok',107000.00,'tunai',NULL,'2026-12-01 14:30:00','2026-12-01 07:30:00'),(4,14,1,2,'Beli Telur Ayam 2 Papan',93000.00,'tunai',NULL,'2026-12-02 14:30:00','2026-12-02 07:30:00'),(5,15,1,2,'Beli Gas Elpiji 3kg & Listrik',55000.00,'tunai',NULL,'2026-12-03 14:30:00','2026-12-03 07:30:00'),(6,16,1,2,'Beli Keju Cheddar & Selai Nanas',83000.00,'tunai',NULL,'2026-12-04 14:30:00','2026-12-04 07:30:00');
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
INSERT INTO `financial_accounts` VALUES (1,'tunai','Kas Tunai Toko',4152000.00,'2026-12-06 15:40:54'),(2,'transfer','Rekening Bank & QRIS',8847000.00,'2026-12-06 15:40:54');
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
) ENGINE=InnoDB AUTO_INCREMENT=55 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `financial_movements`
--

LOCK TABLES `financial_movements` WRITE;
/*!40000 ALTER TABLE `financial_movements` DISABLE KEYS */;
INSERT INTO `financial_movements` VALUES (1,1,'in','sale',1,8000.00,'Penjualan POS ORD-194818',2,'2026-12-05 19:48:18'),(2,1,'in','sale',2,8000.00,'Penjualan POS ORD-194836',2,'2026-12-05 19:48:36'),(3,2,'in','sale',3,461000.00,'Penjualan POS ORD-195201',2,'2026-12-05 19:52:01'),(4,1,'in','sale',4,48000.00,'Penjualan POS ORD-211640',2,'2026-12-05 21:16:41'),(5,2,'in','sale',5,185000.00,'Penjualan POS ORD-211648',2,'2026-12-05 21:16:49'),(6,1,'in','sale',6,83000.00,'Penjualan POS ORD-211655',2,'2026-12-05 21:16:55'),(7,2,'in','sale',7,244000.00,'Penjualan POS ORD-211701',2,'2026-12-05 21:17:01'),(8,1,'in','sale',8,107000.00,'Penjualan POS ORD-163928',2,'2026-12-06 16:39:28'),(9,1,'in','sale',9,453000.00,'Penjualan POS ORD-163933',2,'2026-12-06 16:39:33'),(10,1,'in','sale',10,780000.00,'Penjualan POS ORD-163938',2,'2026-12-06 16:39:38'),(11,1,'in','sale',11,268000.00,'Penjualan POS ORD-172412',2,'2026-12-06 17:24:12'),(12,1,'in','sale',12,249000.00,'Penjualan INV-20261129-001',2,'2026-11-29 11:47:00'),(13,2,'in','sale',13,207000.00,'Penjualan INV-20261129-002',2,'2026-11-29 13:24:00'),(14,2,'in','sale',14,273000.00,'Penjualan INV-20261129-003',2,'2026-11-29 15:30:00'),(15,2,'in','sale',15,242000.00,'Penjualan INV-20261129-004',2,'2026-11-29 17:50:00'),(16,2,'in','sale',16,44000.00,'Penjualan INV-20261129-005',2,'2026-11-29 20:39:00'),(17,1,'out','expense',1,79000.00,'Beli Tepung Terigu & Mentega',2,'2026-11-29 14:30:00'),(18,2,'in','sale',17,22000.00,'Penjualan INV-20261130-001',2,'2026-11-30 11:44:00'),(19,1,'in','sale',18,68000.00,'Penjualan INV-20261130-002',2,'2026-11-30 13:22:00'),(20,2,'in','sale',19,225000.00,'Penjualan INV-20261130-003',2,'2026-11-30 15:52:00'),(21,2,'in','sale',20,465000.00,'Penjualan INV-20261130-004',2,'2026-11-30 17:10:00'),(22,2,'in','sale',21,185000.00,'Penjualan INV-20261130-005',2,'2026-11-30 20:21:00'),(23,1,'out','expense',2,82000.00,'Beli Dus Kue & Mika Kemasan',2,'2026-11-30 14:30:00'),(24,1,'in','sale',22,8000.00,'Penjualan INV-20261201-001',2,'2026-12-01 10:43:00'),(25,2,'in','sale',23,88000.00,'Penjualan INV-20261201-002',2,'2026-12-01 11:45:00'),(26,1,'in','sale',24,306000.00,'Penjualan INV-20261201-003',2,'2026-12-01 13:34:00'),(27,2,'in','sale',25,530000.00,'Penjualan INV-20261201-004',2,'2026-12-01 14:42:00'),(28,2,'in','sale',26,66000.00,'Penjualan INV-20261201-005',2,'2026-12-01 15:48:00'),(29,2,'in','sale',27,534000.00,'Penjualan INV-20261201-006',2,'2026-12-01 17:37:00'),(30,2,'in','sale',28,305000.00,'Penjualan INV-20261201-007',2,'2026-12-01 18:33:00'),(31,2,'in','sale',29,630000.00,'Penjualan INV-20261201-008',2,'2026-12-01 20:17:00'),(32,1,'out','expense',3,107000.00,'Beli Gula Halus & Cokelat Blok',2,'2026-12-01 14:30:00'),(33,2,'in','sale',30,185000.00,'Penjualan INV-20261202-001',2,'2026-12-02 10:20:00'),(34,1,'in','sale',31,66000.00,'Penjualan INV-20261202-002',2,'2026-12-02 11:29:00'),(35,2,'in','sale',32,82000.00,'Penjualan INV-20261202-003',2,'2026-12-02 13:42:00'),(36,1,'in','sale',33,627000.00,'Penjualan INV-20261202-004',2,'2026-12-02 14:11:00'),(37,2,'in','sale',34,907000.00,'Penjualan INV-20261202-005',2,'2026-12-02 15:36:00'),(38,2,'in','sale',35,464000.00,'Penjualan INV-20261202-006',2,'2026-12-02 17:54:00'),(39,1,'in','sale',36,16000.00,'Penjualan INV-20261202-007',2,'2026-12-02 18:19:00'),(40,1,'in','sale',37,193000.00,'Penjualan INV-20261202-008',2,'2026-12-02 20:13:00'),(41,1,'out','expense',4,93000.00,'Beli Telur Ayam 2 Papan',2,'2026-12-02 14:30:00'),(42,2,'in','sale',38,804000.00,'Penjualan INV-20261203-001',2,'2026-12-03 11:30:00'),(43,2,'in','sale',39,445000.00,'Penjualan INV-20261203-002',2,'2026-12-03 13:22:00'),(44,2,'in','sale',40,220000.00,'Penjualan INV-20261203-003',2,'2026-12-03 15:12:00'),(45,2,'in','sale',41,406000.00,'Penjualan INV-20261203-004',2,'2026-12-03 17:50:00'),(46,1,'in','sale',42,255000.00,'Penjualan INV-20261203-005',2,'2026-12-03 20:15:00'),(47,1,'out','expense',5,55000.00,'Beli Gas Elpiji 3kg & Listrik',2,'2026-12-03 14:30:00'),(48,1,'in','sale',43,282000.00,'Penjualan INV-20261204-001',2,'2026-12-04 10:12:00'),(49,1,'in','sale',44,475000.00,'Penjualan INV-20261204-002',2,'2026-12-04 12:50:00'),(50,2,'in','sale',45,119000.00,'Penjualan INV-20261204-003',2,'2026-12-04 14:43:00'),(51,2,'in','sale',46,509000.00,'Penjualan INV-20261204-004',2,'2026-12-04 16:44:00'),(52,1,'in','sale',47,281000.00,'Penjualan INV-20261204-005',2,'2026-12-04 18:25:00'),(53,1,'in','sale',48,70000.00,'Penjualan INV-20261204-006',2,'2026-12-04 20:33:00'),(54,1,'out','expense',6,83000.00,'Beli Keju Cheddar & Selai Nanas',2,'2026-12-04 14:30:00');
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
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `operational_sessions`
--

LOCK TABLES `operational_sessions` WRITE;
/*!40000 ALTER TABLE `operational_sessions` DISABLE KEYS */;
INSERT INTO `operational_sessions` VALUES (1,'2026-12-05',2,'2026-12-05 19:46:38',211000.00,2,'2026-12-05 19:53:00',227000.00,200000.00,-27000.00,'closed',NULL),(6,'2026-12-05',2,'2026-12-05 21:16:23',200000.00,2,'2026-12-05 21:18:39',331000.00,180000.00,-151000.00,'closed',NULL),(7,'2026-12-05',2,'2026-12-05 21:25:27',200000.00,2,'2026-12-06 20:27:02',200000.00,200000.00,0.00,'closed','ter'),(8,'2026-12-05',2,'2026-12-05 21:29:21',200000.00,2,'2026-12-06 17:24:24',468000.00,468000.00,0.00,'closed','ngetes'),(9,'2026-12-06',2,'2026-12-05 21:46:48',200000.00,2,'2026-12-05 21:46:57',200000.00,200000.00,0.00,'closed',NULL),(10,'2026-12-06',2,'2026-12-06 16:39:20',200000.00,2,'2026-12-06 20:39:37',1540000.00,1540000.00,0.00,'closed','ketekan'),(11,'2026-11-29',2,'2026-11-29 08:00:00',500000.00,2,'2026-11-29 21:00:00',670000.00,670000.00,0.00,'closed',NULL),(12,'2026-11-30',2,'2026-11-30 08:00:00',500000.00,2,'2026-11-30 21:00:00',486000.00,486000.00,0.00,'closed',NULL),(13,'2026-12-01',2,'2026-12-01 08:00:00',500000.00,2,'2026-12-01 21:00:00',707000.00,707000.00,0.00,'closed',NULL),(14,'2026-12-02',2,'2026-12-02 08:00:00',500000.00,2,'2026-12-02 21:00:00',1309000.00,1309000.00,0.00,'closed',NULL),(15,'2026-12-03',2,'2026-12-03 08:00:00',500000.00,2,'2026-12-03 21:00:00',700000.00,700000.00,0.00,'closed',NULL),(16,'2026-12-04',2,'2026-12-04 08:00:00',500000.00,2,'2026-12-04 21:00:00',1525000.00,1525000.00,0.00,'closed',NULL);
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
INSERT INTO `products` VALUES (1,'Cake Ulang Tahun',185000.00,2,1,1,'2026-12-06 15:40:54','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549426/ibu_cake/products/x4vkq7apokgq8dmj4an7.webp'),(2,'Donat Kampung',8000.00,43,1,1,'2026-12-06 15:40:54','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549420/ibu_cake/products/awecwg5iftut0e3vbobi.webp'),(3,'Kue Kering Nastar',75000.00,13,1,1,'2026-12-06 15:40:54','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549412/ibu_cake/products/dmmimdvlfzzlcwezxbji.webp'),(4,'Dessert Box Belgian',35000.00,28,1,1,'2026-12-06 15:40:54','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549404/ibu_cake/products/zzcmtbfngm632xrctjmb.webp'),(5,'Roti Sobek Keju',22000.00,15,1,1,'2026-12-06 15:40:54','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549395/ibu_cake/products/gcz11f6cb9gbyllgurpz.jpg'),(6,'Bolu Marmer Jadul',120000.00,17,1,1,'2026-12-06 15:40:54','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549388/ibu_cake/products/hnviu8djhimxxsrgx1vf.webp'),(7,'Lapis Legit Spesial',220000.00,15,1,1,'2026-12-06 15:40:54','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549381/ibu_cake/products/juzzddfjdzwhk2dumyrp.webp'),(8,'Sus Vla Vanilla',24000.00,10,1,1,'2026-12-06 15:40:54','https://res.cloudinary.com/eco4aq1z/image/upload/v1796549372/ibu_cake/products/pakaupef78igsjgzlsrq.webp');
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
) ENGINE=InnoDB AUTO_INCREMENT=109 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock_movements`
--

LOCK TABLES `stock_movements` WRITE;
/*!40000 ALTER TABLE `stock_movements` DISABLE KEYS */;
INSERT INTO `stock_movements` VALUES (1,2,2,'sale',-1,45,44,'Penjualan ORD-194818','2026-12-05 19:48:18'),(2,2,2,'sale',-1,44,43,'Penjualan ORD-194836','2026-12-05 19:48:36'),(3,3,2,'sale',-1,20,19,'Penjualan ORD-195201','2026-12-05 19:52:01'),(4,2,2,'sale',-2,43,41,'Penjualan ORD-195201','2026-12-05 19:52:01'),(5,1,2,'sale',-2,12,10,'Penjualan ORD-195201','2026-12-05 19:52:01'),(6,8,2,'sale',-2,30,28,'Penjualan ORD-211640','2026-12-05 21:16:41'),(7,5,2,'sale',-1,25,24,'Penjualan ORD-211648','2026-12-05 21:16:48'),(8,4,2,'sale',-1,18,17,'Penjualan ORD-211648','2026-12-05 21:16:49'),(9,6,2,'sale',-1,15,14,'Penjualan ORD-211648','2026-12-05 21:16:49'),(10,2,2,'sale',-1,41,40,'Penjualan ORD-211648','2026-12-05 21:16:49'),(11,2,2,'sale',-1,40,39,'Penjualan ORD-211655','2026-12-05 21:16:55'),(12,3,2,'sale',-1,19,18,'Penjualan ORD-211655','2026-12-05 21:16:55'),(13,8,2,'sale',-1,28,27,'Penjualan ORD-211701','2026-12-05 21:17:01'),(14,7,2,'sale',-1,10,9,'Penjualan ORD-211701','2026-12-05 21:17:01'),(15,8,2,'sale',-3,27,24,'Penjualan ORD-163928','2026-12-06 16:39:28'),(16,4,2,'sale',-1,17,16,'Penjualan ORD-163928','2026-12-06 16:39:28'),(17,3,2,'sale',-1,18,17,'Penjualan ORD-163933','2026-12-06 16:39:33'),(18,2,2,'sale',-1,39,38,'Penjualan ORD-163933','2026-12-06 16:39:33'),(19,1,2,'sale',-2,10,8,'Penjualan ORD-163933','2026-12-06 16:39:33'),(20,6,2,'sale',-1,14,13,'Penjualan ORD-163938','2026-12-06 16:39:38'),(21,7,2,'sale',-3,9,6,'Penjualan ORD-163938','2026-12-06 16:39:38'),(22,2,2,'sale',-1,38,37,'Penjualan ORD-172412','2026-12-06 17:24:12'),(23,3,2,'sale',-1,17,16,'Penjualan ORD-172412','2026-12-06 17:24:12'),(24,1,2,'sale',-1,8,7,'Penjualan ORD-172412','2026-12-06 17:24:12'),(25,1,1,'restock',13,7,20,'Produksi harian pagi','2026-11-29 07:45:00'),(26,2,1,'restock',14,37,51,'Produksi harian pagi','2026-11-29 07:45:00'),(27,1,2,'sale',-1,20,19,'Penjualan INV-20261129-001','2026-11-29 11:47:00'),(28,8,2,'sale',-2,24,22,'Penjualan INV-20261129-001','2026-11-29 11:47:00'),(29,2,2,'sale',-2,51,49,'Penjualan INV-20261129-001','2026-11-29 11:47:00'),(30,1,2,'sale',-1,19,18,'Penjualan INV-20261129-002','2026-11-29 13:24:00'),(31,5,2,'sale',-1,24,23,'Penjualan INV-20261129-002','2026-11-29 13:24:00'),(32,3,2,'sale',-3,16,13,'Penjualan INV-20261129-003','2026-11-29 15:30:00'),(33,8,2,'sale',-2,22,20,'Penjualan INV-20261129-003','2026-11-29 15:30:00'),(34,7,2,'sale',-1,6,5,'Penjualan INV-20261129-004','2026-11-29 17:50:00'),(35,5,2,'sale',-1,23,22,'Penjualan INV-20261129-004','2026-11-29 17:50:00'),(36,5,2,'sale',-2,22,20,'Penjualan INV-20261129-005','2026-11-29 20:39:00'),(37,2,1,'restock',12,49,61,'Produksi harian pagi','2026-11-30 07:45:00'),(38,3,1,'restock',13,13,26,'Produksi harian pagi','2026-11-30 07:45:00'),(39,5,2,'sale',-1,20,19,'Penjualan INV-20261130-001','2026-11-30 11:44:00'),(40,8,2,'sale',-1,20,19,'Penjualan INV-20261130-002','2026-11-30 13:22:00'),(41,5,2,'sale',-2,19,17,'Penjualan INV-20261130-002','2026-11-30 13:22:00'),(42,3,2,'sale',-3,26,23,'Penjualan INV-20261130-003','2026-11-30 15:52:00'),(43,6,2,'sale',-2,13,11,'Penjualan INV-20261130-004','2026-11-30 17:10:00'),(44,3,2,'sale',-3,23,20,'Penjualan INV-20261130-004','2026-11-30 17:10:00'),(45,1,2,'sale',-1,18,17,'Penjualan INV-20261130-005','2026-11-30 20:21:00'),(46,3,1,'restock',8,20,28,'Produksi harian pagi','2026-12-01 07:45:00'),(47,4,1,'restock',9,16,25,'Produksi harian pagi','2026-12-01 07:45:00'),(48,2,2,'sale',-1,61,60,'Penjualan INV-20261201-001','2026-12-01 10:43:00'),(49,2,2,'sale',-2,60,58,'Penjualan INV-20261201-002','2026-12-01 11:45:00'),(50,8,2,'sale',-3,19,16,'Penjualan INV-20261201-002','2026-12-01 11:45:00'),(51,5,2,'sale',-3,17,14,'Penjualan INV-20261201-003','2026-12-01 13:34:00'),(52,6,2,'sale',-2,11,9,'Penjualan INV-20261201-003','2026-12-01 13:34:00'),(53,4,2,'sale',-2,25,23,'Penjualan INV-20261201-004','2026-12-01 14:42:00'),(54,7,2,'sale',-1,5,4,'Penjualan INV-20261201-004','2026-12-01 14:42:00'),(55,6,2,'sale',-2,9,7,'Penjualan INV-20261201-004','2026-12-01 14:42:00'),(56,5,2,'sale',-3,14,11,'Penjualan INV-20261201-005','2026-12-01 15:48:00'),(57,2,2,'sale',-3,58,55,'Penjualan INV-20261201-006','2026-12-01 17:37:00'),(58,3,2,'sale',-2,28,26,'Penjualan INV-20261201-006','2026-12-01 17:37:00'),(59,6,2,'sale',-3,7,4,'Penjualan INV-20261201-006','2026-12-01 17:37:00'),(60,6,2,'sale',-1,4,3,'Penjualan INV-20261201-007','2026-12-01 18:33:00'),(61,1,2,'sale',-1,17,16,'Penjualan INV-20261201-007','2026-12-01 18:33:00'),(62,1,2,'sale',-3,16,13,'Penjualan INV-20261201-008','2026-12-01 20:17:00'),(63,3,2,'sale',-1,26,25,'Penjualan INV-20261201-008','2026-12-01 20:17:00'),(64,4,1,'restock',13,23,36,'Produksi harian pagi','2026-12-02 07:45:00'),(65,5,1,'restock',9,11,20,'Produksi harian pagi','2026-12-02 07:45:00'),(66,1,2,'sale',-1,13,12,'Penjualan INV-20261202-001','2026-12-02 10:20:00'),(67,5,2,'sale',-3,20,17,'Penjualan INV-20261202-002','2026-12-02 11:29:00'),(68,2,2,'sale',-2,55,53,'Penjualan INV-20261202-003','2026-12-02 13:42:00'),(69,5,2,'sale',-3,17,14,'Penjualan INV-20261202-003','2026-12-02 13:42:00'),(70,1,2,'sale',-3,12,9,'Penjualan INV-20261202-004','2026-12-02 14:11:00'),(71,8,2,'sale',-3,16,13,'Penjualan INV-20261202-004','2026-12-02 14:11:00'),(72,7,2,'sale',-3,4,2,'Penjualan INV-20261202-005','2026-12-02 15:36:00'),(73,5,2,'sale',-1,14,13,'Penjualan INV-20261202-005','2026-12-02 15:36:00'),(74,3,2,'sale',-3,25,22,'Penjualan INV-20261202-005','2026-12-02 15:36:00'),(75,7,2,'sale',-2,2,2,'Penjualan INV-20261202-006','2026-12-02 17:54:00'),(76,8,2,'sale',-1,13,12,'Penjualan INV-20261202-006','2026-12-02 17:54:00'),(77,2,2,'sale',-2,53,51,'Penjualan INV-20261202-007','2026-12-02 18:19:00'),(78,2,2,'sale',-1,51,50,'Penjualan INV-20261202-008','2026-12-02 20:13:00'),(79,1,2,'sale',-1,9,8,'Penjualan INV-20261202-008','2026-12-02 20:13:00'),(80,5,1,'restock',8,13,21,'Produksi harian pagi','2026-12-03 07:45:00'),(81,6,1,'restock',8,3,11,'Produksi harian pagi','2026-12-03 07:45:00'),(82,3,2,'sale',-3,22,19,'Penjualan INV-20261203-001','2026-12-03 11:30:00'),(83,2,2,'sale',-3,50,47,'Penjualan INV-20261203-001','2026-12-03 11:30:00'),(84,1,2,'sale',-3,8,5,'Penjualan INV-20261203-001','2026-12-03 11:30:00'),(85,1,2,'sale',-2,5,3,'Penjualan INV-20261203-002','2026-12-03 13:22:00'),(86,3,2,'sale',-1,19,18,'Penjualan INV-20261203-002','2026-12-03 13:22:00'),(87,7,2,'sale',-1,2,2,'Penjualan INV-20261203-003','2026-12-03 15:12:00'),(88,5,2,'sale',-1,21,20,'Penjualan INV-20261203-004','2026-12-03 17:50:00'),(89,6,2,'sale',-3,11,8,'Penjualan INV-20261203-004','2026-12-03 17:50:00'),(90,2,2,'sale',-3,47,44,'Penjualan INV-20261203-004','2026-12-03 17:50:00'),(91,1,2,'sale',-1,3,2,'Penjualan INV-20261203-005','2026-12-03 20:15:00'),(92,4,2,'sale',-2,36,34,'Penjualan INV-20261203-005','2026-12-03 20:15:00'),(93,6,1,'restock',12,8,20,'Produksi harian pagi','2026-12-04 07:45:00'),(94,7,1,'restock',15,2,17,'Produksi harian pagi','2026-12-04 07:45:00'),(95,1,2,'sale',-1,2,2,'Penjualan INV-20261204-001','2026-12-04 10:12:00'),(96,3,2,'sale',-1,18,17,'Penjualan INV-20261204-001','2026-12-04 10:12:00'),(97,5,2,'sale',-1,20,19,'Penjualan INV-20261204-001','2026-12-04 10:12:00'),(98,7,2,'sale',-2,17,15,'Penjualan INV-20261204-002','2026-12-04 12:50:00'),(99,4,2,'sale',-1,34,33,'Penjualan INV-20261204-002','2026-12-04 12:50:00'),(100,3,2,'sale',-1,17,16,'Penjualan INV-20261204-003','2026-12-04 14:43:00'),(101,5,2,'sale',-2,19,17,'Penjualan INV-20261204-003','2026-12-04 14:43:00'),(102,5,2,'sale',-2,17,15,'Penjualan INV-20261204-004','2026-12-04 16:44:00'),(103,6,2,'sale',-3,20,17,'Penjualan INV-20261204-004','2026-12-04 16:44:00'),(104,4,2,'sale',-3,33,30,'Penjualan INV-20261204-004','2026-12-04 16:44:00'),(105,8,2,'sale',-2,12,10,'Penjualan INV-20261204-005','2026-12-04 18:25:00'),(106,3,2,'sale',-3,16,13,'Penjualan INV-20261204-005','2026-12-04 18:25:00'),(107,2,2,'sale',-1,44,43,'Penjualan INV-20261204-005','2026-12-04 18:25:00'),(108,4,2,'sale',-2,30,28,'Penjualan INV-20261204-006','2026-12-04 20:33:00');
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
) ENGINE=InnoDB AUTO_INCREMENT=97 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `transaction_details`
--

LOCK TABLES `transaction_details` WRITE;
/*!40000 ALTER TABLE `transaction_details` DISABLE KEYS */;
INSERT INTO `transaction_details` VALUES (1,1,2,'Donat Kampung',8000.00,1,8000.00),(2,2,2,'Donat Kampung',8000.00,1,8000.00),(3,3,3,'Kue Kering Nastar',75000.00,1,75000.00),(4,3,2,'Donat Kampung',8000.00,2,16000.00),(5,3,1,'Cake Ulang Tahun',185000.00,2,370000.00),(6,4,8,'Sus Vla Vanilla',24000.00,2,48000.00),(7,5,5,'Roti Sobek Keju',22000.00,1,22000.00),(8,5,4,'Dessert Box Belgian',35000.00,1,35000.00),(9,5,6,'Bolu Marmer Jadul',120000.00,1,120000.00),(10,5,2,'Donat Kampung',8000.00,1,8000.00),(11,6,2,'Donat Kampung',8000.00,1,8000.00),(12,6,3,'Kue Kering Nastar',75000.00,1,75000.00),(13,7,8,'Sus Vla Vanilla',24000.00,1,24000.00),(14,7,7,'Lapis Legit Spesial',220000.00,1,220000.00),(15,8,8,'Sus Vla Vanilla',24000.00,3,72000.00),(16,8,4,'Dessert Box Belgian',35000.00,1,35000.00),(17,9,3,'Kue Kering Nastar',75000.00,1,75000.00),(18,9,2,'Donat Kampung',8000.00,1,8000.00),(19,9,1,'Cake Ulang Tahun',185000.00,2,370000.00),(20,10,6,'Bolu Marmer Jadul',120000.00,1,120000.00),(21,10,7,'Lapis Legit Spesial',220000.00,3,660000.00),(22,11,2,'Donat Kampung',8000.00,1,8000.00),(23,11,3,'Kue Kering Nastar',75000.00,1,75000.00),(24,11,1,'Cake Ulang Tahun',185000.00,1,185000.00),(25,12,1,'Cake Ulang Tahun',185000.00,1,185000.00),(26,12,8,'Sus Vla Vanilla',24000.00,2,48000.00),(27,12,2,'Donat Kampung',8000.00,2,16000.00),(28,13,1,'Cake Ulang Tahun',185000.00,1,185000.00),(29,13,5,'Roti Sobek Keju',22000.00,1,22000.00),(30,14,3,'Kue Kering Nastar',75000.00,3,225000.00),(31,14,8,'Sus Vla Vanilla',24000.00,2,48000.00),(32,15,7,'Lapis Legit Spesial',220000.00,1,220000.00),(33,15,5,'Roti Sobek Keju',22000.00,1,22000.00),(34,16,5,'Roti Sobek Keju',22000.00,2,44000.00),(35,17,5,'Roti Sobek Keju',22000.00,1,22000.00),(36,18,8,'Sus Vla Vanilla',24000.00,1,24000.00),(37,18,5,'Roti Sobek Keju',22000.00,2,44000.00),(38,19,3,'Kue Kering Nastar',75000.00,3,225000.00),(39,20,6,'Bolu Marmer Jadul',120000.00,2,240000.00),(40,20,3,'Kue Kering Nastar',75000.00,3,225000.00),(41,21,1,'Cake Ulang Tahun',185000.00,1,185000.00),(42,22,2,'Donat Kampung',8000.00,1,8000.00),(43,23,2,'Donat Kampung',8000.00,2,16000.00),(44,23,8,'Sus Vla Vanilla',24000.00,3,72000.00),(45,24,5,'Roti Sobek Keju',22000.00,3,66000.00),(46,24,6,'Bolu Marmer Jadul',120000.00,2,240000.00),(47,25,4,'Dessert Box Belgian',35000.00,2,70000.00),(48,25,7,'Lapis Legit Spesial',220000.00,1,220000.00),(49,25,6,'Bolu Marmer Jadul',120000.00,2,240000.00),(50,26,5,'Roti Sobek Keju',22000.00,3,66000.00),(51,27,2,'Donat Kampung',8000.00,3,24000.00),(52,27,3,'Kue Kering Nastar',75000.00,2,150000.00),(53,27,6,'Bolu Marmer Jadul',120000.00,3,360000.00),(54,28,6,'Bolu Marmer Jadul',120000.00,1,120000.00),(55,28,1,'Cake Ulang Tahun',185000.00,1,185000.00),(56,29,1,'Cake Ulang Tahun',185000.00,3,555000.00),(57,29,3,'Kue Kering Nastar',75000.00,1,75000.00),(58,30,1,'Cake Ulang Tahun',185000.00,1,185000.00),(59,31,5,'Roti Sobek Keju',22000.00,3,66000.00),(60,32,2,'Donat Kampung',8000.00,2,16000.00),(61,32,5,'Roti Sobek Keju',22000.00,3,66000.00),(62,33,1,'Cake Ulang Tahun',185000.00,3,555000.00),(63,33,8,'Sus Vla Vanilla',24000.00,3,72000.00),(64,34,7,'Lapis Legit Spesial',220000.00,3,660000.00),(65,34,5,'Roti Sobek Keju',22000.00,1,22000.00),(66,34,3,'Kue Kering Nastar',75000.00,3,225000.00),(67,35,7,'Lapis Legit Spesial',220000.00,2,440000.00),(68,35,8,'Sus Vla Vanilla',24000.00,1,24000.00),(69,36,2,'Donat Kampung',8000.00,2,16000.00),(70,37,2,'Donat Kampung',8000.00,1,8000.00),(71,37,1,'Cake Ulang Tahun',185000.00,1,185000.00),(72,38,3,'Kue Kering Nastar',75000.00,3,225000.00),(73,38,2,'Donat Kampung',8000.00,3,24000.00),(74,38,1,'Cake Ulang Tahun',185000.00,3,555000.00),(75,39,1,'Cake Ulang Tahun',185000.00,2,370000.00),(76,39,3,'Kue Kering Nastar',75000.00,1,75000.00),(77,40,7,'Lapis Legit Spesial',220000.00,1,220000.00),(78,41,5,'Roti Sobek Keju',22000.00,1,22000.00),(79,41,6,'Bolu Marmer Jadul',120000.00,3,360000.00),(80,41,2,'Donat Kampung',8000.00,3,24000.00),(81,42,1,'Cake Ulang Tahun',185000.00,1,185000.00),(82,42,4,'Dessert Box Belgian',35000.00,2,70000.00),(83,43,1,'Cake Ulang Tahun',185000.00,1,185000.00),(84,43,3,'Kue Kering Nastar',75000.00,1,75000.00),(85,43,5,'Roti Sobek Keju',22000.00,1,22000.00),(86,44,7,'Lapis Legit Spesial',220000.00,2,440000.00),(87,44,4,'Dessert Box Belgian',35000.00,1,35000.00),(88,45,3,'Kue Kering Nastar',75000.00,1,75000.00),(89,45,5,'Roti Sobek Keju',22000.00,2,44000.00),(90,46,5,'Roti Sobek Keju',22000.00,2,44000.00),(91,46,6,'Bolu Marmer Jadul',120000.00,3,360000.00),(92,46,4,'Dessert Box Belgian',35000.00,3,105000.00),(93,47,8,'Sus Vla Vanilla',24000.00,2,48000.00),(94,47,3,'Kue Kering Nastar',75000.00,3,225000.00),(95,47,2,'Donat Kampung',8000.00,1,8000.00),(96,48,4,'Dessert Box Belgian',35000.00,2,70000.00);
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
) ENGINE=InnoDB AUTO_INCREMENT=49 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `transactions`
--

LOCK TABLES `transactions` WRITE;
/*!40000 ALTER TABLE `transactions` DISABLE KEYS */;
INSERT INTO `transactions` VALUES (1,'ORD-194818',1,2,8000.00,8000.00,'tunai',8000.00,0.00,'completed','2026-12-05 19:48:18'),(2,'ORD-194836',1,2,8000.00,8000.00,'tunai',8000.00,0.00,'completed','2026-12-05 19:48:36'),(3,'ORD-195201',1,2,461000.00,461000.00,'qris_transfer',461000.00,0.00,'completed','2026-12-05 19:52:01'),(4,'ORD-211640',6,2,48000.00,48000.00,'tunai',48000.00,0.00,'completed','2026-12-05 21:16:41'),(5,'ORD-211648',6,2,185000.00,185000.00,'qris_transfer',185000.00,0.00,'completed','2026-12-05 21:16:48'),(6,'ORD-211655',6,2,83000.00,83000.00,'tunai',83000.00,0.00,'completed','2026-12-05 21:16:55'),(7,'ORD-211701',6,2,244000.00,244000.00,'qris_transfer',244000.00,0.00,'completed','2026-12-05 21:17:01'),(8,'ORD-163928',10,2,107000.00,107000.00,'tunai',107000.00,0.00,'completed','2026-12-06 16:39:28'),(9,'ORD-163933',10,2,453000.00,453000.00,'tunai',453000.00,0.00,'completed','2026-12-06 16:39:33'),(10,'ORD-163938',10,2,780000.00,780000.00,'tunai',780000.00,0.00,'completed','2026-12-06 16:39:38'),(11,'ORD-172412',8,2,268000.00,268000.00,'tunai',268000.00,0.00,'completed','2026-12-06 17:24:12'),(12,'INV-20261129-001',11,2,249000.00,249000.00,'tunai',250000.00,1000.00,'completed','2026-11-29 11:47:00'),(13,'INV-20261129-002',11,2,207000.00,207000.00,'qris_transfer',207000.00,0.00,'completed','2026-11-29 13:24:00'),(14,'INV-20261129-003',11,2,273000.00,273000.00,'qris_transfer',273000.00,0.00,'completed','2026-11-29 15:30:00'),(15,'INV-20261129-004',11,2,242000.00,242000.00,'qris_transfer',242000.00,0.00,'completed','2026-11-29 17:50:00'),(16,'INV-20261129-005',11,2,44000.00,44000.00,'qris_transfer',44000.00,0.00,'completed','2026-11-29 20:39:00'),(17,'INV-20261130-001',12,2,22000.00,22000.00,'qris_transfer',22000.00,0.00,'completed','2026-11-30 11:44:00'),(18,'INV-20261130-002',12,2,68000.00,68000.00,'tunai',100000.00,32000.00,'completed','2026-11-30 13:22:00'),(19,'INV-20261130-003',12,2,225000.00,225000.00,'qris_transfer',225000.00,0.00,'completed','2026-11-30 15:52:00'),(20,'INV-20261130-004',12,2,465000.00,465000.00,'qris_transfer',465000.00,0.00,'completed','2026-11-30 17:10:00'),(21,'INV-20261130-005',12,2,185000.00,185000.00,'qris_transfer',185000.00,0.00,'completed','2026-11-30 20:21:00'),(22,'INV-20261201-001',13,2,8000.00,8000.00,'tunai',50000.00,42000.00,'completed','2026-12-01 10:43:00'),(23,'INV-20261201-002',13,2,88000.00,88000.00,'qris_transfer',88000.00,0.00,'completed','2026-12-01 11:45:00'),(24,'INV-20261201-003',13,2,306000.00,306000.00,'tunai',350000.00,44000.00,'completed','2026-12-01 13:34:00'),(25,'INV-20261201-004',13,2,530000.00,530000.00,'qris_transfer',530000.00,0.00,'completed','2026-12-01 14:42:00'),(26,'INV-20261201-005',13,2,66000.00,66000.00,'qris_transfer',66000.00,0.00,'completed','2026-12-01 15:48:00'),(27,'INV-20261201-006',13,2,534000.00,534000.00,'qris_transfer',534000.00,0.00,'completed','2026-12-01 17:37:00'),(28,'INV-20261201-007',13,2,305000.00,305000.00,'qris_transfer',305000.00,0.00,'completed','2026-12-01 18:33:00'),(29,'INV-20261201-008',13,2,630000.00,630000.00,'qris_transfer',630000.00,0.00,'completed','2026-12-01 20:17:00'),(30,'INV-20261202-001',14,2,185000.00,185000.00,'qris_transfer',185000.00,0.00,'completed','2026-12-02 10:20:00'),(31,'INV-20261202-002',14,2,66000.00,66000.00,'tunai',100000.00,34000.00,'completed','2026-12-02 11:29:00'),(32,'INV-20261202-003',14,2,82000.00,82000.00,'qris_transfer',82000.00,0.00,'completed','2026-12-02 13:42:00'),(33,'INV-20261202-004',14,2,627000.00,627000.00,'tunai',650000.00,23000.00,'completed','2026-12-02 14:11:00'),(34,'INV-20261202-005',14,2,907000.00,907000.00,'qris_transfer',907000.00,0.00,'completed','2026-12-02 15:36:00'),(35,'INV-20261202-006',14,2,464000.00,464000.00,'qris_transfer',464000.00,0.00,'completed','2026-12-02 17:54:00'),(36,'INV-20261202-007',14,2,16000.00,16000.00,'tunai',50000.00,34000.00,'completed','2026-12-02 18:19:00'),(37,'INV-20261202-008',14,2,193000.00,193000.00,'tunai',200000.00,7000.00,'completed','2026-12-02 20:13:00'),(38,'INV-20261203-001',15,2,804000.00,804000.00,'qris_transfer',804000.00,0.00,'completed','2026-12-03 11:30:00'),(39,'INV-20261203-002',15,2,445000.00,445000.00,'qris_transfer',445000.00,0.00,'completed','2026-12-03 13:22:00'),(40,'INV-20261203-003',15,2,220000.00,220000.00,'qris_transfer',220000.00,0.00,'completed','2026-12-03 15:12:00'),(41,'INV-20261203-004',15,2,406000.00,406000.00,'qris_transfer',406000.00,0.00,'completed','2026-12-03 17:50:00'),(42,'INV-20261203-005',15,2,255000.00,255000.00,'tunai',300000.00,45000.00,'completed','2026-12-03 20:15:00'),(43,'INV-20261204-001',16,2,282000.00,282000.00,'tunai',300000.00,18000.00,'completed','2026-12-04 10:12:00'),(44,'INV-20261204-002',16,2,475000.00,475000.00,'tunai',500000.00,25000.00,'completed','2026-12-04 12:50:00'),(45,'INV-20261204-003',16,2,119000.00,119000.00,'qris_transfer',119000.00,0.00,'completed','2026-12-04 14:43:00'),(46,'INV-20261204-004',16,2,509000.00,509000.00,'qris_transfer',509000.00,0.00,'completed','2026-12-04 16:44:00'),(47,'INV-20261204-005',16,2,281000.00,281000.00,'tunai',300000.00,19000.00,'completed','2026-12-04 18:25:00'),(48,'INV-20261204-006',16,2,70000.00,70000.00,'tunai',100000.00,30000.00,'completed','2026-12-04 20:33:00');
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

-- Dump completed on 2026-12-06 23:48:14
