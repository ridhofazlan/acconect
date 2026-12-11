CREATE DATABASE IF NOT EXISTS acconnect_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE acconnect_db;
SET FOREIGN_KEY_CHECKS=0;
DROP TABLE IF EXISTS payment_audit_logs, booking_status_history, refunds, payment_verifications, commission_settlement_items, notifications, complaints, technician_payouts, payment_settings, commission_settlements, reviews, commissions, transactions, booking_services, bookings, technician_documents, technician_services, service_categories, technician_profiles, users;
SET FOREIGN_KEY_CHECKS=1;

CREATE TABLE users (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 name VARCHAR(120) NOT NULL,
 email VARCHAR(190) NOT NULL UNIQUE,
 password VARCHAR(255) NOT NULL,
 phone VARCHAR(30) NULL,
 role ENUM('admin','customer','technician') NOT NULL,
 status ENUM('active','inactive') NOT NULL DEFAULT 'active',
 address VARCHAR(255) NULL,
 profile_photo VARCHAR(255) NULL,
 must_change_password TINYINT(1) NOT NULL DEFAULT 0,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE service_categories (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 name VARCHAR(100) NOT NULL UNIQUE,
 description VARCHAR(255) NULL,
 base_price DECIMAL(12,2) NOT NULL DEFAULT 0,
 active TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE TABLE technician_profiles (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 user_id BIGINT UNSIGNED NOT NULL UNIQUE,
 business_name VARCHAR(150) NOT NULL,
 description TEXT NULL,
 experience SMALLINT UNSIGNED NOT NULL DEFAULT 0,
 address VARCHAR(255) NULL,
 latitude DECIMAL(10,7) NULL,
 longitude DECIMAL(10,7) NULL,
 profile_photo VARCHAR(255) NULL,
 business_photo VARCHAR(255) NULL,
 qris_image VARCHAR(255) NULL,
 bank_name VARCHAR(100) NULL,
 bank_account_name VARCHAR(120) NULL,
 bank_account_number VARCHAR(60) NULL,
 payout_method ENUM('bank','qris') NOT NULL DEFAULT 'bank',
 availability ENUM('available','unavailable') NOT NULL DEFAULT 'available',
 verification_status ENUM('pending','approved','rejected','revision_required') NOT NULL DEFAULT 'pending',
 rejection_reason TEXT NULL,
 skills VARCHAR(500) NULL,
 service_area VARCHAR(255) NULL,
 verified_at DATETIME NULL,
 CONSTRAINT fk_technician_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
 INDEX idx_tech_search (verification_status, availability)
) ENGINE=InnoDB;

CREATE TABLE technician_services (
 technician_id BIGINT UNSIGNED NOT NULL,
 service_id BIGINT UNSIGNED NOT NULL,
 price DECIMAL(12,2) NOT NULL,
 PRIMARY KEY (technician_id, service_id),
 FOREIGN KEY (technician_id) REFERENCES technician_profiles(id) ON DELETE CASCADE,
 FOREIGN KEY (service_id) REFERENCES service_categories(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE technician_documents (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 technician_id BIGINT UNSIGNED NOT NULL,
 document_type ENUM('identity','experience','work_photo') NOT NULL,
 stored_name VARCHAR(255) NOT NULL,
 original_name VARCHAR(255) NOT NULL,
 uploaded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (technician_id) REFERENCES technician_profiles(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE bookings (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 customer_id BIGINT UNSIGNED NOT NULL,
 technician_id BIGINT UNSIGNED NOT NULL,
 service_id BIGINT UNSIGNED NOT NULL,
 complaint TEXT NOT NULL,
 complaint_photo VARCHAR(255) NULL,
 address VARCHAR(255) NOT NULL,
 latitude DECIMAL(10,7) NULL,
 longitude DECIMAL(10,7) NULL,
 booking_date DATE NOT NULL,
 booking_time TIME NOT NULL,
 service_price DECIMAL(12,2) NOT NULL,
 service_fee DECIMAL(12,2) NOT NULL DEFAULT 0,
 whatsapp VARCHAR(30) NULL,
 status ENUM('pending','accepted','on_the_way','in_progress','work_done','awaiting_payment','completed','rejected','cancelled') NOT NULL DEFAULT 'pending',
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
 customer_completed_at DATETIME NULL,
 technician_completed_at DATETIME NULL,
 FOREIGN KEY (customer_id) REFERENCES users(id),
 FOREIGN KEY (technician_id) REFERENCES technician_profiles(id),
 FOREIGN KEY (service_id) REFERENCES service_categories(id),
 INDEX idx_booking_status (status, booking_date)
) ENGINE=InnoDB;

CREATE TABLE booking_services (
 booking_id BIGINT UNSIGNED NOT NULL,
 service_id BIGINT UNSIGNED NOT NULL,
 service_name VARCHAR(100) NOT NULL,
 unit_price DECIMAL(12,2) NOT NULL,
 PRIMARY KEY (booking_id, service_id),
 FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE,
 FOREIGN KEY (service_id) REFERENCES service_categories(id),
 INDEX idx_booking_services_service (service_id)
) ENGINE=InnoDB;

CREATE TABLE transactions (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 booking_id BIGINT UNSIGNED NOT NULL UNIQUE,
 total_amount DECIMAL(12,2) NOT NULL,
 payment_method ENUM('cash','qris') NOT NULL,
 payment_status ENUM('pending','proof_submitted','confirmed','rejected') NOT NULL DEFAULT 'pending',
 payment_proof VARCHAR(255) NULL,
 paid_at DATETIME NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (booking_id) REFERENCES bookings(id)
) ENGINE=InnoDB;

CREATE TABLE payment_settings (
 id TINYINT UNSIGNED PRIMARY KEY,
 acconnect_qris_image VARCHAR(255) NULL,
 updated_by BIGINT UNSIGNED NULL,
 updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 FOREIGN KEY (updated_by) REFERENCES users(id)
) ENGINE=InnoDB;
INSERT INTO payment_settings (id) VALUES (1);

CREATE TABLE commissions (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 transaction_id BIGINT UNSIGNED NOT NULL UNIQUE,
 technician_id BIGINT UNSIGNED NOT NULL,
 gross_amount DECIMAL(12,2) NOT NULL,
 commission_rate DECIMAL(5,4) NOT NULL DEFAULT 0.1000,
 platform_commission DECIMAL(12,2) NOT NULL,
 technician_share DECIMAL(12,2) NOT NULL,
 settlement_status ENUM('unpaid','partial','paid') NOT NULL DEFAULT 'unpaid',
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (transaction_id) REFERENCES transactions(id),
 FOREIGN KEY (technician_id) REFERENCES technician_profiles(id)
) ENGINE=InnoDB;

CREATE TABLE technician_payouts (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 commission_id BIGINT UNSIGNED NOT NULL UNIQUE,
 technician_id BIGINT UNSIGNED NOT NULL,
 amount DECIMAL(12,2) NOT NULL,
 destination_method ENUM('bank','qris') NOT NULL,
 bank_name VARCHAR(100) NULL,
 bank_account_name VARCHAR(120) NULL,
 bank_account_number VARCHAR(60) NULL,
 qris_image VARCHAR(255) NULL,
 status ENUM('pending','paid') NOT NULL DEFAULT 'pending',
 transfer_reference VARCHAR(255) NULL,
 paid_by BIGINT UNSIGNED NULL,
 paid_at DATETIME NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (commission_id) REFERENCES commissions(id),
 FOREIGN KEY (technician_id) REFERENCES technician_profiles(id),
 FOREIGN KEY (paid_by) REFERENCES users(id),
 INDEX idx_technician_payout_status (status, created_at)
) ENGINE=InnoDB;

CREATE TABLE commission_settlements (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 commission_id BIGINT UNSIGNED NOT NULL,
 technician_id BIGINT UNSIGNED NOT NULL,
 amount DECIMAL(12,2) NOT NULL,
 reference_note VARCHAR(255) NULL,
 proof_path VARCHAR(255) NULL,
 status ENUM('submitted','paid','rejected') NOT NULL DEFAULT 'submitted',
 reviewed_by BIGINT UNSIGNED NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 reviewed_at DATETIME NULL,
 FOREIGN KEY (commission_id) REFERENCES commissions(id),
 FOREIGN KEY (technician_id) REFERENCES technician_profiles(id),
 FOREIGN KEY (reviewed_by) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE reviews (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 booking_id BIGINT UNSIGNED NOT NULL UNIQUE,
 customer_id BIGINT UNSIGNED NOT NULL,
 technician_id BIGINT UNSIGNED NOT NULL,
 rating TINYINT UNSIGNED NOT NULL CHECK (rating BETWEEN 1 AND 5),
 comment TEXT NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (booking_id) REFERENCES bookings(id),
 FOREIGN KEY (customer_id) REFERENCES users(id),
 FOREIGN KEY (technician_id) REFERENCES technician_profiles(id)
) ENGINE=InnoDB;

CREATE TABLE complaints (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 booking_id BIGINT UNSIGNED NULL,
 user_id BIGINT UNSIGNED NOT NULL,
 subject VARCHAR(160) NOT NULL,
 message TEXT NOT NULL,
 status ENUM('open','in_progress','resolved') NOT NULL DEFAULT 'open',
 admin_note TEXT NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE SET NULL,
 FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE notifications (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 user_id BIGINT UNSIGNED NOT NULL,
 title VARCHAR(160) NOT NULL,
 message TEXT NOT NULL,
 read_at DATETIME NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
 INDEX idx_notification_user (user_id, read_at)
) ENGINE=InnoDB;

INSERT INTO service_categories (name,description,base_price) VALUES
('Cuci AC','Pembersihan filter dan unit AC',75000),
('Isi / Tambah Freon','Pemeriksaan tekanan dan pengisian refrigeran',150000),
('Perbaikan AC','Diagnosa dan perbaikan kerusakan',100000),
('Pemasangan AC','Pemasangan unit AC baru',250000),
('Perawatan AC','Pemeriksaan rutin unit AC',90000);

-- Demo password for all sample accounts: password
INSERT INTO users (name,email,password,phone,role,status,address,must_change_password) VALUES
('Administrator ACConnect','admin@acconnect.test','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','081200000001','admin','active','Jakarta',1),
('Pelanggan Demo','customer@acconnect.test','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','081200000002','customer','active','Jakarta Selatan',0),
('Teknisi Demo','technician@acconnect.test','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','081200000003','technician','active','Jakarta Selatan',0);
INSERT INTO technician_profiles (user_id,business_name,description,experience,address,latitude,longitude,availability,verification_status,skills,service_area)
VALUES (3,'Sejuk Jaya AC','Contoh profil teknisi untuk demo. Koordinat demo ditandai untuk pengujian.',5,'Kebayoran Baru, Jakarta Selatan',-6.2441,106.7997,'available','approved','Cuci AC, Perawatan, Perbaikan','Jakarta Selatan');
INSERT INTO technician_services (technician_id,service_id,price) SELECT 1,id,base_price FROM service_categories;


-- Additional payment workflow schema, matching database_migrations/003_weekly_commissions_and_audit.sql.
-- ACConnect payment workflow expansion. Run once on an existing database.
ALTER TABLE technician_profiles
 ADD COLUMN cash_restricted TINYINT(1) NOT NULL DEFAULT 0,
 ADD COLUMN cash_restriction_reason VARCHAR(255) NULL,
 ADD COLUMN cash_restricted_at DATETIME NULL,
 ADD COLUMN cash_restricted_by BIGINT UNSIGNED NULL,
 ADD CONSTRAINT fk_tech_cash_restricted_by FOREIGN KEY (cash_restricted_by) REFERENCES users(id);

ALTER TABLE bookings
 ADD COLUMN final_service_price DECIMAL(12,2) NULL,
 ADD COLUMN final_price_status ENUM('not_proposed','pending','approved','rejected') NOT NULL DEFAULT 'not_proposed',
 ADD COLUMN final_price_note VARCHAR(500) NULL,
 ADD COLUMN final_price_proposed_at DATETIME NULL,
 ADD COLUMN final_price_approved_at DATETIME NULL;

ALTER TABLE transactions
 MODIFY payment_method ENUM('cash','qris','bank_transfer') NOT NULL,
 MODIFY payment_status ENUM('pending','proof_submitted','confirmed','cash_paid','rejected','refunded') NOT NULL DEFAULT 'pending',
 ADD COLUMN cash_customer_confirmed_at DATETIME NULL,
 ADD COLUMN cash_technician_confirmed_at DATETIME NULL,
 ADD COLUMN verified_by BIGINT UNSIGNED NULL,
 ADD COLUMN verified_at DATETIME NULL,
 ADD COLUMN verification_note VARCHAR(500) NULL,
 ADD CONSTRAINT fk_transaction_verified_by FOREIGN KEY (verified_by) REFERENCES users(id);

ALTER TABLE commissions
 ADD COLUMN due_date DATE NULL,
 MODIFY settlement_status ENUM('unpaid','submitted','partial','paid','rejected','overdue') NOT NULL DEFAULT 'unpaid';

ALTER TABLE commission_settlements
 ADD COLUMN period_start DATE NULL,
 ADD COLUMN period_end DATE NULL,
 ADD COLUMN rejection_reason VARCHAR(500) NULL;

ALTER TABLE technician_payouts
 MODIFY status ENUM('pending','processing','paid','rejected') NOT NULL DEFAULT 'pending',
 ADD COLUMN payout_proof VARCHAR(255) NULL,
 ADD COLUMN rejection_reason VARCHAR(500) NULL,
 ADD COLUMN processed_by BIGINT UNSIGNED NULL,
 ADD COLUMN updated_at DATETIME NULL,
 ADD CONSTRAINT fk_payout_processed_by FOREIGN KEY (processed_by) REFERENCES users(id);

ALTER TABLE payment_settings
 ADD COLUMN bank_name VARCHAR(100) NULL,
 ADD COLUMN bank_account_name VARCHAR(120) NULL,
 ADD COLUMN bank_account_number VARCHAR(60) NULL;

CREATE TABLE commission_settlement_items (
 settlement_id BIGINT UNSIGNED NOT NULL,
 commission_id BIGINT UNSIGNED NOT NULL,
 amount DECIMAL(12,2) NOT NULL,
 PRIMARY KEY (settlement_id, commission_id),
 INDEX idx_settlement_item_commission (commission_id),
 FOREIGN KEY (settlement_id) REFERENCES commission_settlements(id) ON DELETE CASCADE,
 FOREIGN KEY (commission_id) REFERENCES commissions(id)
) ENGINE=InnoDB;

CREATE TABLE payment_verifications (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 transaction_id BIGINT UNSIGNED NOT NULL,
 admin_id BIGINT UNSIGNED NOT NULL,
 decision ENUM('approved','rejected') NOT NULL,
 amount_confirmed DECIMAL(12,2) NOT NULL,
 note VARCHAR(500) NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 INDEX idx_payment_verification_transaction (transaction_id, created_at),
 FOREIGN KEY (transaction_id) REFERENCES transactions(id),
 FOREIGN KEY (admin_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE refunds (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 transaction_id BIGINT UNSIGNED NOT NULL,
 amount DECIMAL(12,2) NOT NULL,
 reason VARCHAR(500) NOT NULL,
 status ENUM('pending','paid','rejected') NOT NULL DEFAULT 'pending',
 proof_path VARCHAR(255) NULL,
 processed_by BIGINT UNSIGNED NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 processed_at DATETIME NULL,
 INDEX idx_refund_transaction (transaction_id),
 FOREIGN KEY (transaction_id) REFERENCES transactions(id),
 FOREIGN KEY (processed_by) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE booking_status_history (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 booking_id BIGINT UNSIGNED NOT NULL,
 old_status VARCHAR(40) NOT NULL,
 new_status VARCHAR(40) NOT NULL,
 actor_id BIGINT UNSIGNED NOT NULL,
 note VARCHAR(500) NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 INDEX idx_booking_status_history (booking_id, created_at),
 FOREIGN KEY (booking_id) REFERENCES bookings(id),
 FOREIGN KEY (actor_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE payment_audit_logs (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 transaction_id BIGINT UNSIGNED NULL,
 actor_id BIGINT UNSIGNED NOT NULL,
 event VARCHAR(60) NOT NULL,
 details VARCHAR(500) NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 INDEX idx_payment_audit_transaction (transaction_id, created_at),
 FOREIGN KEY (transaction_id) REFERENCES transactions(id),
 FOREIGN KEY (actor_id) REFERENCES users(id)
) ENGINE=InnoDB;
-- Allow one weekly settlement to cover multiple commission rows; legacy single-row settlements remain readable.
ALTER TABLE commission_settlements MODIFY commission_id BIGINT UNSIGNED NULL;
ALTER TABLE commission_settlement_items ADD KEY idx_settlement_item_commission_once (commission_id);
