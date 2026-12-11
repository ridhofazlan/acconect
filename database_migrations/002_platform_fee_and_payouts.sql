-- Jalankan satu kali pada database ACConnect yang sudah digunakan.
ALTER TABLE technician_profiles
 ADD COLUMN bank_name VARCHAR(100) NULL,
 ADD COLUMN bank_account_name VARCHAR(120) NULL,
 ADD COLUMN bank_account_number VARCHAR(60) NULL,
 ADD COLUMN payout_method ENUM('bank','qris') NOT NULL DEFAULT 'bank';

UPDATE technician_profiles
SET payout_method='qris'
WHERE qris_image IS NOT NULL AND bank_account_number IS NULL;

ALTER TABLE bookings
 ADD COLUMN service_fee DECIMAL(12,2) NOT NULL DEFAULT 0 AFTER service_price,
 ADD COLUMN customer_completed_at DATETIME NULL AFTER updated_at,
 ADD COLUMN technician_completed_at DATETIME NULL AFTER customer_completed_at;

UPDATE bookings
SET customer_completed_at=COALESCE(updated_at,created_at),
    technician_completed_at=COALESCE(updated_at,created_at)
WHERE status='completed';

CREATE TABLE IF NOT EXISTS payment_settings (
 id TINYINT UNSIGNED PRIMARY KEY,
 acconnect_qris_image VARCHAR(255) NULL,
 updated_by BIGINT UNSIGNED NULL,
 updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 FOREIGN KEY (updated_by) REFERENCES users(id)
) ENGINE=InnoDB;
INSERT IGNORE INTO payment_settings (id) VALUES (1);

CREATE TABLE IF NOT EXISTS technician_payouts (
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