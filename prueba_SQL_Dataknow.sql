#PUNTO UNO#
CREATE DATABASE meteorologia;

USE meteorologia;

CREATE TABLE clima (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    localidad VARCHAR(100) NOT NULL,
    pais VARCHAR(50) NOT NULL DEFAULT 'Colombia',
    tempCelsius DECIMAL(5,2) NOT NULL,
    fechaHora DATETIME NOT NULL,
    coberturaNubes VARCHAR (20) CHECK (coberturaNubes IN ('Minima','Parcial','Total')) NOT NULL,
    indiceUv DECIMAL (4 , 2),
    presionAtmosferica DECIMAL (7 , 2),
    velocidadVientoNudos DECIMAL (5 , 2),
    
    CONSTRAINT uk_localidad_fecha UNIQUE (localidad, fechaHora)
);

INSERT INTO clima (
    localidad,
    tempCelsius,
    fechaHora,
    coberturaNubes,
    indiceUv,
    presionAtmosferica,
    velocidadVientoNudos
)
VALUES
('Bogota', 19, '2025-01-01 08:00:00', 'Parcial', 3.5, 1012.2, 9.5),
('Bogota', 20, '2025-01-20 08:00:00', 'Parcial', 7.5, 1012.3, 12.4),
('Bogota', 22, '2025-02-15 09:00:00', 'Parcial', 8.0, 1011.8, 10.2),
('Bogota', 25, '2025-03-10 10:00:00', 'Total', 9.3, 1010.5, 15.1),
('Bogota', 18, '2026-01-01 07:00:00', 'Total', 3.2, 1012.5, 10.0),
('Medellin', 23, '2024-05-01 08:00:00', 'Parcial', 5.5, 1007.2, 8.5),
('Medellin', 28, '2024-01-20 07:30:00', 'Minima', 10.0, 1008.9, 8.4),
('Medellin', 24, '2025-10-01 09:00:00', 'Minima', 6.0, 1006.8, 7.8),
('Medellin', 22, '2025-11-25 07:00:00', 'Total', 5.2, 1007.5, 9.0),
('Medellin', 22, '2026-01-06 07:00:00', 'Total', 5.2, 1007.5, 9.0),
('Medellin', 25, '2026-01-01 08:40:00', 'Parcial', 11.2, 1007.5, 9.0),
('Envigado', 22, '2024-09-01 08:00:00', 'Total', 5.3, 1007.5, 8.0),
('Envigado', 21, '2025-01-01 07:00:00', 'Parcial', 5.0, 1007.8, 8.2),
('Envigado', 20, '2025-12-01 12:00:00', 'Total', 5.2, 1007.5, 9.0),
('Sabaneta', 28, '2024-03-01 09:00:00', 'Total', 11.5, 1010.5, 5.0),
('Sabaneta', 20, '2025-05-01 07:00:00', 'Minima', 4.8, 1008.0, 7.5),
('Sabaneta', 30, '2026-01-01 05:00:00', 'Minima', 9.2, 1007.5, 9.0),
('Sabaneta', 21, '2026-01-11 08:00:00', 'Parcial', 5.1, 1007.7, 7.9),
('Cali', 28, '2025-02-21 07:00:00', 'Minima', 7.0, 1009.5, 12.0),
('Cali', 29, '2026-01-15 08:00:00', 'Parcial', 7.2, 1009.0, 11.5),
('Barranquilla', 31, '2024-11-15 08:00:00', 'Total', 8.3, 1010.0, 12.5),
('Barranquilla', 30, '2025-10-01 07:00:00', 'Total', 8.0, 1010.5, 13.0),
('Cartagena', 33, '2025-02-01 08:00:00', 'Total', 8.8, 1010.8, 10.5),
('Cartagena', 32, '2026-02-10 07:00:00', 'Parcial', 8.5, 1011.0, 11.0);

SHOW TABLES;

SELECT * FROM clima;

#PUNTO DOS# 
/*OPCIÓN 1 — Indexación Estratégica*/
CREATE INDEX idx_localidad_fecha
ON clima(localidad, fechaHora);

SELECT *
FROM clima
WHERE fechaHora BETWEEN '2025-01-01' AND '2025-02-21';

/*OPCIÓN 2 — Particionamiento por Fecha*/

ALTER TABLE clima
PARTITION BY RANGE (YEAR(fechaHora)) (
    PARTITION p2024 VALUES LESS THAN (2025),
    PARTITION p2025 VALUES LESS THAN (2026),
    PARTITION pMax VALUES LESS THAN MAXVALUE
);

/*OPCIÓN 3 — Separación en Modelo Dimensional*/

CREATE TABLE dim_localidad (
    id INT AUTO_INCREMENT PRIMARY KEY,
    localidad VARCHAR(100),
    pais VARCHAR(100),
	#esta parte del codifgo va en la tabla principal#
	localidad_id INT,
	FOREIGN KEY (localidad_id) REFERENCES localidad(id)
);

#PUNTO TRES#

/*CREACION DE TABLA*/
CREATE TABLE clima_diario_f (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    localidad VARCHAR(100) NOT NULL,
    pais VARCHAR(100) NOT NULL,
    fecha DATE NOT NULL,
    temperatura_f DECIMAL(6,2) NOT NULL,
    cobertura_nubes VARCHAR (20) CHECK (cobertura_nubes IN ('Minima','Parcial','Total')) NOT NULL,
    indice_uv DECIMAL(4,2),
    presion_atmosferica DECIMAL(7,2),
    velocidad_viento_nudos DECIMAL(5,2),
    
    UNIQUE(localidad, fecha)
);

SHOW TABLES;

INSERT INTO clima_diario_f (
    localidad,
    pais,
    fecha,
    temperatura_f,
    cobertura_nubes,
    indice_uv,
    presion_atmosferica,
    velocidad_viento_nudos
)
SELECT 
    localidad,
    pais,
    DATE(fechaHora) AS fecha,
    ROUND((AVG(tempCelsius) * 9/5) + 32, 2) AS temperatura_f,
    MAX(coberturaNubes),
    AVG(indiceUv),
    AVG(presionAtmosferica),
    AVG(velocidadVientoNudos)
FROM clima
GROUP BY localidad, DATE(fechaHora);

SELECT * FROM clima_diario_f;

#PUNTO CUATRO#
/*AGREGAR COLUMNA*/

ALTER TABLE clima
ADD COLUMN delta_temp_c DECIMAL(6,2);

SELECT * FROM clima;

UPDATE clima c
JOIN (
    SELECT 
        id,
        tempCelsius -
        LAG(tempCelsius) OVER (
            PARTITION BY localidad
            ORDER BY fechaHora
        ) AS delta
    FROM clima
) t ON c.id = t.id
SET c.delta_temp_c = t.delta;

SELECT * FROM clima;

ALTER TABLE clima_diario_f
ADD COLUMN delta_temp_f DECIMAL(6,2);

SELECT * FROM clima_diario_f;

UPDATE clima_diario_f cd
JOIN (
    SELECT 
        id,
        temperatura_f -
        LAG(temperatura_f) OVER (
            PARTITION BY localidad
            ORDER BY fecha
        ) AS delta
    FROM clima_diario_f
) t ON cd.id = t.id
SET cd.delta_temp_f = t.delta;

SELECT * FROM clima_diario_f;