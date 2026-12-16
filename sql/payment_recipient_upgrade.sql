-- Snapshot del receptor del recibo interno y auditoría mediante payment_audit_log.
-- Ejecutar una sola vez en la base de datos local antes de probar el cambio.
ALTER TABLE payment_operations
    ADD COLUMN IF NOT EXISTS recipient_name VARCHAR(200) NULL AFTER remarks,
    ADD COLUMN IF NOT EXISTS recipient_document VARCHAR(30) NULL AFTER recipient_name,
    ADD COLUMN IF NOT EXISTS recipient_address VARCHAR(255) NULL AFTER recipient_document,
    ADD COLUMN IF NOT EXISTS recipient_type VARCHAR(20) NULL AFTER recipient_address,
    ADD COLUMN IF NOT EXISTS recipient_updated_at DATETIME NULL AFTER recipient_type,
    ADD COLUMN IF NOT EXISTS recipient_updated_by INT NULL AFTER recipient_updated_at;

-- Congela el receptor que corresponde a los recibos existentes al momento
-- de la migración. Los cambios posteriores se realizan desde el historial.
UPDATE payment_operations po
INNER JOIN student s ON s.id=po.student_id
SET
    po.recipient_name = COALESCE(
        NULLIF(TRIM(CONCAT_WS(' ', NULLIF(TRIM(s.tutor1_nombre), ''), NULLIF(TRIM(s.tutor1_apellido), ''))), ''),
        NULLIF(TRIM(CONCAT_WS(' ', NULLIF(TRIM(s.tutor2_nombre), ''), NULLIF(TRIM(s.tutor2_apellido), ''))), ''),
        s.name
    ),
    po.recipient_document = CASE
        WHEN NULLIF(TRIM(CONCAT_WS(' ', NULLIF(TRIM(s.tutor1_nombre), ''), NULLIF(TRIM(s.tutor1_apellido), ''))), '') IS NOT NULL THEN s.tutor1_dni
        WHEN NULLIF(TRIM(CONCAT_WS(' ', NULLIF(TRIM(s.tutor2_nombre), ''), NULLIF(TRIM(s.tutor2_apellido), ''))), '') IS NOT NULL THEN s.tutor2_dni
        ELSE s.id_no
    END,
    po.recipient_address = CASE
        WHEN NULLIF(TRIM(CONCAT_WS(' ', NULLIF(TRIM(s.tutor1_nombre), ''), NULLIF(TRIM(s.tutor1_apellido), ''))), '') IS NOT NULL THEN s.tutor1_direccion
        WHEN NULLIF(TRIM(CONCAT_WS(' ', NULLIF(TRIM(s.tutor2_nombre), ''), NULLIF(TRIM(s.tutor2_apellido), ''))), '') IS NOT NULL THEN s.tutor2_direccion
        ELSE NULL
    END,
    po.recipient_type = CASE
        WHEN NULLIF(TRIM(CONCAT_WS(' ', NULLIF(TRIM(s.tutor1_nombre), ''), NULLIF(TRIM(s.tutor1_apellido), ''))), '') IS NOT NULL THEN 'tutor1'
        WHEN NULLIF(TRIM(CONCAT_WS(' ', NULLIF(TRIM(s.tutor2_nombre), ''), NULLIF(TRIM(s.tutor2_apellido), ''))), '') IS NOT NULL THEN 'tutor2'
        ELSE 'student'
    END
WHERE po.recipient_name IS NULL OR TRIM(po.recipient_name) = '';
