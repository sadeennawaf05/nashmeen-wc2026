-- ====================================================
-- النشامى 2026 — إعداد قاعدة البيانات
-- ملف: database.sql
-- شغّله مرة واحدة في phpMyAdmin أو MySQL Workbench
-- ====================================================

-- إنشاء قاعدة البيانات
CREATE DATABASE IF NOT EXISTS nashameen_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE nashameen_db;

-- ====================================================
-- جدول توقعات المشجعين
-- ====================================================
CREATE TABLE IF NOT EXISTS fan_predictions (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    fan_name        VARCHAR(100)    NOT NULL COMMENT 'اسم المشجع',
    fan_city        VARCHAR(100)    NOT NULL COMMENT 'مدينة المشجع',
    predicted_score VARCHAR(100)    NOT NULL COMMENT 'النتيجة المتوقعة',
    match_name      VARCHAR(150)    DEFAULT 'الأردن vs البرازيل',
    ip_address      VARCHAR(45)     COMMENT 'عنوان IP للمشجع',
    created_at      DATETIME        DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_created (created_at),
    INDEX idx_match (match_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- جدول التصويت لأفضل لاعب
-- ====================================================
CREATE TABLE IF NOT EXISTS player_votes (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    player_name     VARCHAR(100)    NOT NULL COMMENT 'اسم اللاعب',
    ip_address      VARCHAR(45)     NOT NULL COMMENT 'عنوان IP للمصوّت',
    created_at      DATETIME        DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_player (player_name),
    INDEX idx_ip_date (ip_address, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- جدول اللاعبين (اختياري - للبيانات الديناميكية)
-- ====================================================
CREATE TABLE IF NOT EXISTS players (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    jersey_number   TINYINT         NOT NULL,
    player_name     VARCHAR(100)    NOT NULL,
    position        ENUM('حارس','مدافع','وسط','مهاجم') NOT NULL,
    appearances     SMALLINT        DEFAULT 0,
    goals           SMALLINT        DEFAULT 0,
    clean_sheets    SMALLINT        DEFAULT 0 COMMENT 'للحراس فقط',
    is_active       BOOLEAN         DEFAULT TRUE,
    created_at      DATETIME        DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- إدخال بيانات اللاعبين
-- ====================================================
INSERT INTO players (jersey_number, player_name, position, appearances, goals, clean_sheets) VALUES
(1,  'باسم منطش',         'حارس',    45, 0, 18),
(12, 'إياد أبو العلاء',    'حارس',    20, 0, 8),
(2,  'يحيى نصراوي',       'مدافع',   38, 2, 0),
(5,  'نادر أبو هاشم',     'مدافع',   52, 4, 0),
(6,  'شادي أبو هاشم',     'مدافع',   41, 1, 0),
(3,  'مؤيد الخلايلة',     'مدافع',   35, 2, 0),
(8,  'أحمد حيدوس',        'وسط',     58, 7, 0),
(10, 'صالح الخواص',       'وسط',     60, 9, 0),
(7,  'إيهاب الحسان',      'وسط',     44, 5, 0),
(14, 'بلال أبو الهيجاء',  'وسط',     39, 3, 0),
(9,  'يزن النعيمات',      'مهاجم',   65, 28, 0),
(11, 'معز أبو عرقوب',     'مهاجم',   50, 19, 0),
(17, 'علي الوليدات',      'مهاجم',   33, 11, 0);

-- ====================================================
-- جدول المباريات
-- ====================================================
CREATE TABLE IF NOT EXISTS matches (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    match_date      DATETIME        NOT NULL,
    home_team       VARCHAR(100)    NOT NULL,
    away_team       VARCHAR(100)    NOT NULL,
    home_flag       VARCHAR(10)     DEFAULT '',
    away_flag       VARCHAR(10)     DEFAULT '',
    home_score      TINYINT         DEFAULT NULL,
    away_score      TINYINT         DEFAULT NULL,
    stage           VARCHAR(50)     DEFAULT 'دور المجموعات',
    stadium         VARCHAR(150),
    status          ENUM('قادمة','جارية','منتهية') DEFAULT 'قادمة'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO matches (match_date, home_team, away_team, home_flag, away_flag, stadium, match_date) VALUES
('2026-06-11 22:00:00', 'البرازيل',  'الأردن', '🇧🇷', '🇯🇴', 'SoFi Stadium, Los Angeles'),
('2026-06-16 19:00:00', 'الأردن',    'سويسرا', '🇯🇴', '🇨🇭', 'AT&T Stadium, Dallas'),
('2026-06-21 22:00:00', 'سيراليون', 'الأردن', '🇸🇷', '🇯🇴', 'MetLife Stadium, New York');

-- ====================================================
-- عرض إحصائيات التصويت
-- ====================================================
-- SELECT player_name, COUNT(*) as votes
-- FROM player_votes GROUP BY player_name ORDER BY votes DESC;

-- عرض توقعات المشجعين
-- SELECT fan_name, fan_city, predicted_score, created_at
-- FROM fan_predictions ORDER BY created_at DESC;
