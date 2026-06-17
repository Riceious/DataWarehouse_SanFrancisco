/* ============================================================================
   BASE DE DATOS OPERACIONAL (OLTP)
   COLEGIO "SAN FRANCISCO DE LA TERCERA ORDEN FRANCISCANA"
   ============================================================================
   Motor:        SQL Server 2019+
   Nivel:        Totalmente normalizado (3FN / BCNF donde aplica)
   Convención:   CamelCase (PascalCase para Tablas, camelCase para columnas)
   ============================================================================ */

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'OltpSanFrancisco')
    DROP DATABASE OltpSanFrancisco;
GO

-- Creación simple para evitar errores de permisos en disco
CREATE DATABASE OltpSanFrancisco;
GO

USE OltpSanFrancisco;
GO

-- ============================================================================
-- CREACIÓN DE SCHEMAS
-- ============================================================================
CREATE SCHEMA seg;
GO
CREATE SCHEMA per;
GO
CREATE SCHEMA acad;
GO
CREATE SCHEMA fin;
GO
CREATE SCHEMA trans;
GO
CREATE SCHEMA com;
GO
CREATE SCHEMA bib;
GO
CREATE SCHEMA sal;
GO
CREATE SCHEMA ext;
GO
CREATE SCHEMA evt;
GO
CREATE SCHEMA inf;
GO
CREATE SCHEMA comu;
GO

-- (Se incluye parcialmente el modelo provisto en el volcado de datos inicial)

CREATE TABLE seg.Pais (
    idPais INT IDENTITY(1,1) NOT NULL,
    nombrePais VARCHAR(80) NOT NULL,
    codigoIso CHAR(3) NOT NULL,
    CONSTRAINT PkPais PRIMARY KEY (idPais),
    CONSTRAINT UqPaisIso UNIQUE (codigoIso)
);
GO
-- Este script es un respaldo parcial del DDL original.
