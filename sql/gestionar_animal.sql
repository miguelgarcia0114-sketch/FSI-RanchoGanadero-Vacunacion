-- ============================================================================
--  Procedimiento almacenado para el CRUD de ANIMALES
--  Base de datos: vacunacion_rancho
--
--  Se usa desde Java con Conexion2.ejecutarCRUD("gestionar_animal", valores)
--  Los dos ultimos parametros (OUT) son los que regresa ejecutarCRUD:
--      p_resultado = 1 (todo bien)  /  0 (hubo un problema)
--      p_mensaje   = texto que se le muestra al usuario
--
--  Acciones:  'INSERT'  'UPDATE'  'DELETE'
-- ============================================================================

USE vacunacion_rancho;

DROP PROCEDURE IF EXISTS gestionar_animal;

DELIMITER $$

CREATE PROCEDURE gestionar_animal(
    IN  p_accion        VARCHAR(10),
    IN  p_id_animal     INT UNSIGNED,
    IN  p_id_potrero    INT UNSIGNED,
    IN  p_arete         VARCHAR(20),
    IN  p_nombre_apodo  VARCHAR(60),
    IN  p_especie       VARCHAR(10),
    IN  p_raza          VARCHAR(60),
    IN  p_sexo          CHAR(1),
    IN  p_fecha_nac     DATE,
    IN  p_peso_kg       DOUBLE,
    IN  p_estado        VARCHAR(10),
    IN  p_fotoa         LONGBLOB,
    IN  p_observaciones VARCHAR(255),
    OUT p_resultado     INT,
    OUT p_mensaje       VARCHAR(200)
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

        IF EXISTS (SELECT 1 FROM animales WHERE id_animal = p_id_animal) THEN
            SET p_mensaje = 'Ya existe un animal con ese ID';
        ELSEIF EXISTS (SELECT 1 FROM animales WHERE arete_siniiga = p_arete) THEN
            SET p_mensaje = 'Ya existe un animal con ese arete SINIIGA';
        ELSEIF NOT EXISTS (SELECT 1 FROM potreros WHERE id_potrero = p_id_potrero) THEN
            SET p_mensaje = 'El potrero indicado no existe';
        ELSE
            INSERT INTO animales (id_animal, id_potrero, arete_siniiga, nombre_apodo, especie, raza, sexo,
                                  fecha_nacimiento, peso_kg, estado, fotoa, observaciones)
            VALUES (p_id_animal, p_id_potrero, p_arete, p_nombre_apodo, p_especie, p_raza, p_sexo,
                    p_fecha_nac, p_peso_kg, p_estado, p_fotoa, p_observaciones);
            SET p_resultado = 1;
            SET p_mensaje   = 'Animal registrado correctamente';
        END IF;

    ELSEIF p_accion = 'UPDATE' THEN

        IF NOT EXISTS (SELECT 1 FROM animales WHERE id_animal = p_id_animal) THEN
            SET p_mensaje = 'El animal no existe';
        ELSEIF EXISTS (SELECT 1 FROM animales
                       WHERE arete_siniiga = p_arete AND id_animal <> p_id_animal) THEN
            SET p_mensaje = 'Ese arete SINIIGA ya pertenece a otro animal';
        ELSEIF NOT EXISTS (SELECT 1 FROM potreros WHERE id_potrero = p_id_potrero) THEN
            SET p_mensaje = 'El potrero indicado no existe';
        ELSE
            -- Si no se manda foto nueva (NULL) se conserva la que ya tenía
            UPDATE animales
               SET id_potrero       = p_id_potrero,
                   arete_siniiga    = p_arete,
                   nombre_apodo     = p_nombre_apodo,
                   especie          = p_especie,
                   raza             = p_raza,
                   sexo             = p_sexo,
                   fecha_nacimiento = p_fecha_nac,
                   peso_kg          = p_peso_kg,
                   estado           = p_estado,
                   fotoa            = IFNULL(p_fotoa, fotoa),
                   observaciones    = p_observaciones
             WHERE id_animal = p_id_animal;
            SET p_resultado = 1;
            SET p_mensaje   = 'Animal actualizado correctamente';
        END IF;

    ELSEIF p_accion = 'DELETE' THEN

        IF NOT EXISTS (SELECT 1 FROM animales WHERE id_animal = p_id_animal) THEN
            SET p_mensaje = 'El animal no existe';
        ELSEIF EXISTS (SELECT 1 FROM aplicaciones WHERE id_animal = p_id_animal) THEN
            SET p_mensaje = 'No se puede borrar: el animal tiene vacunas aplicadas registradas';
        ELSE
            DELETE FROM animales WHERE id_animal = p_id_animal;
            SET p_resultado = 1;
            SET p_mensaje   = 'Animal borrado correctamente';
        END IF;

    ELSE
        SET p_mensaje = 'Acción no válida';
    END IF;
END$$

DELIMITER ;
