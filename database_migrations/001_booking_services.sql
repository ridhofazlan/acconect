-- Jalankan satu kali pada database ACConnect yang sudah berisi data.
-- Pesanan lama dimasukkan sebagai satu item layanan; data harga historis tetap dipertahankan.
CREATE TABLE IF NOT EXISTS booking_services (
 booking_id BIGINT UNSIGNED NOT NULL,
 service_id BIGINT UNSIGNED NOT NULL,
 service_name VARCHAR(100) NOT NULL,
 unit_price DECIMAL(12,2) NOT NULL,
 PRIMARY KEY (booking_id, service_id),
 FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE,
 FOREIGN KEY (service_id) REFERENCES service_categories(id),
 INDEX idx_booking_services_service (service_id)
) ENGINE=InnoDB;

INSERT IGNORE INTO booking_services (booking_id, service_id, service_name, unit_price)
SELECT b.id, b.service_id, sc.name, b.service_price
FROM bookings b
JOIN service_categories sc ON sc.id=b.service_id;