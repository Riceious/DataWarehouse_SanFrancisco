/* ============================================================================
   BASE DE DATOS OPERACIONAL (OLTP)
   COLEGIO "SAN FRANCISCO DE LA TERCERA ORDEN FRANCISCANA"
   ============================================================================
   Motor:        SQL Server 2022
   Nivel:        Totalmente normalizado (3FN / BCNF donde aplica)
   Arquitectura: Modular por schemas
   Autor:        Equipo DataEdu
   ============================================================================
   ÍNDICE DE SCHEMAS
   ----------------------------------------------------------------------------
   seg   -> Seguridad y catálogos generales (países, ciudades, tipos)
   per   -> Personas (estudiantes, padres, docentes, personal)
   acad  -> Académico (cursos, materias, calificaciones, asistencia)
   fin   -> Financiero (pensiones, becas, pagos, facturación)
   trans -> Transporte escolar
   com   -> Comedor / Cafetería
   bib   -> Biblioteca
   sal   -> Salud / Enfermería
   ext   -> Actividades extracurriculares
   evt   -> Eventos institucionales
   inf   -> Infraestructura (edificios, aulas, recursos)
   comu  -> Comunicación (notificaciones, mensajería con padres)
   ============================================================================ */

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'OLTP_SanFrancisco')
    DROP DATABASE OLTP_SanFrancisco;
GO

CREATE DATABASE OLTP_SanFrancisco;
GO

USE OLTP_SanFrancisco;
GO

-- ============================================================================
-- CREACIÓN DE SCHEMAS (módulos)
-- ============================================================================
CREATE SCHEMA seg;     GO  -- Seguridad / catálogos generales
CREATE SCHEMA per;     GO  -- Personas
CREATE SCHEMA acad;    GO  -- Académico
CREATE SCHEMA fin;     GO  -- Financiero
CREATE SCHEMA trans;   GO  -- Transporte
CREATE SCHEMA com;     GO  -- Comedor
CREATE SCHEMA bib;     GO  -- Biblioteca
CREATE SCHEMA sal;     GO  -- Salud
CREATE SCHEMA ext;     GO  -- Extracurriculares
CREATE SCHEMA evt;     GO  -- Eventos
CREATE SCHEMA inf;     GO  -- Infraestructura
CREATE SCHEMA comu;    GO  -- Comunicación

-- (Nota: Se incluye toda la estructura documentada. En un entorno de producción, 
-- se debe ajustar las rutas de archivo de FILEGROWTH de acuerdo al hardware).

/* ============================================================================
   MÓDULO: seg (Seguridad y Catálogos Generales)
   ============================================================================ */

CREATE TABLE seg.Pais (
    id_pais         INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_pais     VARCHAR(80)     NOT NULL,
    codigo_iso      CHAR(3)         NOT NULL UNIQUE
);
GO

CREATE TABLE seg.Departamento (
    id_departamento INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_pais_fk      INT             NOT NULL REFERENCES seg.Pais(id_pais),
    nombre_departamento VARCHAR(80) NOT NULL
);
GO

CREATE TABLE seg.Ciudad (
    id_ciudad           INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_departamento_fk  INT             NOT NULL REFERENCES seg.Departamento(id_departamento),
    nombre_ciudad       VARCHAR(80)     NOT NULL
);
GO

CREATE TABLE seg.Direccion (
    id_direccion    INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_ciudad_fk    INT             NOT NULL REFERENCES seg.Ciudad(id_ciudad),
    calle_avenida   VARCHAR(150)    NOT NULL,
    numero          VARCHAR(20)     NULL,
    zona_barrio     VARCHAR(80)     NULL,
    referencia      VARCHAR(200)    NULL,
    latitud         DECIMAL(9,6)    NULL,
    longitud        DECIMAL(9,6)    NULL
);
GO

CREATE TABLE seg.TipoDocumento (
    id_tipo_documento   INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_tipo         VARCHAR(50)     NOT NULL
);
GO

CREATE TABLE seg.Sexo (
    id_sexo         TINYINT         NOT NULL PRIMARY KEY,
    descripcion     VARCHAR(20)     NOT NULL
);
GO

CREATE TABLE seg.TipoSangre (
    id_tipo_sangre  TINYINT         IDENTITY(1,1) NOT NULL PRIMARY KEY,
    descripcion     VARCHAR(5)      NOT NULL
);
GO

CREATE TABLE seg.Religion (
    id_religion     SMALLINT        IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_religion VARCHAR(60)     NOT NULL
);
GO

CREATE TABLE seg.Parentesco (
    id_parentesco   SMALLINT        IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_parentesco VARCHAR(40)   NOT NULL
);
GO

/* ============================================================================
   MÓDULO: per (Personas)
   ============================================================================ */

