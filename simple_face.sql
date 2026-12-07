-- MySQL dump 10.13  Distrib 9.3.0, for Win64 (x86_64)
--
-- Host: localhost    Database: simple_face
-- ------------------------------------------------------
-- Server version	9.3.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `simple_face`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `simple_face` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `simple_face`;

--
-- Table structure for table `auth_group`
--

DROP TABLE IF EXISTS `auth_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_group` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_group`
--

LOCK TABLES `auth_group` WRITE;
/*!40000 ALTER TABLE `auth_group` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_group` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auth_group_permissions`
--

DROP TABLE IF EXISTS `auth_group_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_group_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `group_id` int NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_group_permissions_group_id_permission_id_0cd325b0_uniq` (`group_id`,`permission_id`),
  KEY `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` (`permission_id`),
  CONSTRAINT `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `auth_group_permissions_group_id_b120cbf9_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_group_permissions`
--

LOCK TABLES `auth_group_permissions` WRITE;
/*!40000 ALTER TABLE `auth_group_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_group_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auth_permission`
--

DROP TABLE IF EXISTS `auth_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_permission` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `content_type_id` int NOT NULL,
  `codename` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_permission_content_type_id_codename_01ab375a_uniq` (`content_type_id`,`codename`),
  CONSTRAINT `auth_permission_content_type_id_2f476e4b_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=37 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_permission`
--

LOCK TABLES `auth_permission` WRITE;
/*!40000 ALTER TABLE `auth_permission` DISABLE KEYS */;
INSERT INTO `auth_permission` VALUES (1,'Can add log entry',1,'add_logentry'),(2,'Can change log entry',1,'change_logentry'),(3,'Can delete log entry',1,'delete_logentry'),(4,'Can view log entry',1,'view_logentry'),(5,'Can add permission',2,'add_permission'),(6,'Can change permission',2,'change_permission'),(7,'Can delete permission',2,'delete_permission'),(8,'Can view permission',2,'view_permission'),(9,'Can add group',3,'add_group'),(10,'Can change group',3,'change_group'),(11,'Can delete group',3,'delete_group'),(12,'Can view group',3,'view_group'),(13,'Can add user',4,'add_user'),(14,'Can change user',4,'change_user'),(15,'Can delete user',4,'delete_user'),(16,'Can view user',4,'view_user'),(17,'Can add content type',5,'add_contenttype'),(18,'Can change content type',5,'change_contenttype'),(19,'Can delete content type',5,'delete_contenttype'),(20,'Can view content type',5,'view_contenttype'),(21,'Can add session',6,'add_session'),(22,'Can change session',6,'change_session'),(23,'Can delete session',6,'delete_session'),(24,'Can view session',6,'view_session'),(25,'Can add person',7,'add_person'),(26,'Can change person',7,'change_person'),(27,'Can delete person',7,'delete_person'),(28,'Can view person',7,'view_person'),(29,'Can add recognize log',8,'add_recognizelog'),(30,'Can change recognize log',8,'change_recognizelog'),(31,'Can delete recognize log',8,'delete_recognizelog'),(32,'Can view recognize log',8,'view_recognizelog'),(33,'Can add face feature',9,'add_facefeature'),(34,'Can change face feature',9,'change_facefeature'),(35,'Can delete face feature',9,'delete_facefeature'),(36,'Can view face feature',9,'view_facefeature');
/*!40000 ALTER TABLE `auth_permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auth_user`
--

DROP TABLE IF EXISTS `auth_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_user` (
  `id` int NOT NULL AUTO_INCREMENT,
  `password` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_login` datetime(6) DEFAULT NULL,
  `is_superuser` tinyint(1) NOT NULL,
  `username` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `first_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(254) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_staff` tinyint(1) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `date_joined` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_user`
--

LOCK TABLES `auth_user` WRITE;
/*!40000 ALTER TABLE `auth_user` DISABLE KEYS */;
INSERT INTO `auth_user` VALUES (1,'pbkdf2_sha256$600000$YE9afHTUPk5Yt6mmkiq13e$NrtfUSZHlNX1nDHTn33WTP3cMpM/OaKiuCiMYw6w8ZE=','2026-12-06 18:49:49.493078',1,'第五个季节','','','',1,1,'2026-12-06 17:43:10.940014'),(2,'pbkdf2_sha256$600000$6QsCnimC7qEELD2wqcZeCc$sCxpDuF8tJWR1ygzBViUVurvA6Da4+yqHuaFJtFK+AE=','2026-12-06 18:44:52.301697',0,'demo','','','',0,1,'2026-12-06 17:43:11.037144');
/*!40000 ALTER TABLE `auth_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auth_user_groups`
--

DROP TABLE IF EXISTS `auth_user_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_user_groups` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `group_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_user_groups_user_id_group_id_94350c0c_uniq` (`user_id`,`group_id`),
  KEY `auth_user_groups_group_id_97559544_fk_auth_group_id` (`group_id`),
  CONSTRAINT `auth_user_groups_group_id_97559544_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`),
  CONSTRAINT `auth_user_groups_user_id_6a12ed8b_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_user_groups`
--

LOCK TABLES `auth_user_groups` WRITE;
/*!40000 ALTER TABLE `auth_user_groups` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_user_groups` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auth_user_user_permissions`
--

DROP TABLE IF EXISTS `auth_user_user_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_user_user_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_user_user_permissions_user_id_permission_id_14a6b632_uniq` (`user_id`,`permission_id`),
  KEY `auth_user_user_permi_permission_id_1fbb5f2c_fk_auth_perm` (`permission_id`),
  CONSTRAINT `auth_user_user_permi_permission_id_1fbb5f2c_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `auth_user_user_permissions_user_id_a95ead1b_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_user_user_permissions`
--

LOCK TABLES `auth_user_user_permissions` WRITE;
/*!40000 ALTER TABLE `auth_user_user_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_user_user_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `django_admin_log`
--

DROP TABLE IF EXISTS `django_admin_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_admin_log` (
  `id` int NOT NULL AUTO_INCREMENT,
  `action_time` datetime(6) NOT NULL,
  `object_id` longtext COLLATE utf8mb4_unicode_ci,
  `object_repr` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `action_flag` smallint unsigned NOT NULL,
  `change_message` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `content_type_id` int DEFAULT NULL,
  `user_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `django_admin_log_content_type_id_c4bce8eb_fk_django_co` (`content_type_id`),
  KEY `django_admin_log_user_id_c564eba6_fk_auth_user_id` (`user_id`),
  CONSTRAINT `django_admin_log_content_type_id_c4bce8eb_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`),
  CONSTRAINT `django_admin_log_user_id_c564eba6_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`),
  CONSTRAINT `django_admin_log_chk_1` CHECK ((`action_flag` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_admin_log`
--

LOCK TABLES `django_admin_log` WRITE;
/*!40000 ALTER TABLE `django_admin_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `django_admin_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `django_content_type`
--

DROP TABLE IF EXISTS `django_content_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_content_type` (
  `id` int NOT NULL AUTO_INCREMENT,
  `app_label` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `django_content_type_app_label_model_76bd3d3b_uniq` (`app_label`,`model`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_content_type`
--

LOCK TABLES `django_content_type` WRITE;
/*!40000 ALTER TABLE `django_content_type` DISABLE KEYS */;
INSERT INTO `django_content_type` VALUES (1,'admin','logentry'),(3,'auth','group'),(2,'auth','permission'),(4,'auth','user'),(5,'contenttypes','contenttype'),(9,'faceapp','facefeature'),(7,'faceapp','person'),(8,'faceapp','recognizelog'),(6,'sessions','session');
/*!40000 ALTER TABLE `django_content_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `django_migrations`
--

DROP TABLE IF EXISTS `django_migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_migrations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `app` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `applied` datetime(6) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_migrations`
--

LOCK TABLES `django_migrations` WRITE;
/*!40000 ALTER TABLE `django_migrations` DISABLE KEYS */;
INSERT INTO `django_migrations` VALUES (1,'contenttypes','0001_initial','2026-12-06 17:43:09.410812'),(2,'auth','0001_initial','2026-12-06 17:43:09.602672'),(3,'admin','0001_initial','2026-12-06 17:43:09.650757'),(4,'admin','0002_logentry_remove_auto_add','2026-12-06 17:43:09.655056'),(5,'admin','0003_logentry_add_action_flag_choices','2026-12-06 17:43:09.659046'),(6,'contenttypes','0002_remove_content_type_name','2026-12-06 17:43:09.698768'),(7,'auth','0002_alter_permission_name_max_length','2026-12-06 17:43:09.724175'),(8,'auth','0003_alter_user_email_max_length','2026-12-06 17:43:09.739687'),(9,'auth','0004_alter_user_username_opts','2026-12-06 17:43:09.744194'),(10,'auth','0005_alter_user_last_login_null','2026-12-06 17:43:09.766789'),(11,'auth','0006_require_contenttypes_0002','2026-12-06 17:43:09.767788'),(12,'auth','0007_alter_validators_add_error_messages','2026-12-06 17:43:09.772799'),(13,'auth','0008_alter_user_username_max_length','2026-12-06 17:43:09.796535'),(14,'auth','0009_alter_user_last_name_max_length','2026-12-06 17:43:09.819552'),(15,'auth','0010_alter_group_name_max_length','2026-12-06 17:43:09.829677'),(16,'auth','0011_update_proxy_permissions','2026-12-06 17:43:09.835205'),(17,'auth','0012_alter_user_first_name_max_length','2026-12-06 17:43:09.861810'),(18,'faceapp','0001_initial','2026-12-06 17:43:09.954208'),(19,'sessions','0001_initial','2026-12-06 17:43:09.966715');
/*!40000 ALTER TABLE `django_migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `django_session`
--

DROP TABLE IF EXISTS `django_session`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_session` (
  `session_key` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `session_data` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expire_date` datetime(6) NOT NULL,
  PRIMARY KEY (`session_key`),
  KEY `django_session_expire_date_a5c62663` (`expire_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_session`
--

LOCK TABLES `django_session` WRITE;
/*!40000 ALTER TABLE `django_session` DISABLE KEYS */;
INSERT INTO `django_session` VALUES ('3fblop9bvkjhw0off3cv1f0cw9s3gq5z','.eJxVjEEOwiAQRe_C2pChAYou3XsGMswwUjWQlHZlvLsh6UK3_7333yrivpW497zGhdVFTer0uyWkZ64D8APrvWlqdVuXpIeiD9r1rXF-XQ_376BgL6Om4MTOwGQlnB1n9H62DoPHCchlkETGAmFgEo_i2AhbYggmARuvPl8E-zjq:1xa8on:0fTxxkmWjAauG4UJCN2Fxwif7S0Z24CQDd0SM7_9uaE','2026-12-20 17:46:05.737454'),('7feus2k5rxdw3pbvzix4egqmtrbvee2n','.eJxVjEEOwiAQRe_C2pChAYou3XsGMswwUjWQlHZlvLsh6UK3_7333yrivpW497zGhdVFTer0uyWkZ64D8APrvWlqdVuXpIeiD9r1rXF-XQ_376BgL6Om4MTOwGQlnB1n9H62DoPHCchlkETGAmFgEo_i2AhbYggmARuvPl8E-zjq:1xa9cC:PiR0VyjPINXxnEFCSc_EqWcvKZwEKizsbRiU_wQVgIk','2026-12-20 18:37:08.708555'),('9ks52gx2ebot8at4m8qx4a8j43xn7av8','.eJxVjDsOwjAQBe_iGln4R7KU9JzBWu-ucQA5UpxUiLuDpRQgverNaF4q4raWuDVZ4sTqrIw6_H4J6SG1A75jvc2a5rouU9Jd0Ttt-jqzPC-7-xco2ErPGkpCgAmCBwPZSspA1ltwaIhH77_DbLJQGKwEzEh0OrJzYMeBSb0__GE4mA:1xa9KC:4IB6ODmaL0JQERbGRiqtiUdFblHl4CgoAsVXMa_bs88','2026-12-20 18:18:32.287874'),('dzwas5zomj32anm9ba55bscz9wqih3t6','.eJxVjEEOwiAQRe_C2pChAYou3XsGMswwUjWQlHZlvLsh6UK3_7333yrivpW497zGhdVFTer0uyWkZ64D8APrvWlqdVuXpIeiD9r1rXF-XQ_376BgL6Om4MTOwGQlnB1n9H62DoPHCchlkETGAmFgEo_i2AhbYggmARuvPl8E-zjq:1xa9Yf:WuTF3U6zt3COLL7XSpLOFUbrue618jD0rwq_EQ9teto','2026-12-20 18:33:29.317562'),('e0d2l1f6zazo9p0oe5zzjaf0epswvqvy','.eJxVjDsOwjAQBe_iGln4R7KU9JzBWu-ucQA5UpxUiLuDpRQgverNaF4q4raWuDVZ4sTqrIw6_H4J6SG1A75jvc2a5rouU9Jd0Ttt-jqzPC-7-xco2ErPGkpCgAmCBwPZSspA1ltwaIhH77_DbLJQGKwEzEh0OrJzYMeBSb0__GE4mA:1xa9oT:6Tv435_FpSson_vNwiT3WaHXpzqVPBtVusKamhWp-8M','2026-12-20 18:49:49.494914'),('guk2cjv9y0kshfvb89sni479fc9uobrh','.eJxVjDsOwjAQBe_iGln4R7KU9JzBWu-ucQA5UpxUiLuDpRQgverNaF4q4raWuDVZ4sTqrIw6_H4J6SG1A75jvc2a5rouU9Jd0Ttt-jqzPC-7-xco2ErPGkpCgAmCBwPZSspA1ltwaIhH77_DbLJQGKwEzEh0OrJzYMeBSb0__GE4mA:1xa9KC:4IB6ODmaL0JQERbGRiqtiUdFblHl4CgoAsVXMa_bs88','2026-12-20 18:18:32.537777'),('i0fgs5uey1lglsvl85quar8jiqe9q1vq','.eJxVjEEOwiAQRe_C2pChAYou3XsGMswwUjWQlHZlvLsh6UK3_7333yrivpW497zGhdVFTer0uyWkZ64D8APrvWlqdVuXpIeiD9r1rXF-XQ_376BgL6Om4MTOwGQlnB1n9H62DoPHCchlkETGAmFgEo_i2AhbYggmARuvPl8E-zjq:1xa8qw:XLVAbKKE7G2ONjWwuy7SPLQlC3F_0xb2y42CFdCz6Og','2026-12-20 17:48:18.893001'),('kwwv7jo4n9x3djx3w48q55ehyh1halz4','.eJxVjEEOwiAQRe_C2pChAYou3XsGMswwUjWQlHZlvLsh6UK3_7333yrivpW497zGhdVFTer0uyWkZ64D8APrvWlqdVuXpIeiD9r1rXF-XQ_376BgL6Om4MTOwGQlnB1n9H62DoPHCchlkETGAmFgEo_i2AhbYggmARuvPl8E-zjq:1xa97z:QKTcBeoO2DCFACgPj5saHDJ2nv06tskvAr53pTxg798','2026-12-20 18:05:55.624094'),('sy2noiezhxluddvh1km1ynmx5f79uxdm','.eJxVjEEOwiAQRe_C2pChAYou3XsGMswwUjWQlHZlvLsh6UK3_7333yrivpW497zGhdVFTer0uyWkZ64D8APrvWlqdVuXpIeiD9r1rXF-XQ_376BgL6Om4MTOwGQlnB1n9H62DoPHCchlkETGAmFgEo_i2AhbYggmARuvPl8E-zjq:1xa9Qb:8Bjm-pzevWXrQAhWUXAkeWhTOOMegn2EhaRxSYecerQ','2026-12-20 18:25:09.437541'),('wapsg4964hffg8ryulsybvh80w0mesc8','.eJxVjEEOwiAQRe_C2pChAYou3XsGMswwUjWQlHZlvLsh6UK3_7333yrivpW497zGhdVFTer0uyWkZ64D8APrvWlqdVuXpIeiD9r1rXF-XQ_376BgL6Om4MTOwGQlnB1n9H62DoPHCchlkETGAmFgEo_i2AhbYggmARuvPl8E-zjq:1xa9jg:I1YAlNKW2HyQI9OyKm-ve6v11TbwujyOdn0lc1OKgv8','2026-12-20 18:44:52.302732'),('ykuhmjxurtw4t7bnvfpxyxflfdjz6xbf','.eJxVjDsOwjAQBe_iGln4R7KU9JzBWu-ucQA5UpxUiLuDpRQgverNaF4q4raWuDVZ4sTqrIw6_H4J6SG1A75jvc2a5rouU9Jd0Ttt-jqzPC-7-xco2ErPGkpCgAmCBwPZSspA1ltwaIhH77_DbLJQGKwEzEh0OrJzYMeBSb0__GE4mA:1xa9oK:RX6vW13VV9coJ2V-tnZ0SzLGQOtsoWPWrSNE932CUD0','2026-12-20 18:49:40.237498');
/*!40000 ALTER TABLE `django_session` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `face_feature`
--

DROP TABLE IF EXISTS `face_feature`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `face_feature` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `image` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `embedding` json NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `person_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `face_feature_person_id_dffc47b0_fk_person_id` (`person_id`),
  CONSTRAINT `face_feature_person_id_dffc47b0_fk_person_id` FOREIGN KEY (`person_id`) REFERENCES `person` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `face_feature`
--

LOCK TABLES `face_feature` WRITE;
/*!40000 ALTER TABLE `face_feature` DISABLE KEYS */;
INSERT INTO `face_feature` VALUES (6,'faces/P002.jpg','[-0.10027465224266052, 0.08575481176376343, 0.06209353730082512, -0.07060891389846802, -0.09949801117181778, -0.04966363310813904, -0.05058978497982025, -0.08510396629571915, 0.19330643117427823, -0.08705560117959976, 0.20793332159519196, -0.08509580045938492, -0.22940745949745175, -0.06367316097021103, -0.030474813655018806, 0.1204136610031128, -0.19679133594036105, -0.14106252789497375, -0.001070817932486534, -0.00384858064353466, 0.06343168020248413, -0.02320604957640171, -0.009403483010828497, 0.06564927101135254, -0.10369988530874252, -0.39331114292144775, -0.1092539280653, -0.15897636115550995, -0.010857976973056791, -0.05306331068277359, -0.0389176681637764, 0.036412011831998825, -0.16416050493717194, -0.04212422668933869, -0.022225450724363327, 0.06865784525871277, 0.03750130161643028, -0.028873171657323837, 0.13403140008449554, -0.04084811359643936, -0.29191794991493225, -0.040684886276721954, 0.01495317555963993, 0.2034659832715988, 0.17361555993556976, 0.04626460745930672, 0.006861649453639984, -0.08743888884782791, 0.09342293441295624, -0.12452422827482224, -0.0022095385938882828, 0.18411372601985931, 0.06462198495864868, 0.03454412519931793, -0.015000127255916595, -0.16585904359817505, 0.022227413952350616, 0.05045106261968613, -0.11551737785339355, -0.03127569332718849, 0.04040014371275902, -0.1035568043589592, 0.020695770159363747, -0.015682851895689964, 0.22923417389392853, 0.03126562014222145, -0.090405210852623, -0.18044337630271912, 0.1250980794429779, -0.19855250418186188, -0.08760019391775131, 0.059197597205638885, -0.1896737515926361, -0.17187151312828064, -0.35722702741622925, -0.00872424989938736, 0.3882085680961609, 0.0955316424369812, -0.17125815153121948, 0.0933399647474289, -0.13887396454811096, 0.001137492712587118, 0.08433803170919418, 0.17449471354484558, -0.028644870966672897, 0.1177159547805786, -0.1456526815891266, -0.017054889351129532, 0.21397636830806732, -0.094392791390419, -0.015866104513406754, 0.18681855499744415, -0.03769662231206894, 0.13455034792423248, 0.015528809279203417, 0.005108985118567944, -0.06361101567745209, 0.014948340132832527, -0.12174203991889954, -0.024280332028865818, 0.05601098760962486, 0.0058382656425237656, -0.03951455652713776, 0.12344101071357728, -0.22018733620643616, 0.0789903923869133, 0.03653918579220772, 0.007074146531522274, -0.03250446915626526, 0.023447182029485703, -0.048145756125450134, -0.10559864342212676, 0.18050990998744965, -0.20094431936740875, 0.17104347050189972, 0.22367984056472776, 0.09345216304063796, 0.14533400535583496, 0.12052567303180696, 0.015919465571641922, -0.038943786174058914, -0.05689844861626625, -0.19976258277893064, 0.012437166646122932, 0.06985768675804138, -0.012587087228894234, 0.05239177495241165, 0.016066474840044975]','2026-12-06 18:49:50.843789',14),(7,'faces/P001.jpg','[-0.07729493081569672, 0.018657803535461422, 0.01861504837870598, -0.14585110545158386, -0.103610597550869, -0.06652115285396576, -0.018745049834251404, -0.11563141644001008, 0.13528183102607727, -0.13714438676834106, 0.2396918684244156, -0.09022316336631776, -0.1885869950056076, -0.061368297785520554, -0.03972624242305755, 0.14665943384170532, -0.15720833837985992, -0.12260565906763075, -0.11986899375915527, 0.01837891526520252, 0.08877578377723694, -0.06200410798192024, 0.020053252577781677, 0.023597480729222298, -0.09943282604217528, -0.2998286187648773, -0.10712195932865144, -0.03128761425614357, -0.0026906663551926613, -0.04400995746254921, -0.02991470880806446, 0.03464510291814804, -0.22146986424922943, -0.08737072348594666, 0.012653821147978306, 0.06643430888652802, -0.013365344144403934, -0.09662802517414092, 0.1579112708568573, -0.009333131834864616, -0.2657264471054077, 0.04402390867471695, 0.04147208109498024, 0.17613402009010315, 0.16928038001060486, 0.010761997662484646, 0.008024007081985474, -0.1776392012834549, 0.17118799686431885, -0.2282971739768982, 0.05387626588344574, 0.13396646082401276, 0.041984863579273224, 0.05249304324388504, -0.0028347643092274666, -0.06808130443096161, 0.09167324006557465, 0.17867371439933777, -0.1322522610425949, 0.021562207490205765, 0.1442962884902954, -0.02924218960106373, -0.06141318008303642, -0.11045774817466736, 0.1806338727474213, 0.1293717622756958, -0.14851659536361694, -0.17996375262737274, 0.09214933961629868, -0.08401191234588623, -0.05866407975554466, 0.0776495486497879, -0.1630634218454361, -0.17991772294044495, -0.258501797914505, 0.009149404242634772, 0.4051142930984497, 0.08878190070390701, -0.19468989968299863, -0.01011222880333662, -0.13301990926265717, 0.041947267949581146, 0.1471474915742874, 0.10324858874082564, -0.008649000898003578, 0.01987914741039276, -0.09033987671136856, 0.02256858162581921, 0.24340489506721497, -0.06745611876249313, -0.03098639659583569, 0.2582419514656067, 0.01249753963202238, 0.08329127728939056, 0.008157878182828426, 0.07751699537038803, -0.07948116213083267, 0.02725161612033844, -0.14412373304367063, 0.006285117007791996, 0.09908871352672576, -0.026926465332508087, -0.04142285883426666, 0.1150605008006096, -0.1381673514842987, 0.15297923982143402, -0.015798117965459824, 0.0824505165219307, 0.0649898573756218, -0.06585236638784409, -0.03453559800982475, -0.06017928197979927, 0.07507390528917313, -0.1801597625017166, 0.16709518432617188, 0.16075800359249115, 0.08114219456911087, 0.05416352301836014, 0.13796167075634003, 0.04523883014917374, 0.004825698211789131, -0.01747002638876438, -0.2293308973312378, 0.0020903185941278934, 0.09729984402656557, 0.008446674793958664, 0.05219391733407974, -0.027841459959745407]','2026-12-06 18:49:51.229652',13);
/*!40000 ALTER TABLE `face_feature` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `person`
--

DROP TABLE IF EXISTS `person`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `person` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `code` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `department` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `remark` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `person`
--

LOCK TABLES `person` WRITE;
/*!40000 ALTER TABLE `person` DISABLE KEYS */;
INSERT INTO `person` VALUES (13,'P001','王俊杰','市场部','active','','2026-12-06 18:33:08.844495'),(14,'P002','吴彦祖','技术部','active','','2026-12-06 18:33:08.846022'),(15,'P003','谢道驰','人事部','active','','2026-12-06 18:33:08.847031'),(16,'P004','王刚','财务部','active','','2026-12-06 18:33:08.848030');
/*!40000 ALTER TABLE `person` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `recognize_log`
--

DROP TABLE IF EXISTS `recognize_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recognize_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `image` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `distance` double DEFAULT NULL,
  `result` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `operator_id` int DEFAULT NULL,
  `person_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `recognize_log_operator_id_eb6659d0_fk_auth_user_id` (`operator_id`),
  KEY `recognize_log_person_id_74fdc298_fk_person_id` (`person_id`),
  CONSTRAINT `recognize_log_operator_id_eb6659d0_fk_auth_user_id` FOREIGN KEY (`operator_id`) REFERENCES `auth_user` (`id`),
  CONSTRAINT `recognize_log_person_id_74fdc298_fk_person_id` FOREIGN KEY (`person_id`) REFERENCES `person` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `recognize_log`
--

LOCK TABLES `recognize_log` WRITE;
/*!40000 ALTER TABLE `recognize_log` DISABLE KEYS */;
INSERT INTO `recognize_log` VALUES (1,'captures/20261206/capture.jpg',0.21405487813349025,'success','2026-12-06 17:46:12.639713',2,NULL),(2,'captures/20261206/capture_R1Y8Gap.jpg',0.934877874311038,'unmatched','2026-12-06 17:46:13.142092',2,NULL),(3,'captures/20261206/capture_1O5fn6n.jpg',NULL,'no_face','2026-12-06 17:46:13.414940',2,NULL),(4,'captures/20261206/capture_AnWHwDc.jpg',NULL,'multi_face','2026-12-06 17:46:13.686335',2,NULL),(5,'captures/20261206/capture_kaaIGaX.jpg',NULL,'too_small','2026-12-06 17:46:13.937905',2,NULL),(6,'captures/20261206/capture_ZZ76SCp.jpg',6.738959752953561e-17,'success','2026-12-06 17:46:25.068505',2,NULL),(7,'captures/20261206/capture_xky6Ahm.jpg',0.21405487813349025,'success','2026-12-06 18:05:56.163020',2,NULL),(8,'captures/20261206/capture_idCI4yC.jpg',NULL,'unmatched','2026-12-06 18:25:09.977102',2,NULL),(9,'captures/20261206/capture_cIUoOoK.jpg',7.925035833779838e-17,'success','2026-12-06 18:44:52.860078',2,14),(10,'captures/20261206/capture_x5Zjmah.jpg',7.279640521758614e-17,'success','2026-12-06 18:44:53.315746',2,13);
/*!40000 ALTER TABLE `recognize_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'simple_face'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-06 19:23:32
