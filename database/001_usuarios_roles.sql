CREATE TABLE roles (
    id_rol INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    nombre_rol VARCHAR(45) NOT NULL UNIQUE
);

CREATE TABLE usuarios (
    id_usuario INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(255) NOT NULL,
    usuario VARCHAR(20) NOT NULL UNIQUE,
    contrasena VARCHAR(16) NOT NULL,
    id_rol INT NOT NULL,
    estado VARCHAR(20) NOT NULL DEFAULT 'activo',

    CONSTRAINT fk_usuarios_rol
        FOREIGN KEY (id_rol) REFERENCES roles(id_rol)
);

INSERT INTO roles (nombre_rol) VALUES
    ('Administrador'),
    ('Veterinario'),
    ('Visitante');

INSERT INTO usuarios
    (nombre, usuario, contrasena, id_rol, estado)
VALUES
    ('Alejandro Guzmán', 'admin', 'admin', 1, 'activo'),
    ('Carlos Mendoza', 'carlos', 'carlos123', 2, 'activo'),
    ('Mariana Torres', 'mariana', 'mariana123', 2, 'activo'),
    ('José Ramírez', 'jose', 'jose123', 3, 'activo'),
    ('Pedro Hernández', 'pedro', 'pedro123', 3, 'activo'),
    ('Luis Martínez', 'luis', 'luis123', 3, 'inactivo');

CREATE OR REPLACE VIEW personal AS
    SELECT id_usuario, nombre, nombre_rol
    FROM usuarios
    JOIN roles ON usuarios.id_rol = roles.id_rol;