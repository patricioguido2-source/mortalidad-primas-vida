-- Proyecto 2: Mortalidad y primas de seguros de vida (MySQL 8.0)
-- Script 01: esquema
DROP DATABASE IF EXISTS Actuarial_Vida;
CREATE DATABASE Actuarial_Vida CHARACTER SET utf8mb4;
USE Actuarial_Vida;

-- Parámetros técnicos (una sola fila): tasa de interés técnica y raíz de la tabla
CREATE TABLE parametros (
    id            TINYINT PRIMARY KEY,
    tasa_interes  DECIMAL(6,5) NOT NULL,
    radix         INT NOT NULL,
    CHECK (id = 1),
    CHECK (tasa_interes >= 0),
    CHECK (radix > 0)
);

-- Probabilidad de muerte q_x entre la edad x y x+1
CREATE TABLE tabla_mortalidad (
    edad TINYINT UNSIGNED PRIMARY KEY,
    qx   DECIMAL(12,10) NOT NULL,
    CHECK (qx >= 0 AND qx <= 1)
);

CREATE TABLE asegurados (
    id_asegurado     INT AUTO_INCREMENT PRIMARY KEY,
    nombre           VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL
);

CREATE TABLE polizas_vida (
    id_poliza         INT AUTO_INCREMENT PRIMARY KEY,
    id_asegurado      INT NOT NULL,
    tipo              ENUM('VIDA_ENTERA','TEMPORAL') NOT NULL,
    plazo             TINYINT UNSIGNED NULL,
    edad_emision      TINYINT UNSIGNED NOT NULL,
    suma_asegurada    DECIMAL(14,2) NOT NULL,
    prima_anual_neta  DECIMAL(14,4) NULL,
    fecha_emision     DATE NOT NULL,
    FOREIGN KEY (id_asegurado) REFERENCES asegurados(id_asegurado),
    FOREIGN KEY (edad_emision) REFERENCES tabla_mortalidad(edad),
    CHECK (suma_asegurada > 0),
    CHECK ((tipo = 'TEMPORAL' AND plazo IS NOT NULL AND plazo > 0)
        OR (tipo = 'VIDA_ENTERA' AND plazo IS NULL))
);