CREATE TABLE per.Persona (
    id_persona          INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_tipo_documento_fk INT            NOT NULL REFERENCES seg.TipoDocumento(id_tipo_documento),
    numero_documento    VARCHAR(20)     NOT NULL,
    nombres             VARCHAR(100)    NOT NULL,
    apellido_paterno    VARCHAR(60)     NOT NULL,
    apellido_materno    VARCHAR(60)     NULL,
    id_sexo_fk          TINYINT         NOT NULL REFERENCES seg.Sexo(id_sexo),
    fecha_nacimiento    DATE            NOT NULL,
    id_pais_nacimiento_fk INT           NULL REFERENCES seg.Pais(id_pais),
    id_direccion_fk     INT             NULL REFERENCES seg.Direccion(id_direccion),
    telefono_principal  VARCHAR(20)     NULL,
    telefono_secundario VARCHAR(20)     NULL,
    correo_electronico  VARCHAR(120)    NULL,
    id_tipo_sangre_fk   TINYINT         NULL REFERENCES seg.TipoSangre(id_tipo_sangre),
    id_religion_fk      SMALLINT        NULL REFERENCES seg.Religion(id_religion),
    foto_url            VARCHAR(255)    NULL,
    fecha_registro      DATETIME        NOT NULL DEFAULT GETDATE(),
    activo              BIT             NOT NULL DEFAULT 1,
    CONSTRAINT UQ_Persona_Documento UNIQUE (id_tipo_documento_fk, numero_documento)
);
GO

