DELIMITER $$

CREATE PROCEDURE insertar_usuario(
	IN p_nombre VARCHAR(255),
    IN p_usuario VARCHAR(20),
    IN p_contrasena VARCHAR(16),
    IN p_id_rol INT,
    IN p_estado VARCHAR(20)
)

BEGIN 
	INSERT INTO usuarios(nombre, usuario, contrasena, id_rol, estado) 
    VALUES(p_nombre, p_usuario, p_contrasena, p_id_rol, p_estado);
END$$
DELIMITER ;

DELIMITER $$

CREATE PROCEDURE eliminar_usuario(
	IN p_id_usuario INT
)

BEGIN

DELETE FROM usuarios WHERE id_usuario = p_id_usuario;

END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE actualizar_usuario(
    IN p_id_usuario INT,
	IN p_nombre VARCHAR(255),
    IN p_usuario VARCHAR(20),
    IN p_contrasena VARCHAR(16),
    IN p_id_rol INT,
    IN p_estado VARCHAR(20)
)
BEGIN 

UPDATE usuarios
SET nombre = p_nombre,
	usuario = p_usuario,
    contrasena = IF(p_contrasena = '', contrasena, p_contrasena),
    id_rol = p_id_rol,
    estado = p_estado
WHERE id_usuario = p_id_usuario;

END$$
DELIMITER ;