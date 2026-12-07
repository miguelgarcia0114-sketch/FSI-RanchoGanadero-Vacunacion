-- ============================================================================
--  Procedimiento almacenado para el CRUD de VACUNAS
--  Base de datos: vacunacion_rancho
--
--  Se usa desde Java con Conexion2.ejecutarCRUD("gestionar_vacuna", valores)
--  Los dos ultimos parametros (OUT) son los que regresa ejecutarCRUD:
--      p_resultado = 1 (todo bien)  /  0 (hubo un problema)
--      p_mensaje   = texto que se le muestra al usuario
--
--  Acciones:  'INSERT'  'UPDATE'  'DELETE'
-- ============================================================================

USE vacunacion_rancho;

DROP PROCEDURE IF EXISTS gestionar_vacuna;

DELIMITER $$

CREATE PROCEDURE gestionar_vacuna(
    IN  p_accion          VARCHAR(10),
    IN  p_id_vacuna       INT UNSIGNED,
    IN  p_id_laboratorio  INT UNSIGNED,
    IN  p_nombre          VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
    IN  p_enfermedad      VARCHAR(100),
    IN  p_especie         VARCHAR(12),
    IN  p_dosis_ml        DOUBLE,
    IN  p_dosis_req       INT,
    IN  p_intervalo       INT,
    IN  p_retiro_carne    INT,
    IN  p_retiro_leche    INT,
    IN  p_temp_min        DOUBLE,
    IN  p_temp_max        DOUBLE,
    OUT p_resultado       INT,
    OUT p_mensaje         VARCHAR(200)
)
BEGIN
    -- Cualquier error inesperado de MySQL/MariaDB regresa estado 0
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_resultado = 0;
        SET p_mensaje   = 'No se pudo completar la operación en la base de datos';
    END;

    SET p_resultado = 0;
    SET p_mensaje   = '';

    IF p_accion = 'INSERT' THEN

        IF EXISTS (SELECT 1 FROM vacunas WHERE id_vacuna = p_id_vacuna) THEN
            SET p_mensaje = 'Ya existe una vacuna con ese ID';
        ELSEIF NOT EXISTS (SELECT 1 FROM laboratorios WHERE id_laboratorio = p_id_laboratorio) THEN
            SET p_mensaje = 'El laboratorio indicado no existe';
        ELSEIF EXISTS (SELECT 1 FROM vacunas
                       WHERE nombre_comercial = p_nombre AND id_laboratorio = p_id_laboratorio) THEN
            SET p_mensaje = 'Ya existe una vacuna con ese nombre comercial en ese laboratorio';
        ELSE
            INSERT INTO vacunas (id_vacuna, id_laboratorio, nombre_comercial, enfermedad_objetivo, especie_destino,
                                 dosis_ml, dosis_requeridas, intervalo_dias, dias_retiro_carne, dias_retiro_leche,
                                 temp_min_c, temp_max_c)
            VALUES (p_id_vacuna, p_id_laboratorio, p_nombre, p_enfermedad, p_especie,
                    p_dosis_ml, p_dosis_req, p_intervalo, p_retiro_carne, p_retiro_leche,
                    p_temp_min, p_temp_max);
            SET p_resultado = 1;
            SET p_mensaje   = 'Vacuna registrada correctamente';
        END IF;

    ELSEIF p_accion = 'UPDATE' THEN

        IF NOT EXISTS (SELECT 1 FROM vacunas WHERE id_vacuna = p_id_vacuna) THEN
            SET p_mensaje = 'La vacuna no existe';
        ELSEIF NOT EXISTS (SELECT 1 FROM laboratorios WHERE id_laboratorio = p_id_laboratorio) THEN
            SET p_mensaje = 'El laboratorio indicado no existe';
        ELSEIF EXISTS (SELECT 1 FROM vacunas
                       WHERE nombre_comercial = p_nombre AND id_laboratorio = p_id_laboratorio
                         AND id_vacuna <> p_id_vacuna) THEN
            SET p_mensaje = 'Ese nombre comercial ya pertenece a otra vacuna de ese laboratorio';
        ELSE
            UPDATE vacunas
               SET id_laboratorio      = p_id_laboratorio,
                   nombre_comercial    = p_nombre,
                   enfermedad_objetivo = p_enfermedad,
                   especie_destino     = p_especie,
                   dosis_ml            = p_dosis_ml,
                   dosis_requeridas    = p_dosis_req,
                   intervalo_dias      = p_intervalo,
                   dias_retiro_carne   = p_retiro_carne,
                   dias_retiro_leche   = p_retiro_leche,
                   temp_min_c          = p_temp_min,
                   temp_max_c          = p_temp_max
             WHERE id_vacuna = p_id_vacuna;
            SET p_resultado = 1;
            SET p_mensaje   = 'Vacuna actualizada correctamente';
        END IF;

    ELSEIF p_accion = 'DELETE' THEN

        IF NOT EXISTS (SELECT 1 FROM vacunas WHERE id_vacuna = p_id_vacuna) THEN
            SET p_mensaje = 'La vacuna no existe';
        ELSEIF EXISTS (SELECT 1 FROM lotes WHERE id_vacuna = p_id_vacuna) THEN
            SET p_mensaje = 'No se puede borrar: la vacuna tiene lotes registrados';
        ELSE
            DELETE FROM vacunas WHERE id_vacuna = p_id_vacuna;
            SET p_resultado = 1;
            SET p_mensaje   = 'Vacuna borrada correctamente';
        END IF;

    ELSE
        SET p_mensaje = 'Acción no válida';
    END IF;
END$$

DELIMITER ;