CREATE TABLE seg.Usuario (
    id_usuario          INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_persona_fk       INT             NOT NULL REFERENCES per.Persona(id_persona) UNIQUE,
    nombre_usuario      VARCHAR(50)     NOT NULL UNIQUE,
    contrasena_hash     VARBINARY(256)  NOT NULL,
    salt                VARBINARY(64)   NOT NULL,
    correo_institucional VARCHAR(120)   NOT NULL UNIQUE,
    ultimo_acceso       DATETIME        NULL,
    requiere_cambio_clave BIT           NOT NULL DEFAULT 1,
    bloqueado           BIT             NOT NULL DEFAULT 0,
    fecha_creacion      DATETIME        NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE seg.Rol (
    id_rol          INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_rol      VARCHAR(50)     NOT NULL UNIQUE,
    descripcion     VARCHAR(200)    NULL
);
GO

CREATE TABLE seg.UsuarioRol (
    id_usuario_fk   INT             NOT NULL REFERENCES seg.Usuario(id_usuario),
    id_rol_fk       INT             NOT NULL REFERENCES seg.Rol(id_rol),
    fecha_asignacion DATETIME       NOT NULL DEFAULT GETDATE(),
    PRIMARY KEY (id_usuario_fk, id_rol_fk)
);
GO

CREATE TABLE per.Estudiante (
    id_estudiante       INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_persona_fk       INT             NOT NULL REFERENCES per.Persona(id_persona) UNIQUE,
    codigo_estudiante   VARCHAR(20)     NOT NULL UNIQUE,
    fecha_ingreso_colegio DATE          NOT NULL,
    id_nacionalidad_fk  INT             NULL REFERENCES seg.Pais(id_pais),
    idioma_materno      VARCHAR(50)     NULL,
    observaciones_generales VARCHAR(500) NULL,
    estado              VARCHAR(20)     NOT NULL DEFAULT 'Activo' CHECK (estado IN ('Activo','Retirado','Egresado','Suspendido'))
);
GO

CREATE TABLE per.PadreTutor (
    id_padre_tutor      INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_persona_fk       INT             NOT NULL REFERENCES per.Persona(id_persona) UNIQUE,
    ocupacion           VARCHAR(100)    NULL,
    lugar_trabajo       VARCHAR(120)    NULL,
    telefono_trabajo    VARCHAR(20)     NULL,
    nivel_educativo     VARCHAR(50)     NULL,
    es_responsable_pago BIT             NOT NULL DEFAULT 0
);
GO

CREATE TABLE per.EstudianteTutor (
    id_estudiante_fk    INT             NOT NULL REFERENCES per.Estudiante(id_estudiante),
    id_padre_tutor_fk   INT             NOT NULL REFERENCES per.PadreTutor(id_padre_tutor),
    id_parentesco_fk    SMALLINT        NOT NULL REFERENCES seg.Parentesco(id_parentesco),
    vive_con_estudiante BIT             NOT NULL DEFAULT 1,
    es_contacto_emergencia BIT          NOT NULL DEFAULT 0,
    orden_contacto      TINYINT         NOT NULL DEFAULT 1,
    PRIMARY KEY (id_estudiante_fk, id_padre_tutor_fk)
);
GO

CREATE TABLE per.Cargo (
    id_cargo        INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_cargo    VARCHAR(80)     NOT NULL,
    es_docente      BIT             NOT NULL DEFAULT 0
);
GO

CREATE TABLE per.Personal (
    id_personal         INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_persona_fk       INT             NOT NULL REFERENCES per.Persona(id_persona) UNIQUE,
    codigo_empleado     VARCHAR(20)     NOT NULL UNIQUE,
    id_cargo_fk         INT             NOT NULL REFERENCES per.Cargo(id_cargo),
    fecha_contratacion  DATE            NOT NULL,
    fecha_cese          DATE            NULL,
    tipo_contrato       VARCHAR(30)     NOT NULL DEFAULT 'Indefinido',
    salario_base        DECIMAL(10,2)   NULL,
    turno               VARCHAR(10)     NULL,
    activo              BIT             NOT NULL DEFAULT 1
);
GO

CREATE TABLE per.Especialidad (
    id_especialidad     INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_especialidad VARCHAR(100)    NOT NULL
);
GO

CREATE TABLE per.PersonalEspecialidad (
    id_personal_fk      INT             NOT NULL REFERENCES per.Personal(id_personal),
    id_especialidad_fk  INT             NOT NULL REFERENCES per.Especialidad(id_especialidad),
    titulo_obtenido     VARCHAR(150)    NULL,
    institucion_emisora VARCHAR(150)    NULL,
    anio_obtencion      SMALLINT        NULL,
    PRIMARY KEY (id_personal_fk, id_especialidad_fk)
);
GO

/* ============================================================================
   MÓDULO: inf (Infraestructura)
   ============================================================================ */

CREATE TABLE inf.Pabellon (
    id_pabellon     INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_pabellon VARCHAR(60)     NOT NULL,
    numero_pisos    TINYINT         NULL,
    anio_construccion SMALLINT      NULL
);
GO

CREATE TABLE inf.TipoAmbiente (
    id_tipo_ambiente INT            IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_tipo      VARCHAR(60)    NOT NULL
);
GO

CREATE TABLE inf.Ambiente (
    id_ambiente         INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_pabellon_fk      INT             NOT NULL REFERENCES inf.Pabellon(id_pabellon),
    id_tipo_ambiente_fk INT             NOT NULL REFERENCES inf.TipoAmbiente(id_tipo_ambiente),
    nombre_ambiente     VARCHAR(60)     NOT NULL,
    piso                TINYINT         NULL,
    capacidad           SMALLINT        NULL,
    tiene_proyector     BIT             NOT NULL DEFAULT 0,
    tiene_aire_acond    BIT             NOT NULL DEFAULT 0,
    estado              VARCHAR(20)     NOT NULL DEFAULT 'Operativo'
);
GO

/* ============================================================================
   MÓDULO: acad (Académico)
   ============================================================================ */

CREATE TABLE acad.NivelEducativo (
    id_nivel        TINYINT         IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_nivel    VARCHAR(30)     NOT NULL,
    orden           TINYINT         NOT NULL
);
GO

CREATE TABLE acad.Gestion (
    id_gestion      INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    anio            SMALLINT        NOT NULL UNIQUE,
    nombre_gestion  VARCHAR(20)     NOT NULL,
    fecha_inicio    DATE            NOT NULL,
    fecha_fin       DATE            NOT NULL,
    estado          VARCHAR(20)     NOT NULL DEFAULT 'Planificada'
);
GO

CREATE TABLE acad.Periodo (
    id_periodo      INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_gestion_fk   INT             NOT NULL REFERENCES acad.Gestion(id_gestion),
    numero_periodo  TINYINT         NOT NULL,
    nombre_periodo  VARCHAR(30)     NOT NULL,
    fecha_inicio    DATE            NOT NULL,
    fecha_fin       DATE            NOT NULL,
    fecha_cierre_notas DATE         NULL,
    UNIQUE (id_gestion_fk, numero_periodo)
);
GO

CREATE TABLE acad.Grado (
    id_grado        INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_nivel_fk     TINYINT         NOT NULL REFERENCES acad.NivelEducativo(id_nivel),
    numero_grado    TINYINT         NOT NULL,
    nombre_grado    VARCHAR(30)     NOT NULL,
    UNIQUE (id_nivel_fk, numero_grado)
);
GO

CREATE TABLE acad.Curso (
    id_curso        INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_grado_fk     INT             NOT NULL REFERENCES acad.Grado(id_grado),
    id_gestion_fk   INT             NOT NULL REFERENCES acad.Gestion(id_gestion),
    paralelo        CHAR(2)         NOT NULL,
    turno           VARCHAR(10)     NOT NULL,
    id_ambiente_fk  INT             NULL REFERENCES inf.Ambiente(id_ambiente),
    id_personal_tutor_fk INT        NULL REFERENCES per.Personal(id_personal),
    capacidad_max   SMALLINT        NOT NULL DEFAULT 30,
    UNIQUE (id_grado_fk, id_gestion_fk, paralelo, turno)
);
GO

CREATE TABLE acad.AreaCurricular (
    id_area         INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_area     VARCHAR(80)     NOT NULL
);
GO

CREATE TABLE acad.Materia (
    id_materia      INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_area_fk      INT             NOT NULL REFERENCES acad.AreaCurricular(id_area),
    nombre_materia  VARCHAR(100)    NOT NULL,
    es_troncal      BIT             NOT NULL DEFAULT 1,
    es_idioma_extranjero BIT        NOT NULL DEFAULT 0
);
GO

CREATE TABLE acad.PlanEstudio (
    id_plan_estudio INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_grado_fk     INT             NOT NULL REFERENCES acad.Grado(id_grado),
    id_materia_fk   INT             NOT NULL REFERENCES acad.Materia(id_materia),
    horas_semana    TINYINT         NOT NULL DEFAULT 4,
    UNIQUE (id_grado_fk, id_materia_fk)
);
GO

CREATE TABLE acad.AsignacionDocente (
    id_asignacion   INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_curso_fk     INT             NOT NULL REFERENCES acad.Curso(id_curso),
    id_materia_fk   INT             NOT NULL REFERENCES acad.Materia(id_materia),
    id_personal_fk  INT             NOT NULL REFERENCES per.Personal(id_personal),
    UNIQUE (id_curso_fk, id_materia_fk)
);
GO

CREATE TABLE acad.BloqueHorario (
    id_bloque       INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_bloque   VARCHAR(20)     NOT NULL,
    hora_inicio     TIME            NOT NULL,
    hora_fin        TIME            NOT NULL
);
GO

CREATE TABLE acad.Horario (
    id_horario      INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_asignacion_fk INT            NOT NULL REFERENCES acad.AsignacionDocente(id_asignacion),
    dia_semana      TINYINT         NOT NULL CHECK (dia_semana BETWEEN 1 AND 7),
    id_bloque_fk    INT             NOT NULL REFERENCES acad.BloqueHorario(id_bloque),
    id_ambiente_fk  INT             NULL REFERENCES inf.Ambiente(id_ambiente)
);
GO

CREATE TABLE acad.Matricula (
    id_matricula        INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_estudiante_fk    INT             NOT NULL REFERENCES per.Estudiante(id_estudiante),
    id_curso_fk         INT             NOT NULL REFERENCES acad.Curso(id_curso),
    fecha_inscripcion   DATE            NOT NULL,
    es_estudiante_nuevo BIT             NOT NULL DEFAULT 0,
    estado              VARCHAR(20)     NOT NULL DEFAULT 'Activa',
    fecha_retiro        DATE            NULL,
    motivo_retiro       VARCHAR(150)    NULL,
    UNIQUE (id_estudiante_fk, id_curso_fk)
);
GO

CREATE TABLE acad.TipoEvaluacion (
    id_tipo_evaluacion INT           IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_tipo        VARCHAR(50)   NOT NULL,
    ponderacion_pct    DECIMAL(5,2)  NOT NULL DEFAULT 100.00
);
GO

CREATE TABLE acad.Evaluacion (
    id_evaluacion       INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_asignacion_fk    INT             NOT NULL REFERENCES acad.AsignacionDocente(id_asignacion),
    id_periodo_fk       INT             NOT NULL REFERENCES acad.Periodo(id_periodo),
    id_tipo_evaluacion_fk INT           NOT NULL REFERENCES acad.TipoEvaluacion(id_tipo_evaluacion),
    nombre_evaluacion   VARCHAR(150)    NOT NULL,
    fecha_evaluacion    DATE            NOT NULL,
    nota_maxima         DECIMAL(5,2)    NOT NULL DEFAULT 100.00
);
GO

CREATE TABLE acad.Calificacion (
    id_calificacion     BIGINT          IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_evaluacion_fk    INT             NOT NULL REFERENCES acad.Evaluacion(id_evaluacion),
    id_matricula_fk     INT             NOT NULL REFERENCES acad.Matricula(id_matricula),
    nota_obtenida       DECIMAL(5,2)    NOT NULL CHECK (nota_obtenida >= 0),
    observacion         VARCHAR(300)    NULL,
    fecha_registro      DATETIME        NOT NULL DEFAULT GETDATE(),
    UNIQUE (id_evaluacion_fk, id_matricula_fk)
);
GO

CREATE TABLE acad.PromedioBimestral (
    id_promedio         BIGINT          IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_matricula_fk     INT             NOT NULL REFERENCES acad.Matricula(id_matricula),
    id_asignacion_fk    INT             NOT NULL REFERENCES acad.AsignacionDocente(id_asignacion),
    id_periodo_fk       INT             NOT NULL REFERENCES acad.Periodo(id_periodo),
    nota_promedio       DECIMAL(5,2)    NOT NULL,
    aprobado            BIT             NOT NULL,
    fecha_calculo       DATETIME        NOT NULL DEFAULT GETDATE(),
    UNIQUE (id_matricula_fk, id_asignacion_fk, id_periodo_fk)
);
GO

CREATE TABLE acad.TipoAsistencia (
    id_tipo_asistencia  TINYINT         IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_tipo         VARCHAR(30)     NOT NULL,
    afecta_negativamente BIT            NOT NULL DEFAULT 0
);
GO

CREATE TABLE acad.Asistencia (
    id_asistencia       BIGINT          IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_matricula_fk     INT             NOT NULL REFERENCES acad.Matricula(id_matricula),
    fecha               DATE            NOT NULL,
    id_tipo_asistencia_fk TINYINT       NOT NULL REFERENCES acad.TipoAsistencia(id_tipo_asistencia),
    hora_registro       TIME            NULL,
    justificativo       VARCHAR(300)    NULL,
    id_personal_registra_fk INT         NULL REFERENCES per.Personal(id_personal),
    UNIQUE (id_matricula_fk, fecha)
);
GO

CREATE TABLE acad.TipoIncidenciaConducta (
    id_tipo_incidencia  INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_tipo         VARCHAR(80)     NOT NULL,
    es_positiva         BIT             NOT NULL DEFAULT 0,
    puntos              INT             NOT NULL DEFAULT 0
);
GO

CREATE TABLE acad.IncidenciaConducta (
    id_incidencia        BIGINT         IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_matricula_fk      INT            NOT NULL REFERENCES acad.Matricula(id_matricula),
    id_tipo_incidencia_fk INT           NOT NULL REFERENCES acad.TipoIncidenciaConducta(id_tipo_incidencia),
    id_personal_reporta_fk INT          NOT NULL REFERENCES per.Personal(id_personal),
    fecha                DATE           NOT NULL,
    descripcion          VARCHAR(500)   NOT NULL,
    accion_tomada        VARCHAR(300)   NULL,
    notificado_tutor     BIT            NOT NULL DEFAULT 0
);
GO

/* ============================================================================
   MÓDULO: fin (Financiero)
   ============================================================================ */

CREATE TABLE fin.ConceptoCobro (
    id_concepto         INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_concepto     VARCHAR(80)     NOT NULL,
    es_recurrente       BIT             NOT NULL DEFAULT 1
);
GO

CREATE TABLE fin.Tarifario (
    id_tarifa           INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_concepto_fk      INT             NOT NULL REFERENCES fin.ConceptoCobro(id_concepto),
    id_grado_fk         INT             NOT NULL REFERENCES acad.Grado(id_grado),
    id_gestion_fk       INT             NOT NULL REFERENCES acad.Gestion(id_gestion),
    monto               DECIMAL(10,2)   NOT NULL,
    moneda              CHAR(3)         NOT NULL DEFAULT 'BOB',
    UNIQUE (id_concepto_fk, id_grado_fk, id_gestion_fk)
);
GO

CREATE TABLE fin.TipoBeca (
    id_tipo_beca        INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_beca         VARCHAR(100)    NOT NULL,
    porcentaje_descuento DECIMAL(5,2)   NOT NULL CHECK (porcentaje_descuento BETWEEN 0 AND 100),
    requiere_aprobacion BIT             NOT NULL DEFAULT 1
);
GO

CREATE TABLE fin.BecaEstudiante (
    id_beca_estudiante  INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_estudiante_fk    INT             NOT NULL REFERENCES per.Estudiante(id_estudiante),
    id_tipo_beca_fk     INT             NOT NULL REFERENCES fin.TipoBeca(id_tipo_beca),
    id_gestion_fk       INT             NOT NULL REFERENCES acad.Gestion(id_gestion),
    fecha_otorgamiento  DATE            NOT NULL,
    id_personal_aprueba_fk INT          NULL REFERENCES per.Personal(id_personal),
    estado              VARCHAR(20)     NOT NULL DEFAULT 'Vigente',
    observaciones       VARCHAR(300)    NULL
);
GO

CREATE TABLE fin.Factura (
    id_factura          BIGINT          IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_estudiante_fk    INT             NOT NULL REFERENCES per.Estudiante(id_estudiante),
    id_padre_tutor_responsable_fk INT   NOT NULL REFERENCES per.PadreTutor(id_padre_tutor),
    numero_factura      VARCHAR(30)     NOT NULL UNIQUE,
    fecha_emision       DATE            NOT NULL,
    fecha_vencimiento   DATE            NOT NULL,
    monto_total         DECIMAL(10,2)   NOT NULL,
    monto_descuento     DECIMAL(10,2)   NOT NULL DEFAULT 0,
    monto_neto          DECIMAL(10,2)   NOT NULL,
    estado              VARCHAR(20)     NOT NULL DEFAULT 'Pendiente'
);
GO

CREATE TABLE fin.DetalleFactura (
    id_detalle_factura  BIGINT          IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_factura_fk       BIGINT          NOT NULL REFERENCES fin.Factura(id_factura),
    id_concepto_fk      INT             NOT NULL REFERENCES fin.ConceptoCobro(id_concepto),
    descripcion         VARCHAR(150)    NOT NULL,
    monto_unitario      DECIMAL(10,2)   NOT NULL,
    cantidad            SMALLINT        NOT NULL DEFAULT 1,
    subtotal            DECIMAL(10,2)   NOT NULL
);
GO

CREATE TABLE fin.MetodoPago (
    id_metodo_pago      INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_metodo       VARCHAR(40)     NOT NULL
);
GO

CREATE TABLE fin.Pago (
    id_pago             BIGINT         IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_factura_fk       BIGINT         NOT NULL REFERENCES fin.Factura(id_factura),
    id_metodo_pago_fk   INT            NOT NULL REFERENCES fin.MetodoPago(id_metodo_pago),
    fecha_pago          DATETIME       NOT NULL DEFAULT GETDATE(),
    monto_pagado        DECIMAL(10,2)  NOT NULL,
    numero_comprobante  VARCHAR(40)    NULL,
    id_personal_cobra_fk INT           NULL REFERENCES per.Personal(id_personal)
);
GO

/* ============================================================================
   MÓDULO: trans (Transporte Escolar)
   ============================================================================ */

CREATE TABLE trans.Vehiculo (
    id_vehiculo         INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    placa               VARCHAR(15)     NOT NULL UNIQUE,
    marca               VARCHAR(40)     NULL,
    modelo              VARCHAR(40)     NULL,
    anio_fabricacion    SMALLINT        NULL,
    capacidad_asientos  SMALLINT        NOT NULL,
    estado              VARCHAR(20)     NOT NULL DEFAULT 'Operativo'
);
GO

CREATE TABLE trans.Ruta (
    id_ruta             INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_ruta         VARCHAR(80)     NOT NULL,
    turno               VARCHAR(10)     NOT NULL,
    id_vehiculo_fk      INT             NOT NULL REFERENCES trans.Vehiculo(id_vehiculo),
    id_personal_chofer_fk INT           NOT NULL REFERENCES per.Personal(id_personal)
);
GO

CREATE TABLE trans.RutaAcompanante (
    id_ruta_fk          INT             NOT NULL REFERENCES trans.Ruta(id_ruta),
    id_personal_fk      INT             NOT NULL REFERENCES per.Personal(id_personal),
    PRIMARY KEY (id_ruta_fk, id_personal_fk)
);
GO

CREATE TABLE trans.Parada (
    id_parada           INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_ruta_fk          INT             NOT NULL REFERENCES trans.Ruta(id_ruta),
    id_direccion_fk     INT             NOT NULL REFERENCES seg.Direccion(id_direccion),
    orden               TINYINT         NOT NULL,
    hora_estimada       TIME            NOT NULL,
    UNIQUE (id_ruta_fk, orden)
);
GO

CREATE TABLE trans.SuscripcionTransporte (
    id_suscripcion      INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_estudiante_fk    INT             NOT NULL REFERENCES per.Estudiante(id_estudiante),
    id_parada_fk        INT             NOT NULL REFERENCES trans.Parada(id_parada),
    id_gestion_fk       INT             NOT NULL REFERENCES acad.Gestion(id_gestion),
    tipo_servicio       VARCHAR(20)     NOT NULL DEFAULT 'Ida y Vuelta',
    fecha_inicio        DATE            NOT NULL,
    fecha_fin           DATE            NULL,
    estado              VARCHAR(20)     NOT NULL DEFAULT 'Activa'
);
GO

CREATE TABLE trans.RegistroTransporte (
    id_registro_transporte BIGINT       IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_suscripcion_fk   INT             NOT NULL REFERENCES trans.SuscripcionTransporte(id_suscripcion),
    fecha               DATE            NOT NULL,
    abordo_ida          BIT             NOT NULL DEFAULT 0,
    abordo_vuelta       BIT             NOT NULL DEFAULT 0,
    hora_abordaje_ida   TIME            NULL,
    hora_abordaje_vuelta TIME           NULL,
    UNIQUE (id_suscripcion_fk, fecha)
);
GO

/* ============================================================================
   MÓDULO: com (Comedor / Cafetería)
   ============================================================================ */

CREATE TABLE com.TipoMenu (
    id_tipo_menu        INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_tipo         VARCHAR(50)     NOT NULL
);
GO

CREATE TABLE com.Menu (
    id_menu             INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_tipo_menu_fk     INT             NOT NULL REFERENCES com.TipoMenu(id_tipo_menu),
    fecha               DATE            NOT NULL,
    descripcion         VARCHAR(300)    NOT NULL,
    info_nutricional    VARCHAR(300)    NULL,
    contiene_alergenos  VARCHAR(200)    NULL,
    costo               DECIMAL(8,2)    NOT NULL
);
GO

CREATE TABLE com.RestriccionAlimentaria (
    id_restriccion      INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_restriccion  VARCHAR(80)     NOT NULL
);
GO

CREATE TABLE com.EstudianteRestriccion (
    id_estudiante_fk    INT             NOT NULL REFERENCES per.Estudiante(id_estudiante),
    id_restriccion_fk   INT             NOT NULL REFERENCES com.RestriccionAlimentaria(id_restriccion),
    observacion         VARCHAR(200)    NULL,
    PRIMARY KEY (id_estudiante_fk, id_restriccion_fk)
);
GO

CREATE TABLE com.SuscripcionComedor (
    id_suscripcion_comedor INT          IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_estudiante_fk    INT             NOT NULL REFERENCES per.Estudiante(id_estudiante),
    id_gestion_fk       INT             NOT NULL REFERENCES acad.Gestion(id_gestion),
    tipo_plan           VARCHAR(20)     NOT NULL DEFAULT 'Mensual',
    fecha_inicio        DATE            NOT NULL,
    fecha_fin           DATE            NULL,
    estado              VARCHAR(20)     NOT NULL DEFAULT 'Activa'
);
GO

CREATE TABLE com.ConsumoComedor (
    id_consumo          BIGINT          IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_suscripcion_comedor_fk INT       NOT NULL REFERENCES com.SuscripcionComedor(id_suscripcion_comedor),
    id_menu_fk          INT             NOT NULL REFERENCES com.Menu(id_menu),
    fecha               DATE            NOT NULL,
    consumido           BIT             NOT NULL DEFAULT 1
);
GO

/* ============================================================================
   MÓDULO: bib (Biblioteca)
   ============================================================================ */

CREATE TABLE bib.Categoria (
    id_categoria        INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_categoria    VARCHAR(80)     NOT NULL
);
GO

CREATE TABLE bib.Editorial (
    id_editorial        INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_editorial    VARCHAR(100)    NOT NULL
);
GO

CREATE TABLE bib.Autor (
    id_autor            INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_completo     VARCHAR(150)    NOT NULL,
    nacionalidad        VARCHAR(60)     NULL
);
GO

CREATE TABLE bib.Libro (
    id_libro            INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    isbn                VARCHAR(20)     NULL,
    titulo              VARCHAR(200)    NOT NULL,
    id_categoria_fk     INT             NOT NULL REFERENCES bib.Categoria(id_categoria),
    id_editorial_fk     INT             NULL REFERENCES bib.Editorial(id_editorial),
    anio_publicacion    SMALLINT        NULL,
    numero_paginas      SMALLINT        NULL
);
GO

CREATE TABLE bib.LibroAutor (
    id_libro_fk         INT             NOT NULL REFERENCES bib.Libro(id_libro),
    id_autor_fk         INT             NOT NULL REFERENCES bib.Autor(id_autor),
    PRIMARY KEY (id_libro_fk, id_autor_fk)
);
GO

CREATE TABLE bib.Ejemplar (
    id_ejemplar         INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_libro_fk         INT             NOT NULL REFERENCES bib.Libro(id_libro),
    codigo_inventario   VARCHAR(30)     NOT NULL UNIQUE,
    estado_fisico       VARCHAR(20)     NOT NULL DEFAULT 'Bueno',
    disponible          BIT             NOT NULL DEFAULT 1
);
GO

CREATE TABLE bib.Prestamo (
    id_prestamo         INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_ejemplar_fk      INT             NOT NULL REFERENCES bib.Ejemplar(id_ejemplar),
    id_estudiante_fk    INT             NULL REFERENCES per.Estudiante(id_estudiante),
    id_personal_fk      INT             NULL REFERENCES per.Personal(id_personal),
    fecha_prestamo      DATE            NOT NULL,
    fecha_devolucion_esperada DATE      NOT NULL,
    fecha_devolucion_real DATE          NULL,
    estado              VARCHAR(20)     NOT NULL DEFAULT 'Prestado',
    id_personal_atiende_fk INT          NOT NULL REFERENCES per.Personal(id_personal),
    CHECK ((id_estudiante_fk IS NOT NULL AND id_personal_fk IS NULL) OR (id_estudiante_fk IS NULL AND id_personal_fk IS NOT NULL))
);
GO

/* ============================================================================
   MÓDULO: sal (Salud / Enfermería)
   ============================================================================ */

CREATE TABLE sal.FichaMedica (
    id_ficha_medica     INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_estudiante_fk    INT             NOT NULL REFERENCES per.Estudiante(id_estudiante) UNIQUE,
    peso_kg             DECIMAL(5,2)    NULL,
    talla_cm            DECIMAL(5,2)    NULL,
    alergias_conocidas  VARCHAR(500)    NULL,
    medicacion_actual   VARCHAR(500)    NULL,
    contacto_emergencia VARCHAR(200)    NULL
);
GO

CREATE TABLE sal.CondicionMedica (
    id_condicion        INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_condicion    VARCHAR(100)    NOT NULL,
    tipo                VARCHAR(30)     NOT NULL
);
GO

CREATE TABLE sal.AtencionEnfermeria (
    id_atencion         INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_estudiante_fk    INT             NOT NULL REFERENCES per.Estudiante(id_estudiante),
    id_condicion_fk     INT             NOT NULL REFERENCES sal.CondicionMedica(id_condicion),
    id_personal_atiende_fk INT          NOT NULL REFERENCES per.Personal(id_personal),
    fecha_atencion      DATETIME        NOT NULL DEFAULT GETDATE(),
    sintomas            VARCHAR(500)    NOT NULL,
    tratamiento         VARCHAR(500)    NOT NULL,
    fue_derivado_hospital BIT           NOT NULL DEFAULT 0
);
GO

/* ============================================================================
   MÓDULO: ext (Actividades Extracurriculares)
   ============================================================================ */

CREATE TABLE ext.CategoriaActividad (
    id_categoria_actividad INT          IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_categoria    VARCHAR(60)     NOT NULL
);
GO

CREATE TABLE ext.ActividadExtracurricular (
    id_actividad        INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_categoria_actividad_fk INT       NOT NULL REFERENCES ext.CategoriaActividad(id_categoria_actividad),
    nombre_actividad    VARCHAR(100)    NOT NULL,
    id_personal_encargado_fk INT        NOT NULL REFERENCES per.Personal(id_personal),
    costo_adicional     DECIMAL(8,2)    NOT NULL DEFAULT 0.00
);
GO

CREATE TABLE ext.InscripcionActividad (
    id_inscripcion      INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_estudiante_fk    INT             NOT NULL REFERENCES per.Estudiante(id_estudiante),
    id_actividad_fk     INT             NOT NULL REFERENCES ext.ActividadExtracurricular(id_actividad),
    id_gestion_fk       INT             NOT NULL REFERENCES acad.Gestion(id_gestion),
    fecha_inscripcion   DATE            NOT NULL
);
GO

/* ============================================================================
   MÓDULO: evt (Eventos Institucionales)
   ============================================================================ */

CREATE TABLE evt.TipoEvento (
    id_tipo_evento      INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_tipo         VARCHAR(60)     NOT NULL
);
GO

CREATE TABLE evt.Evento (
    id_evento           INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_tipo_evento_fk   INT             NOT NULL REFERENCES evt.TipoEvento(id_tipo_evento),
    nombre_evento       VARCHAR(150)    NOT NULL,
    dirigido_a          VARCHAR(50)     NOT NULL,
    fecha_inicio        DATE            NOT NULL,
    fecha_fin           DATE            NOT NULL,
    lugar               VARCHAR(150)    NULL
);
GO

/* ============================================================================
   MÓDULO: comu (Comunicación)
   ============================================================================ */

CREATE TABLE comu.TipoComunicado (
    id_tipo_comunicado  INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre_tipo         VARCHAR(60)     NOT NULL
);
GO

CREATE TABLE comu.Comunicado (
    id_comunicado       INT             IDENTITY(1,1) NOT NULL PRIMARY KEY,
    id_tipo_comunicado_fk INT           NOT NULL REFERENCES comu.TipoComunicado(id_tipo_comunicado),
    titulo              VARCHAR(150)    NOT NULL,
    mensaje             VARCHAR(MAX)    NOT NULL,
    fecha_envio         DATETIME        NOT NULL DEFAULT GETDATE(),
    id_personal_remitente_fk INT        NOT NULL REFERENCES per.Personal(id_personal)
);
GO

-- Fin del script OLTP
