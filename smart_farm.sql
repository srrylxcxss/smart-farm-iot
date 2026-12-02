-- =========================================================
-- Smart Farm IoT - Database SQL
-- อ้างอิงโครงสร้างตารางจากเว็บไซต์ Smart Farm ของผู้ใช้
-- มี 4 ตาราง: greenhouses, devices, sensor_logs, actuator_logs
-- หมายเหตุ: เป็นข้อมูลจำลองเพื่อการศึกษา ไม่ใช่ข้อมูลจากอุปกรณ์จริง
-- ใช้ได้กับ MySQL / MariaDB (เช่น phpMyAdmin)
-- =========================================================

CREATE DATABASE IF NOT EXISTS smart_farm_iot
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE smart_farm_iot;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS actuator_logs;
DROP TABLE IF EXISTS sensor_logs;
DROP TABLE IF EXISTS devices;
DROP TABLE IF EXISTS greenhouses;
SET FOREIGN_KEY_CHECKS = 1;

-- 1) ตารางข้อมูลโรงเรือน
CREATE TABLE greenhouses (
    greenhouse_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(150) NOT NULL,
    crop_type     VARCHAR(100) NOT NULL,
    area_sqm      DECIMAL(10,2) NOT NULL,
    status        VARCHAR(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2) ตารางข้อมูลอุปกรณ์
CREATE TABLE devices (
    device_id     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    greenhouse_id INT UNSIGNED NOT NULL,
    device_name   VARCHAR(100) NOT NULL,
    device_type   ENUM('sensor','actuator') NOT NULL,
    gpio_pin      VARCHAR(20) NOT NULL,
    installed_at  DATE NOT NULL,
    CONSTRAINT fk_devices_greenhouses
      FOREIGN KEY (greenhouse_id) REFERENCES greenhouses(greenhouse_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3) ตารางประวัติข้อมูลเซนเซอร์
CREATE TABLE sensor_logs (
    log_id       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    device_id    INT UNSIGNED NOT NULL,
    temperature  DECIMAL(5,2) NOT NULL,
    humidity     DECIMAL(5,2) NOT NULL,
    light_value  SMALLINT UNSIGNED NOT NULL,
    vr_value     SMALLINT UNSIGNED NOT NULL,
    `timestamp`  DATETIME NOT NULL,
    CONSTRAINT fk_sensor_logs_devices
      FOREIGN KEY (device_id) REFERENCES devices(device_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_sensor_light CHECK (light_value BETWEEN 0 AND 4095),
    CONSTRAINT chk_sensor_vr CHECK (vr_value BETWEEN 0 AND 4095)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4) ตารางประวัติการควบคุมอุปกรณ์
CREATE TABLE actuator_logs (
    log_id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    device_id      INT UNSIGNED NOT NULL,
    status         TINYINT(1) NOT NULL COMMENT '1=ON, 0=OFF',
    brightness_pwm TINYINT UNSIGNED NOT NULL DEFAULT 0,
    control_mode   ENUM('MANUAL','AUTO') NOT NULL,
    `timestamp`    DATETIME NOT NULL,
    CONSTRAINT fk_actuator_logs_devices
      FOREIGN KEY (device_id) REFERENCES devices(device_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_brightness_pwm CHECK (brightness_pwm BETWEEN 0 AND 255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ข้อมูลตัวอย่างโรงเรือนตามเว็บไซต์
INSERT INTO greenhouses (greenhouse_id, name, crop_type, area_sqm, status) VALUES
(1, 'โรงเรือนเมล่อน A', 'เมล่อน', 120.00, 'กำลังใช้งาน'),
(2, 'โรงเรือนมะเดื่อฝรั่ง B', 'มะเดื่อฝรั่ง', 95.00, 'กำลังใช้งาน'),
(3, 'โรงเรือนผักสลัด C', 'ผักสลัด', 80.00, 'ปิดปรับปรุง');

-- ข้อมูลตัวอย่างอุปกรณ์ตามเว็บไซต์
INSERT INTO devices (device_id, greenhouse_id, device_name, device_type, gpio_pin, installed_at) VALUES
(1, 1, 'DHT22_01',     'sensor',   'GPIO4',  '2026-08-12'),
(2, 1, 'LDR_Roof',     'sensor',   'GPIO34', '2026-08-12'),
(3, 1, 'VR_Dimmer',    'sensor',   'GPIO35', '2026-08-13'),
(4, 1, 'LED_GrowLight','actuator', 'GPIO25', '2026-08-14'),
(5, 2, 'Water_Pump',   'actuator', 'GPIO26', '2026-08-15');

-- ข้อมูลเซนเซอร์ตัวอย่าง 8 รายการตามรูปแบบที่เว็บไซต์แสดง
INSERT INTO sensor_logs
(log_id, device_id, temperature, humidity, light_value, vr_value, `timestamp`) VALUES
(128, 1, 28.4, 68.2, 2840, 1800, '2026-12-02 16:00:00'),
(127, 1, 28.2, 67.5, 2715, 1890, '2026-12-02 15:00:00'),
(126, 1, 27.9, 66.8, 2590, 1980, '2026-12-02 14:00:00'),
(125, 1, 27.7, 66.1, 2465, 2070, '2026-12-02 13:00:00'),
(124, 1, 27.4, 65.4, 2340, 2160, '2026-12-02 12:00:00'),
(123, 1, 27.2, 64.7, 2215, 2250, '2026-12-02 11:00:00'),
(122, 1, 26.9, 64.0, 2090, 2340, '2026-12-02 10:00:00'),
(121, 1, 26.7, 63.3, 1965, 2430, '2026-12-02 09:00:00');

-- ประวัติการควบคุมอุปกรณ์ตัวอย่างตามเว็บไซต์
INSERT INTO actuator_logs
(log_id, device_id, status, brightness_pwm, control_mode, `timestamp`) VALUES
(12, 4, 1, 180, 'MANUAL', '2026-12-02 16:40:00'),
(11, 5, 0,   0, 'AUTO',   '2026-12-02 15:20:00');

-- ตัวอย่างคำสั่งตรวจสอบข้อมูล
-- SELECT * FROM greenhouses;
-- SELECT * FROM devices;
-- SELECT * FROM sensor_logs ORDER BY `timestamp` DESC;
-- SELECT * FROM actuator_logs ORDER BY `timestamp` DESC;
