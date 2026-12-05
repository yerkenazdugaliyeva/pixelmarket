-- ============================================================
-- PixelMarket schema + seed data (MySQL 8 / MariaDB 10.x compatible)
-- Import in phpMyAdmin: select DB `pixelmarket` -> Import -> this file.
-- Keeps the existing `users` table (and its rows) untouched.
-- The old empty `orders` and `products` tables are replaced.
-- ============================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS game_keys;
DROP TABLE IF EXISTS offers;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS sellers;
DROP TABLE IF EXISTS platforms;
DROP TABLE IF EXISTS regions;
DROP TABLE IF EXISTS banners;
DROP TABLE IF EXISTS home_blocks;

-- Fresh databases only; on your local DB `users` already exists and is kept.
CREATE TABLE IF NOT EXISTS users (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL,
  password VARCHAR(255) NOT NULL,
  UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
-- Local DB only (run once if emails are not unique yet):
-- ALTER TABLE users ADD UNIQUE KEY uq_users_email (email);

CREATE TABLE platforms (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(60) NOT NULL,
  slug VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE regions (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(60) NOT NULL,
  slug VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE products (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  slug VARCHAR(160) NOT NULL UNIQUE,
  description TEXT NOT NULL,
  cover_url VARCHAR(255) DEFAULT NULL,
  genre VARCHAR(60) NOT NULL,
  platform_id INT NOT NULL,
  region_id INT NOT NULL,
  rating DECIMAL(2,1) NOT NULL DEFAULT 0.0,
  release_year SMALLINT DEFAULT NULL,
  is_bestseller TINYINT(1) NOT NULL DEFAULT 0,
  is_featured TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FULLTEXT KEY ft_products_name (name),
  KEY idx_products_platform (platform_id),
  KEY idx_products_region (region_id),
  CONSTRAINT fk_products_platform FOREIGN KEY (platform_id) REFERENCES platforms(id),
  CONSTRAINT fk_products_region FOREIGN KEY (region_id) REFERENCES regions(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE sellers (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  rating DECIMAL(2,1) NOT NULL DEFAULT 0.0,
  sales_count INT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- One offer = one seller selling one product at a price.
-- Price shown in the store = MIN(offers.price) per product.
CREATE TABLE offers (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  seller_id INT NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  old_price DECIMAL(10,2) DEFAULT NULL,
  UNIQUE KEY uq_offer (product_id, seller_id),
  CONSTRAINT fk_offers_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  CONSTRAINT fk_offers_seller FOREIGN KEY (seller_id) REFERENCES sellers(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE orders (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  total DECIMAL(10,2) NOT NULL,
  status ENUM('pending','paid','failed') NOT NULL DEFAULT 'pending',
  payment_method VARCHAR(30) NOT NULL DEFAULT 'card',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_orders_user (user_id),
  CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE order_items (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  offer_id INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_items_offer FOREIGN KEY (offer_id) REFERENCES offers(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Digital keys. A key is "sold" when order_item_id is set.
-- At checkout: pick one free key per item (order_item_id IS NULL) inside a transaction.
CREATE TABLE game_keys (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  offer_id INT NOT NULL,
  key_code VARCHAR(64) NOT NULL UNIQUE,
  order_item_id INT DEFAULT NULL,
  KEY idx_keys_offer_free (offer_id, order_item_id),
  CONSTRAINT fk_keys_offer FOREIGN KEY (offer_id) REFERENCES offers(id) ON DELETE CASCADE,
  CONSTRAINT fk_keys_item FOREIGN KEY (order_item_id) REFERENCES order_items(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Homepage: the frontend asks /home/blocks for the layout, then each block
-- fetches its own `endpoint`, so nothing is hardcoded in React.
CREATE TABLE home_blocks (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  slug VARCHAR(40) NOT NULL UNIQUE,
  title VARCHAR(100) NOT NULL,
  type VARCHAR(30) NOT NULL,
  endpoint VARCHAR(120) NOT NULL,
  sort_order INT NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE banners (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(120) NOT NULL,
  subtitle VARCHAR(200) DEFAULT NULL,
  image_url VARCHAR(255) DEFAULT NULL,
  link_url VARCHAR(255) NOT NULL,
  sort_order INT NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SET FOREIGN_KEY_CHECKS = 1;

-- ---------------- Seed data ----------------

INSERT INTO platforms (id,name,slug) VALUES
(1,'Steam','steam'),
(2,'PlayStation','playstation'),
(3,'Xbox','xbox'),
(4,'Nintendo Switch','nintendo-switch'),
(5,'Epic Games','epic-games');

INSERT INTO regions (id,name,slug) VALUES
(1,'Global','global'),
(2,'Europe','europe'),
(3,'United States','us'),
(4,'United Kingdom','uk');

INSERT INTO products (id,name,slug,description,cover_url,genre,platform_id,region_id,rating,release_year,is_bestseller,is_featured) VALUES
(1,'Cyberpunk 2077','cyberpunk-2077','Open-world action RPG set in Night City, a megalopolis obsessed with power, glamour and body modification.','/covers/cyberpunk-2077.jpg','Action RPG',1,1,4.6,2020,1,1),
(2,'Red Dead Redemption 2','red-dead-redemption-2','An epic tale of life in America at the dawn of the modern age, from the creators of Grand Theft Auto V.','/covers/red-dead-redemption-2.jpg','Adventure',1,1,4.9,2019,1,0),
(3,'Elden Ring','elden-ring','Rise, Tarnished, and be guided by grace to brandish the power of the Elden Ring in the Lands Between.','/covers/elden-ring.jpg','Souls-like',1,2,4.8,2022,1,1),
(4,'God of War','god-of-war','Kratos lives as a man outside the shadow of the gods, in the realm of Norse deities and monsters.','/covers/god-of-war.jpg','Action',2,1,4.9,2018,1,0),
(5,'The Witcher 3: Wild Hunt','the-witcher-3-wild-hunt','Play as monster hunter Geralt of Rivia in a vast open world full of merchant cities and dangerous islands.','/covers/the-witcher-3-wild-hunt.jpg','Action RPG',1,1,4.9,2015,1,0),
(6,'Hades','hades','Defy the god of the dead as you hack and slash out of the Underworld in this rogue-like dungeon crawler.','/covers/hades.jpg','Roguelike',4,1,4.8,2020,0,0),
(7,'Hogwarts Legacy','hogwarts-legacy','Live a Hogwarts life in an immersive open-world action RPG set in the wizarding world of the 1800s.','/covers/hogwarts-legacy.jpg','Action RPG',2,3,4.5,2023,1,1),
(8,'EA Sports FC 25','ea-sports-fc-25','The next chapter of football gaming with HyperMotionV technology and deeper tactical control.','/covers/ea-sports-fc-25.jpg','Sports',3,2,3.9,2024,0,0),
(9,'Minecraft','minecraft','Explore infinite worlds and build everything from the simplest of homes to the grandest of castles.','/covers/minecraft.jpg','Sandbox',3,1,4.8,2011,1,0),
(10,'Forza Horizon 5','forza-horizon-5','Your ultimate Horizon adventure awaits across the vibrant landscapes of Mexico with hundreds of cars.','/covers/forza-horizon-5.jpg','Racing',3,1,4.7,2021,0,1),
(11,'Stardew Valley','stardew-valley','Inherit your grandfather''s old farm plot in Stardew Valley and build a new life in the countryside.','/covers/stardew-valley.jpg','Simulation',1,1,4.9,2016,0,0),
(12,'Baldur''s Gate 3','baldur-s-gate-3','Gather your party and return to the Forgotten Realms in a tale of fellowship, betrayal and survival.','/covers/baldur-s-gate-3.jpg','RPG',1,1,4.9,2023,1,1),
(13,'The Legend of Zelda: Tears of the Kingdom','the-legend-of-zelda-tears-of-the-kingdom','An epic adventure across the land and skies of Hyrule, with new powers to shape the world.','/covers/the-legend-of-zelda-tears-of-the-kingdom.jpg','Adventure',4,3,4.9,2023,1,0),
(14,'Fortnite V-Bucks Gift Card 5000','fortnite-v-bucks-gift-card-5000','Digital gift card to spend on skins, emotes and the battle pass in Fortnite.','/covers/fortnite-v-bucks-gift-card-5000.jpg','Gift Card',5,1,4.4,2024,0,0);

INSERT INTO sellers (id,name,rating,sales_count) VALUES
(1,'KeyMasters',4.9,12840),
(2,'GameVault',4.7,9320),
(3,'PixelDeals',4.6,5410),
(4,'DigitalDragon',4.8,15200),
(5,'CheapKeysHub',4.2,2105);

INSERT INTO offers (id,product_id,seller_id,price,old_price) VALUES
(1,1,1,29.43,59.99),
(2,1,3,29.73,59.99),
(3,1,5,29.26,59.99),
(4,2,4,30.48,59.99),
(5,2,1,37.16,59.99),
(6,2,3,30.13,59.99),
(7,3,4,52.46,59.99),
(8,3,5,54.96,59.99),
(9,3,3,29.61,59.99),
(10,4,5,26.06,49.99),
(11,4,2,17.29,49.99),
(12,4,3,34.41,49.99),
(13,5,3,37.42,39.99),
(14,5,4,24.76,39.99),
(15,5,2,37.04,39.99),
(16,6,2,14.69,24.99),
(17,6,5,14.64,24.99),
(18,6,4,15.36,24.99),
(19,6,3,17.8,24.99),
(20,7,1,41.76,69.99),
(21,7,3,54.89,69.99),
(22,7,4,24.29,69.99),
(23,8,4,61.65,69.99),
(24,8,1,23.96,69.99),
(25,8,2,35.08,69.99),
(26,8,3,64.72,69.99),
(27,9,5,24.66,29.99),
(28,9,1,24.33,29.99),
(29,9,4,14.97,29.99),
(30,9,3,18.07,29.99),
(31,10,5,41.06,59.99),
(32,10,4,46.76,59.99),
(33,10,2,40.99,59.99),
(34,11,2,5.31,14.99),
(35,11,4,5.48,14.99),
(36,11,1,13.76,14.99),
(37,11,3,13.35,14.99),
(38,12,3,35.08,59.99),
(39,12,2,37.06,59.99),
(40,12,1,20.41,59.99),
(41,13,4,57.04,69.99),
(42,13,3,35.76,69.99),
(43,13,2,55.63,69.99),
(44,13,5,35.98,69.99),
(45,14,1,28.32,31.99),
(46,14,2,29.43,31.99),
(47,14,3,16.31,31.99);

INSERT INTO game_keys (offer_id,key_code) VALUES
(1,'GF5CB-FPQBN-4Q6TA'),
(1,'L5XTK-PXGF2-GYYSC'),
(1,'7H2FU-ZNECQ-UFQG2'),
(1,'T7ZLZ-YPTEL-RL72T'),
(1,'QWDQC-W3TEP-WP937'),
(2,'RS53Z-QJ9FD-HKL5E'),
(2,'227SA-HTXHU-5L7AS'),
(2,'MGVNK-ZLAW9-BHZVR'),
(2,'DRFF9-EJJ8L-S5PNV'),
(2,'3Z66H-RQEXB-QQAED'),
(3,'CXERT-9PJ8R-84NGG'),
(3,'5Y547-DGD3X-GRNN6'),
(3,'J5MT7-RE6GD-AFRL4'),
(3,'98P3D-L2A2S-7U59K'),
(3,'NUPDD-WDD8L-DFMEE'),
(4,'CF4WS-PWRS3-JV7WE'),
(4,'A7GEP-SJYER-ZUL6V'),
(4,'AVGJS-HGKTU-PXPS9'),
(4,'SDF5T-CAXJS-L65AH'),
(4,'EKCZK-5JCVZ-CYPRG'),
(5,'4KRLM-4BMX4-RTLG2'),
(5,'C8QN7-YVQQB-N3XTE'),
(5,'TY3XB-HSMSC-G5YW5'),
(5,'H2NSC-5ANZ5-EXWHV'),
(5,'V4W3U-JN42M-V3AVU'),
(6,'W766P-8LFUX-FRVQN'),
(6,'KBCR8-E74N2-93RKA'),
(6,'G5QM7-DRH7J-7W656'),
(6,'L86SR-T9RT6-EURTX'),
(6,'WFJKQ-2KPE4-4X74D'),
(7,'28AYV-24Q9Q-T59B2'),
(7,'X3L7J-B3BF5-J7MDS'),
(7,'2WP7W-X2T4S-F8BDY'),
(7,'QECBR-NBKRJ-8HP7S'),
(7,'ZLHLV-GBV23-NERGV'),
(8,'HCY5Z-EXA49-G5Z7K'),
(8,'5MT87-5TWRF-T6R72'),
(8,'XB9WM-9PYSX-TTANF'),
(8,'R49R8-96BFU-Q3RVZ'),
(8,'8Y5XY-7TVSQ-HNWHM'),
(9,'8TUGN-UQZMV-AJTCD'),
(9,'UJ9GA-U886X-MDS8H'),
(9,'E39ED-KKVFR-H4Q26'),
(9,'6V5VD-GPPSF-LRMEL'),
(9,'A468U-CQUU7-EQSN5'),
(10,'KEDLV-U6H7V-3T96F'),
(10,'C5WSB-FQBTC-M86TM'),
(10,'59F8Y-4XWGL-X49U3'),
(10,'C7FWS-WH3A7-4DNZ9'),
(10,'6DPTJ-U69HB-RLVA4'),
(11,'H7HK9-UT488-R7K2N'),
(11,'JET4X-TAUV9-K68YX'),
(11,'27WNR-2Q4CW-822K9'),
(11,'CJXG6-G7AK4-KE8SX'),
(11,'3FX2W-9CERU-QF5GG'),
(12,'VBCWD-UYZ5K-R4MLM'),
(12,'F2R9K-Q7S7S-A7ULE'),
(12,'6YV5S-7VN28-GR2YU'),
(12,'UB3TA-D9UQY-QNSJG'),
(12,'CV6CZ-JFUW4-MNJZT'),
(13,'H7EKQ-3ZF3A-SH7ZS'),
(13,'2ZGQ8-BWQE7-V4HJC'),
(13,'CV9HG-RJ27Z-4K4G9'),
(13,'4TCZP-66RZG-ZYD3T'),
(13,'NH7FP-BDXRJ-PEPPQ'),
(14,'ATKJS-MHBJA-YRWBM'),
(14,'SDJ4H-E86ZG-6QCV7'),
(14,'BD835-G96EF-WKEJT'),
(14,'W2U75-GHP56-Q4X73'),
(14,'4GW5W-SZK8E-FFF5G'),
(15,'JDXH4-Y5DUV-YGPK8'),
(15,'QGYZH-TQ5BT-BMTVX'),
(15,'YAMK3-EKBFP-247XL'),
(15,'ZVWFD-KLDFT-65964'),
(15,'TPHY5-HU9VC-Q3DAP'),
(16,'95MJ2-QYE3C-5B7EW'),
(16,'534UH-3BWL7-ZF5GR'),
(16,'53F3V-XQXLE-HNYYK'),
(16,'RGKSN-MKEM9-76WWK'),
(16,'6E86V-TDYEV-76CDZ'),
(17,'F27C6-NW8KD-6GXFM'),
(17,'CR66L-ZZU24-XDXEX'),
(17,'G2USK-XFKYV-3JFV2'),
(17,'XJF5Z-BZVMP-X9NQJ'),
(17,'KEUGC-XJ2KL-ML6C4'),
(18,'R6U6Q-RV8NZ-67U24'),
(18,'LNJSD-8ZGHU-FLT6K'),
(18,'5FQ6Y-B4D3Z-R2FZQ'),
(18,'BWGXK-JCU8J-86AFB'),
(18,'SPK5H-URVHD-R47EH'),
(19,'BRKU5-AYR4M-FZEB2'),
(19,'8C2ZS-BYEYR-GXJCY'),
(19,'XM78M-JE7CU-NCNCW'),
(19,'V38SC-NUYDX-THZ53'),
(19,'62XM9-9ZTF5-F5MUW'),
(20,'5L6Y6-CY5TD-E3ZLB'),
(20,'K6CJE-RZZ2C-K6ZZ6'),
(20,'EJZ3W-TRHBM-92HSS'),
(20,'6PU9N-HJE6M-6FWYE'),
(20,'UVLMZ-QHNJR-9BZZ7'),
(21,'FEV38-44EJW-E67YJ'),
(21,'MJ5DH-KVLLW-QYUFS'),
(21,'NTJVF-LKLXC-BFCSP'),
(21,'4B9UV-8R3V7-EDL64'),
(21,'87PXK-WWY3J-ZGWR7'),
(22,'RKGDU-24RLW-WNL97'),
(22,'9V9BF-37RPY-DDU98'),
(22,'UAG5J-SZ3ZC-3DNZU'),
(22,'E26TH-JG3ZX-ZKN3C'),
(22,'CCJX8-7KJWW-L3VX9'),
(23,'4VB8S-QD8L2-KRCHN'),
(23,'B6W4K-4P48D-JPW82'),
(23,'WM7XY-S8NRT-VQVUP'),
(23,'9W8YT-UH23Y-KUCUF'),
(23,'Y6S8P-NTTJG-RRDQQ'),
(24,'X8GJA-L488N-UWUDF'),
(24,'QCM4M-C39MU-CAVGX'),
(24,'U79J7-TNHXL-7SMAX'),
(24,'UNM35-WF3GM-J8WRA'),
(24,'S2R6T-XVASZ-RDH7V'),
(25,'VHUZQ-QJ8K7-Z48PR'),
(25,'F6ZEH-DNKLW-6HP9F'),
(25,'6D7J4-7D7VB-3SAPE'),
(25,'C5YED-E8CU4-MJ4Z2'),
(25,'622FJ-YHM3J-QABV7'),
(26,'52QR7-YKTNH-C4BRP'),
(26,'EGC6D-RC36Q-PDJUQ'),
(26,'WWRVK-Q4VTD-M59DY'),
(26,'2W44K-V2M8R-QVK7D'),
(26,'44J2R-SPXF6-ZFNDT'),
(27,'P8PXV-APNH8-RP3RW'),
(27,'U27YV-SZ97G-8WPZW'),
(27,'4CQKB-S4UKN-XQ2R9'),
(27,'XS997-LYLJ9-MDCED'),
(27,'A4JQE-KAP7Z-D89BA'),
(28,'ABTUB-5MGGK-RNSYT'),
(28,'3FZ37-RQVFC-F3228'),
(28,'DALF9-5XGCQ-P8TCE'),
(28,'TCMWB-PK3EV-LR2X2'),
(28,'JFYDG-5QEX3-WBT69'),
(29,'25M2F-UREFT-K2K2W'),
(29,'ZGFAV-6ZTGJ-FM564'),
(29,'GBFYF-W2AU4-2FRL2'),
(29,'LJTVT-9KEL5-T4V8E'),
(29,'ZSR9N-7GJVA-3X2X6'),
(30,'JVWN8-WM3WU-9RW2T'),
(30,'3ZHNM-B7P6U-E49JV'),
(30,'RSK52-E6834-CZFGR'),
(30,'YLC3X-5GAGS-QQ6Z3'),
(30,'7KYB8-GU4FH-KYVX7'),
(31,'6WEVC-HBXGL-RMLX5'),
(31,'7Q3MM-53BN6-52APP'),
(31,'TEGMZ-WN7HS-9W23H'),
(31,'YY7MV-FJWHR-VHMZK'),
(31,'24J25-M9ML9-UJMW6'),
(32,'YA9JN-29494-69LFB'),
(32,'QUCTQ-UL79H-HTZC6'),
(32,'P5GRV-C6SYF-6HRPY'),
(32,'5LJPP-DYTLW-UUTGJ'),
(32,'4DTJJ-RKWR3-9KT42'),
(33,'F3TZ7-9WAF7-YE3P5'),
(33,'P9TWU-XJ9XD-CG7BH'),
(33,'L67A5-NJVLT-FZSFZ'),
(33,'LD3VQ-5FGAP-8EJQ6'),
(33,'AAXH5-J8EQ2-FGGWZ'),
(34,'AL6YP-K46PF-GJH2Y'),
(34,'5WJRT-FRUBV-PN3UD'),
(34,'R92HR-9EAZW-J24ZM'),
(34,'8EBEA-SPCD3-U453F'),
(34,'KTFVF-PKW3E-V5RDR'),
(35,'H7DVM-HAJAL-9YSLZ'),
(35,'JTHBX-5TESE-97ZD9'),
(35,'LZLSG-HQACA-RC8Z2'),
(35,'KMC4Q-WR4WT-EZHDM'),
(35,'QC3E7-UVWF7-AZNUV'),
(36,'7Z9NR-KA4BQ-YAXA2'),
(36,'VGPR4-9DKTF-CQ4Z7'),
(36,'FGJ3E-D5JRU-SW3WW'),
(36,'6TQEN-JGKGL-67W4H'),
(36,'YP6V7-SHFLV-CPWKF'),
(37,'Y3DVS-MB36R-G7GJH'),
(37,'ADQJN-3ZFSE-BEN6J'),
(37,'FXHC7-DL539-B25MY'),
(37,'PMTT6-KCRU9-48DFT'),
(37,'2J4NR-B2Y89-YW2TM'),
(38,'8YQLG-RRTDQ-2YMMR'),
(38,'WYBYK-N9VM9-CFDQQ'),
(38,'B8AXN-JXMWD-BKKHZ'),
(38,'EZ3GX-VWJL5-9WMYQ'),
(38,'M2VUJ-MA3CM-WQG9K'),
(39,'RYWLF-X6ASP-REYSG'),
(39,'AD264-L492Y-2G8QL'),
(39,'6ECUB-WSGEX-L2LEF'),
(39,'X8B5L-5LDGX-PN4SU'),
(39,'VRGD3-9KDZA-5FU8N'),
(40,'LUF8H-V389S-F2MZ2'),
(40,'ZM6CS-67SQT-DKGFY'),
(40,'4QD24-8R8VF-3CKH6'),
(40,'MLPNJ-C5F5N-KSWEF'),
(40,'23WT7-A4H4K-KGGGU'),
(41,'CMT3K-3C3XR-D8TZB'),
(41,'XVVT9-GQJV6-WT4FN'),
(41,'6P49Z-DLEV3-JBMNN'),
(41,'DRC7D-ZNTZ7-3HBRZ'),
(41,'96M8Y-YLSFU-B2DLP'),
(42,'PT4BA-8JMAQ-SVT52'),
(42,'Y7SP7-V3GAZ-UVG8E'),
(42,'XTWTS-VNKRD-3WJB9'),
(42,'US432-CNXQ8-YVLMU'),
(42,'G8JSM-XFQYQ-V4XZS'),
(43,'H8DE8-NH2V4-DKJNX'),
(43,'47KWM-F9XMW-DA6TP'),
(43,'LL9FJ-55358-2ACNZ'),
(43,'AWNBA-RQYVJ-G2VLE'),
(43,'CVU7X-5JX9Y-NL3BQ'),
(44,'JPBLH-ZC2SD-DGBDH'),
(44,'462HS-8KPAV-4GTJ4'),
(44,'GHUHG-9NNSN-Y4ULC'),
(44,'9P8XR-AAFH9-KFEGS'),
(44,'Q7US7-DGMCU-ZW5HG'),
(45,'Y6TFZ-XMH33-7T284'),
(45,'LHJDL-G486M-2YBJ8'),
(45,'9H46C-ESWAQ-XG5R8'),
(45,'Y2KDA-L89LE-9WRXT'),
(45,'DQ23R-F766F-96WH9'),
(46,'G34CA-FVP7X-ZDQ7X'),
(46,'8Z6HG-QAXYU-ZGCL9'),
(46,'J4GSN-NH3P7-NXG4C'),
(46,'H67J9-AD58M-MJG2W'),
(46,'24RT3-XU6JJ-4VWPN'),
(47,'UYJMW-HY84U-5AGB2'),
(47,'KDDNT-LUSKD-UPCY6'),
(47,'GQ2RU-D224W-DASN6'),
(47,'QZNNU-6MEMM-H2C5T'),
(47,'SJLSA-X7KCK-WDV9Y');

INSERT INTO home_blocks (slug,title,type,endpoint,sort_order) VALUES
('banners','Featured','banner','/api/home/banners.php',1),
('bestsellers','Best sellers','product_row','/api/home/bestsellers.php',2),
('deals','Hot deals','product_row','/api/home/deals.php',3),
('new','New releases','product_row','/api/home/new.php',4);

INSERT INTO banners (title,subtitle,image_url,link_url,sort_order) VALUES
('Baldur''s Gate 3','Up to 40% off from verified sellers','/banners/bg3.jpg','/product/baldurs-gate-3',1),
('Elden Ring','Rise, Tarnished - best price guaranteed','/banners/elden-ring.jpg','/product/elden-ring',2),
('Hogwarts Legacy','Live your wizarding world adventure','/banners/hogwarts.jpg','/product/hogwarts-legacy',3);
