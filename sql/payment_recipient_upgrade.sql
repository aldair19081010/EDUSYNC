-- Snapshot del receptor del recibo interno y auditoría mediante payment_audit_log.
-- Ejecutar una sola vez en la base de datos local antes de probar el cambio.
ALTER TABLE payment_operations
    ADD COLUMN IF NOT EXISTS recipient_name VARCHAR(200) NULL AFTER remarks,
    ADD COLUMN IF NOT EXISTS recipient_document VARCHAR(30) NULL AFTER recipient_name,
    ADD COLUMN IF NOT EXISTS recipient_address VARCHAR(255) NULL AFTER recipient_document,
    ADD COLUMN IF NOT EXISTS recipient_type VARCHAR(20) NULL AFTER recipient_address,
    ADD COLUMN IF NOT EXISTS recipient_updated_at DATETIME NULL AFTER recipient_type,
    ADD COLUMN IF NOT EXISTS recipient_updated_by INT NULL AFTER recipient_updated_at;
