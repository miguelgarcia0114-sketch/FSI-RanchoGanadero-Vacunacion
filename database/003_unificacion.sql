-- 0003_unificacion.sql (revisada)
-- MariaDB 10.4 / MySQL 8.0; ejecutar despues de 001 y 002.
-- Punto de partida: vacunacion_rancho con usuarios y roles del proyecto.
-- No elimina tablas, registros de usuarios ni procedimientos de usuarios.
-- Si ya existe un esquema ganadero distinto, revisar antes de ejecutar.
-- Respaldar la base: el DDL hace commits implicitos.
USE vacunacion_rancho;
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS `laboratorios` (
  `id_laboratorio` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) NOT NULL,
  `pais_origen` varchar(60) NOT NULL,
  PRIMARY KEY (`id_laboratorio`),
  UNIQUE KEY `uq_laboratorios_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `potreros` (
  `id_potrero` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nombre` varchar(80) NOT NULL,
  `tipo` enum('Pastoreo','Engorda','Ordeña','Maternidad','Cuarentena') NOT NULL,
  `capacidad_cabezas` smallint(5) UNSIGNED NOT NULL,
  `superficie_ha` decimal(6,2) DEFAULT NULL,
  PRIMARY KEY (`id_potrero`),
  UNIQUE KEY `uq_potreros_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `vacunas` (
  `id_vacuna` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_laboratorio` int(10) UNSIGNED NOT NULL,
  `nombre_comercial` varchar(100) NOT NULL,
  `enfermedad_objetivo` varchar(100) NOT NULL,
  `especie_destino` enum('Bovino','Porcino','Ovino','Caprino','Equino','Multiespecie') NOT NULL DEFAULT 'Bovino',
  `dosis_ml` decimal(5,2) NOT NULL,
  `dosis_requeridas` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `intervalo_dias` smallint(5) UNSIGNED DEFAULT NULL,
  `dias_retiro_carne` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `dias_retiro_leche` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `temp_min_c` decimal(4,1) NOT NULL,
  `temp_max_c` decimal(4,1) NOT NULL,
  PRIMARY KEY (`id_vacuna`),
  KEY `idx_vacunas_laboratorio` (`id_laboratorio`),
  CONSTRAINT `fk_vacunas_laboratorios` FOREIGN KEY (`id_laboratorio`) REFERENCES `laboratorios` (`id_laboratorio`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `animales` (
  `id_animal` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_potrero` int(10) UNSIGNED NOT NULL,
  `arete_siniiga` varchar(20) NOT NULL,
  `nombre_apodo` varchar(60) DEFAULT NULL,
  `especie` enum('Bovino','Porcino','Ovino','Caprino','Equino') NOT NULL DEFAULT 'Bovino',
  `raza` varchar(60) NOT NULL,
  `sexo` enum('M','H') NOT NULL,
  `fecha_nacimiento` date NOT NULL,
  `peso_kg` decimal(6,2) DEFAULT NULL,
  `estado` enum('Activo','Vendido','Muerto','Cuarentena') NOT NULL DEFAULT 'Activo',
  `fotoa` LONGBLOB DEFAULT NULL,
  `observaciones` varchar(255) NOT NULL,
  PRIMARY KEY (`id_animal`),
  UNIQUE KEY `uq_animales_arete` (`arete_siniiga`),
  KEY `idx_animales_potrero` (`id_potrero`),
  CONSTRAINT `fk_animales_potreros` FOREIGN KEY (`id_potrero`) REFERENCES `potreros` (`id_potrero`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `lotes` (
  `id_lote` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_vacuna` int(10) UNSIGNED NOT NULL,
  `codigo_lote` varchar(40) NOT NULL,
  `fecha_fabricacion` date NOT NULL,
  `fecha_caducidad` date NOT NULL,
  `dosis_iniciales` int(10) UNSIGNED NOT NULL,
  `dosis_disponibles` int(10) UNSIGNED NOT NULL,
  `estado` enum('Activo','Agotado','Caducado','Cuarentena') NOT NULL DEFAULT 'Activo',
  PRIMARY KEY (`id_lote`),
  UNIQUE KEY `uq_lotes_vacuna_codigo` (`id_vacuna`, `codigo_lote`),
  KEY `idx_lotes_caducidad` (`fecha_caducidad`),
  CONSTRAINT `fk_lotes_vacunas` FOREIGN KEY (`id_vacuna`) REFERENCES `vacunas` (`id_vacuna`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `aplicaciones` (
  `id_aplicacion` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_animal` int(10) UNSIGNED NOT NULL,
  `id_lote` int(10) UNSIGNED NOT NULL,
  `id_usuario` INT NOT NULL,
  `numero_dosis` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `dosis_aplicada_ml` decimal(5,2) NOT NULL,
  `via_administracion` enum('Subcutánea','Intramuscular','Intranasal','Oral') NOT NULL,
  `fecha_aplicacion` datetime NOT NULL DEFAULT current_timestamp(),
  `proxima_dosis` date DEFAULT NULL,
  `fecha_fin_retiro` date DEFAULT NULL,
  `reaccion_adversa` text DEFAULT NULL,
  PRIMARY KEY (`id_aplicacion`),
  KEY `idx_aplicaciones_animal` (`id_animal`),
  KEY `idx_aplicaciones_lote` (`id_lote`),
  KEY `idx_aplicaciones_usuario` (`id_usuario`),
  KEY `idx_aplicaciones_fecha` (`fecha_aplicacion`),
  CONSTRAINT `fk_aplicaciones_animales` FOREIGN KEY (`id_animal`) REFERENCES `animales` (`id_animal`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_aplicaciones_lotes` FOREIGN KEY (`id_lote`) REFERENCES `lotes` (`id_lote`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_aplicaciones_usuarios` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Catalogos iniciales; no reemplazar filas existentes.
INSERT INTO `laboratorios` (`id_laboratorio`, `nombre`, `pais_origen`) VALUES
(1, 'Zoetis', 'Estados Unidos'),
(2, 'MSD Salud Animal', 'Países Bajos'),
(3, 'Virbac', 'Francia'),
(4, 'Boehringer Ingelheim', 'Alemania'),
(5, 'Lapisa', 'México')
ON DUPLICATE KEY UPDATE `id_laboratorio` = `laboratorios`.`id_laboratorio`;

INSERT INTO `potreros` (`id_potrero`, `nombre`, `tipo`, `capacidad_cabezas`, `superficie_ha`) VALUES
(1, 'Potrero El Mezquite', 'Pastoreo', 60, 24.50),
(2, 'Corral de Engorda Norte', 'Engorda', 45, 3.20),
(3, 'Establo de Ordeña Principal', 'Ordeña', 35, 1.80),
(4, 'Corral de Maternidad Sur', 'Maternidad', 20, 2.10),
(5, 'Corral de Aislamiento', 'Cuarentena', 10, 0.75)
ON DUPLICATE KEY UPDATE `id_potrero` = `potreros`.`id_potrero`;

INSERT INTO `vacunas` (`id_vacuna`, `id_laboratorio`, `nombre_comercial`, `enfermedad_objetivo`, `especie_destino`, `dosis_ml`, `dosis_requeridas`, `intervalo_dias`, `dias_retiro_carne`, `dias_retiro_leche`, `temp_min_c`, `temp_max_c`) VALUES
(1, 2, 'Bovilis Vista 5 SQ', 'Complejo Respiratorio Bovino (IBR/DVB)', 'Bovino', 2.00, 2, 21, 21, 0, 2.0, 8.0),
(2, 1, 'Ultrabac 7', 'Carbón sintomático y Clostridiosis', 'Bovino', 5.00, 2, 28, 21, 0, 2.0, 8.0),
(3, 5, 'Derri-Plus', 'Rabia paralítica bovina (Derriengue)', 'Multiespecie', 2.00, 1, 365, 21, 0, 2.0, 8.0),
(4, 3, 'RB-51', 'Brucelosis bovina', 'Bovino', 2.00, 1, NULL, 21, 0, 2.0, 8.0),
(5, 4, 'Ingelvac CircoFLEX', 'Circovirus porcino tipo 2', 'Porcino', 1.00, 1, NULL, 21, 0, 2.0, 8.0),
(6, 1, 'Cattlemaster Gold FP 5', 'Rinotraqueitis y Diarrea Viral Bovina', 'Bovino', 2.00, 2, 21, 21, 0, 2.0, 8.0)
ON DUPLICATE KEY UPDATE `id_vacuna` = `vacunas`.`id_vacuna`;

-- Vistas: respetar orden de FAdmin y conservar alias de las demas.
CREATE OR REPLACE SQL SECURITY INVOKER VIEW personal AS
SELECT u.id_usuario, u.nombre, u.usuario, r.nombre_rol, u.estado
FROM usuarios u
JOIN roles r ON r.id_rol = u.id_rol;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vista_en_retiro`  AS SELECT `a`.`arete_siniiga` AS `arete_siniiga`, ifnull(`a`.`nombre_apodo`,'Sin nombre') AS `animal`, `p`.`nombre` AS `potrero`, `v`.`nombre_comercial` AS `vacuna`, `ap`.`fecha_aplicacion` AS `fecha_aplicacion`, `ap`.`fecha_fin_retiro` AS `fecha_fin_retiro` FROM ((((`aplicaciones` `ap` join `animales` `a` on(`ap`.`id_animal` = `a`.`id_animal`)) join `potreros` `p` on(`a`.`id_potrero` = `p`.`id_potrero`)) join `lotes` `l` on(`ap`.`id_lote` = `l`.`id_lote`)) join `vacunas` `v` on(`l`.`id_vacuna` = `v`.`id_vacuna`)) WHERE `ap`.`fecha_fin_retiro` >= curdate() ;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vista_historial_vacunas`  AS SELECT `a`.`arete_siniiga` AS `arete_siniiga`, ifnull(`a`.`nombre_apodo`,'Sin nombre') AS `animal`, `a`.`especie` AS `especie`, `p`.`nombre` AS `potrero`, `v`.`nombre_comercial` AS `vacuna`, `v`.`enfermedad_objetivo` AS `enfermedad_objetivo`, `l`.`codigo_lote` AS `codigo_lote`, `ap`.`numero_dosis` AS `numero_dosis`, `ap`.`dosis_aplicada_ml` AS `dosis_aplicada_ml`, `ap`.`via_administracion` AS `via_administracion`, `ap`.`fecha_aplicacion` AS `fecha_aplicacion`, `ap`.`proxima_dosis` AS `proxima_dosis`, `u`.`nombre` AS `veterinario` FROM (((((`aplicaciones` `ap` join `animales` `a` on(`ap`.`id_animal` = `a`.`id_animal`)) join `potreros` `p` on(`a`.`id_potrero` = `p`.`id_potrero`)) join `lotes` `l` on(`ap`.`id_lote` = `l`.`id_lote`)) join `vacunas` `v` on(`l`.`id_vacuna` = `v`.`id_vacuna`)) join `usuarios` `u` on(`ap`.`id_usuario` = `u`.`id_usuario`)) ;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vista_inventario_lotes`  AS SELECT `l`.`id_lote` AS `id_lote`, `v`.`nombre_comercial` AS `vacuna`, `lab`.`nombre` AS `laboratorio`, `v`.`especie_destino` AS `especie_destino`, `l`.`codigo_lote` AS `codigo_lote`, `l`.`dosis_disponibles` AS `dosis_disponibles`, `l`.`fecha_caducidad` AS `fecha_caducidad`, to_days(`l`.`fecha_caducidad`) - to_days(curdate()) AS `dias_para_caducar`, `l`.`estado` AS `estado` FROM ((`lotes` `l` join `vacunas` `v` on(`l`.`id_vacuna` = `v`.`id_vacuna`)) join `laboratorios` `lab` on(`v`.`id_laboratorio` = `lab`.`id_laboratorio`)) ;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW `vista_ocupacion_potreros`  AS SELECT `p`.`id_potrero` AS `id_potrero`, `p`.`nombre` AS `potrero`, `p`.`tipo` AS `tipo`, `p`.`capacidad_cabezas` AS `capacidad_cabezas`, count(`a`.`id_animal`) AS `animales_activos`, CAST(`p`.`capacidad_cabezas` AS SIGNED) - CAST(count(`a`.`id_animal`) AS SIGNED) AS `espacios_libres` FROM (`potreros` `p` left join `animales` `a` on(`p`.`id_potrero` = `a`.`id_potrero` and `a`.`estado` = 'Activo')) GROUP BY `p`.`id_potrero`, `p`.`nombre`, `p`.`tipo`, `p`.`capacidad_cabezas` ;

-- Rutinas ganaderas: mismas firmas de Conexion2.ejecutarCRUD.
-- Las tres rutinas de usuarios de 002 se dejan intactas.
DROP PROCEDURE IF EXISTS gestionar_animal;
DROP PROCEDURE IF EXISTS gestionar_vacuna;
DELIMITER $$
CREATE PROCEDURE `gestionar_animal` (IN `p_accion` VARCHAR(10), IN `p_id_animal` INT UNSIGNED, IN `p_id_potrero` INT UNSIGNED, IN `p_arete` VARCHAR(20), IN `p_nombre_apodo` VARCHAR(60), IN `p_especie` VARCHAR(10), IN `p_raza` VARCHAR(60), IN `p_sexo` CHAR(1), IN `p_fecha_nac` DATE, IN `p_peso_kg` DOUBLE, IN `p_estado` VARCHAR(10), IN `p_fotoa` LONGBLOB, IN `p_observaciones` VARCHAR(255), OUT `p_resultado` INT, OUT `p_mensaje` VARCHAR(200))   BEGIN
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
            VALUES (NULLIF(p_id_animal, 0), p_id_potrero, p_arete, p_nombre_apodo, p_especie, p_raza, p_sexo,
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

DELIMITER $$
CREATE PROCEDURE `gestionar_vacuna` (IN `p_accion` VARCHAR(10), IN `p_id_vacuna` INT UNSIGNED, IN `p_id_laboratorio` INT UNSIGNED, IN `p_nombre` VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_enfermedad` VARCHAR(100), IN `p_especie` VARCHAR(12), IN `p_dosis_ml` DOUBLE, IN `p_dosis_req` INT, IN `p_intervalo` INT, IN `p_retiro_carne` INT, IN `p_retiro_leche` INT, IN `p_temp_min` DOUBLE, IN `p_temp_max` DOUBLE, OUT `p_resultado` INT, OUT `p_mensaje` VARCHAR(200))   BEGIN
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
            VALUES (NULLIF(p_id_vacuna, 0), p_id_laboratorio, p_nombre, p_enfermedad, p_especie,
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


SHOW TABLES;
SELECT * FROM personal;
