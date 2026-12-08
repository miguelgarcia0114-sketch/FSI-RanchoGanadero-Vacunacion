-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 08-12-2026 a las 07:13:31
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `vacunas`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `gestionar_vacuna` (IN `p_accion` VARCHAR(10), IN `p_id_vacuna` INT UNSIGNED, IN `p_id_laboratorio` INT UNSIGNED, IN `p_nombre` VARCHAR(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci, IN `p_enfermedad` VARCHAR(100), IN `p_especie` VARCHAR(12), IN `p_dosis_ml` DOUBLE, IN `p_dosis_req` INT, IN `p_intervalo` INT, IN `p_retiro_carne` INT, IN `p_retiro_leche` INT, IN `p_temp_min` DOUBLE, IN `p_temp_max` DOUBLE, OUT `p_resultado` INT, OUT `p_mensaje` VARCHAR(200))   BEGIN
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

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `laboratorios`
--

CREATE TABLE `laboratorios` (
  `id_laboratorio` int(10) UNSIGNED NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `pais_origen` varchar(60) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `laboratorios`
--

INSERT INTO `laboratorios` (`id_laboratorio`, `nombre`, `pais_origen`) VALUES
(1, 'Zoetis', 'Estados Unidos'),
(2, 'MSD Salud Animal', 'Países Bajos'),
(3, 'Virbac', 'Francia'),
(4, 'Boehringer Ingelheim', 'Alemania'),
(5, 'Lapisa', 'México');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id_usuario` int(10) UNSIGNED NOT NULL,
  `nom_usr` varchar(50) NOT NULL,
  `nip` varchar(50) NOT NULL,
  `rol` enum('administrador','veterinario','visitante') NOT NULL DEFAULT 'visitante',
  `estado` enum('Activo','Inactivo') NOT NULL DEFAULT 'Activo'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id_usuario`, `nom_usr`, `nip`, `rol`, `estado`) VALUES
(1, 'admin', '1234', 'administrador', 'Activo'),
(2, 'vet', '1234', 'veterinario', 'Activo'),
(3, 'visita', '1234', 'visitante', 'Activo');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `vacunas`
--

CREATE TABLE `vacunas` (
  `id_vacuna` int(10) UNSIGNED NOT NULL,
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
  `temp_max_c` decimal(4,1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `vacunas`
--

INSERT INTO `vacunas` (`id_vacuna`, `id_laboratorio`, `nombre_comercial`, `enfermedad_objetivo`, `especie_destino`, `dosis_ml`, `dosis_requeridas`, `intervalo_dias`, `dias_retiro_carne`, `dias_retiro_leche`, `temp_min_c`, `temp_max_c`) VALUES
(1, 2, 'Bovilis Vista 5 SQ', 'Complejo Respiratorio Bovino (IBR/DVB)', 'Bovino', 2.00, 2, 21, 21, 0, 2.0, 8.0),
(2, 1, 'Ultrabac 7', 'Carbón sintomático y Clostridiosis', 'Bovino', 5.00, 2, 28, 21, 0, 2.0, 8.0),
(3, 5, 'Derri-Plus', 'Rabia paralítica bovina (Derriengue)', 'Multiespecie', 2.00, 1, 365, 21, 0, 2.0, 8.0),
(4, 3, 'RB-51', 'Brucelosis bovina', 'Bovino', 2.00, 1, NULL, 21, 0, 2.0, 8.0),
(5, 4, 'Ingelvac CircoFLEX', 'Circovirus porcino tipo 2', 'Porcino', 1.00, 1, NULL, 21, 0, 2.0, 8.0),
(6, 1, 'Cattlemaster Gold FP 5', 'Rinotraqueitis y Diarrea Viral Bovina', 'Bovino', 2.00, 2, 21, 21, 0, 2.0, 8.0);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `laboratorios`
--
ALTER TABLE `laboratorios`
  ADD PRIMARY KEY (`id_laboratorio`),
  ADD UNIQUE KEY `uq_laboratorios_nombre` (`nombre`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `uq_usuarios_nom_usr` (`nom_usr`);

--
-- Indices de la tabla `vacunas`
--
ALTER TABLE `vacunas`
  ADD PRIMARY KEY (`id_vacuna`),
  ADD KEY `idx_vacunas_laboratorio` (`id_laboratorio`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `laboratorios`
--
ALTER TABLE `laboratorios`
  MODIFY `id_laboratorio` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id_usuario` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `vacunas`
--
ALTER TABLE `vacunas`
  MODIFY `id_vacuna` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `vacunas`
--
ALTER TABLE `vacunas`
  ADD CONSTRAINT `fk_vacunas_laboratorios` FOREIGN KEY (`id_laboratorio`) REFERENCES `laboratorios` (`id_laboratorio`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
