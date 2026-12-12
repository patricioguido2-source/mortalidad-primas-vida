-- Script 05: función de prima, procedimiento transaccional de emisión e índices
USE Actuarial_Vida;

DROP FUNCTION IF EXISTS prima_anual_unitaria;
DELIMITER //
CREATE FUNCTION prima_anual_unitaria(p_edad INT, p_tipo VARCHAR(20), p_plazo INT)
RETURNS DOUBLE
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_mx, v_nx, v_mf, v_nf DOUBLE;
    SELECT Mx, Nx INTO v_mx, v_nx FROM vista_conmutacion WHERE edad = p_edad;
    IF p_tipo = 'VIDA_ENTERA' THEN
        RETURN v_mx / v_nx;
    END IF;
    SELECT Mx, Nx INTO v_mf, v_nf FROM vista_conmutacion WHERE edad = p_edad + p_plazo;
    RETURN (v_mx - v_mf) / (v_nx - v_nf);
END //

DROP PROCEDURE IF EXISTS emitir_poliza //
CREATE PROCEDURE emitir_poliza(
    IN p_id_asegurado INT, IN p_tipo VARCHAR(20), IN p_plazo INT,
    IN p_edad INT, IN p_suma DECIMAL(14,2))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    INSERT INTO polizas_vida (id_asegurado, tipo, plazo, edad_emision, suma_asegurada,
                              prima_anual_neta, fecha_emision)
    VALUES (p_id_asegurado, p_tipo, p_plazo, p_edad, p_suma,
            ROUND(p_suma * prima_anual_unitaria(p_edad, p_tipo, p_plazo), 4), CURRENT_DATE());
    COMMIT;
END //
DELIMITER ;

-- Rellena la prima de las pólizas existentes y emite una nueva
UPDATE polizas_vida
SET prima_anual_neta = ROUND(suma_asegurada * prima_anual_unitaria(edad_emision, tipo, plazo), 4)
WHERE prima_anual_neta IS NULL;

CALL emitir_poliza(2, 'TEMPORAL', 10, 40, 750000);
-- CALL emitir_poliza(2, 'TEMPORAL', NULL, 40, 750000);  -- falla el CHECK => ROLLBACK

SELECT id_poliza, tipo, plazo, edad_emision, suma_asegurada, prima_anual_neta FROM polizas_vida;

-- Índices para consultas por póliza/asegurado
CREATE INDEX idx_polizas_asegurado ON polizas_vida(id_asegurado);
CREATE INDEX idx_polizas_tipo_edad ON polizas_vida(tipo, edad_emision);
