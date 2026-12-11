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
