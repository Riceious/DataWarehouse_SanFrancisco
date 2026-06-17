/* ============================================================================
   BASE DE DATOS ANALÍTICA (DATA WAREHOUSE)
   COLEGIO "SAN FRANCISCO DE LA TERCERA ORDEN FRANCISCANA"
   ============================================================================
   Motor:        SQL Server 2022
   Arquitectura: Star Schema (Kimball)
   Modelo:       Multidimensional
   ============================================================================ */

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'DW_ColegioSanFrancisco')
    DROP DATABASE DW_ColegioSanFrancisco;
GO

CREATE DATABASE DW_ColegioSanFrancisco;
GO

USE DW_ColegioSanFrancisco;
GO

-- ============================================================================
-- CREACIÓN DE SCHEMAS
-- ============================================================================
CREATE SCHEMA dim;       GO  -- Dimensiones Conformes (Compartidas)
CREATE SCHEMA factAcad;  GO  -- Datamart Académico
CREATE SCHEMA factFin;   GO  -- Datamart Financiero
CREATE SCHEMA factTrans; GO  -- Datamart Transporte
CREATE SCHEMA factCom;   GO  -- Datamart Comedor
CREATE SCHEMA factBib;   GO  -- Datamart Biblioteca
CREATE SCHEMA factSal;   GO  -- Datamart Salud
CREATE SCHEMA factExt;   GO  -- Datamart Extracurricular
CREATE SCHEMA factEvt;   GO  -- Datamart Eventos
CREATE SCHEMA factComu;  GO  -- Datamart Comunicación
CREATE SCHEMA ctl;       GO  -- Tablas de Control ETL

-- ============================================================================
-- DIMENSIONES CONFORMES (SCHEMA dim)
-- ============================================================================

CREATE TABLE dim.DimTiempo (
    idTiempoSk          INT             NOT NULL PRIMARY KEY, -- Formato YYYYMMDD
    Fecha               DATE            NOT NULL,
    Anio                SMALLINT        NOT NULL,
    Trimestre           TINYINT         NOT NULL,
    Mes                 TINYINT         NOT NULL,
    NombreMes           VARCHAR(15)     NOT NULL,
    DiaDelMes           TINYINT         NOT NULL,
    DiaDeLaSemana       TINYINT         NOT NULL,
    NombreDia           VARCHAR(15)     NOT NULL,
    EsFinDeSemana       BIT             NOT NULL
);
GO

CREATE TABLE dim.DimEstudiante (
    idEstudianteSk      INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idEstudianteNk      INT             NOT NULL,
    codigoEstudiante    VARCHAR(20)     NOT NULL,
    nombreCompleto      VARCHAR(200)    NOT NULL,
    sexo                VARCHAR(20)     NOT NULL,
    fechaNacimiento     DATE            NOT NULL,
    nacionalidad        VARCHAR(80)     NULL,
    -- SCD Tipo 2
    FechaInicioVigencia DATE            NOT NULL,
    FechaFinVigencia    DATE            NULL,
    EsVigente           BIT             NOT NULL DEFAULT 1
);
GO

CREATE TABLE dim.DimPadreTutor (
    idPadreTutorSk      INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idPadreTutorNk      INT             NOT NULL,
    nombreCompleto      VARCHAR(200)    NOT NULL,
    ocupacion           VARCHAR(100)    NULL,
    esResponsablePago   BIT             NOT NULL,
    telefono            VARCHAR(20)     NULL,
    correoElectronico   VARCHAR(120)    NULL
);
GO

CREATE TABLE dim.DimPersonal (
    idPersonalSk        INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idPersonalNk        INT             NOT NULL,
    codigoEmpleado      VARCHAR(20)     NOT NULL,
    nombreCompleto      VARCHAR(200)    NOT NULL,
    cargo               VARCHAR(80)     NOT NULL,
    esDocente           BIT             NOT NULL,
    especialidad        VARCHAR(100)    NULL,
    turno               VARCHAR(10)     NULL,
    fechaContratacion   DATE            NOT NULL,
    activo              BIT             NOT NULL
);
GO

CREATE TABLE dim.DimCurso (
    idCursoSk           INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idCursoNk           INT             NOT NULL,
    nivel               VARCHAR(20)     NOT NULL,
    grado               TINYINT         NOT NULL,
    nombreGrado         VARCHAR(30)     NOT NULL,
    paralelo            CHAR(2)         NOT NULL,
    turno               VARCHAR(10)     NOT NULL,
    descripcionCurso    VARCHAR(50)     NOT NULL,
    capacidadMaxima     SMALLINT        NOT NULL
);
GO

CREATE TABLE dim.DimMateria (
    idMateriaSk         INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idMateriaNk         INT             NOT NULL,
    nombreMateria       VARCHAR(100)    NOT NULL,
    area                VARCHAR(80)     NOT NULL,
    esTroncal           BIT             NOT NULL,
    esIdiomaExtranjero  BIT             NOT NULL
);
GO

-- ============================================================================
-- DIMENSIONES ESPECÍFICAS Y TABLAS DE HECHOS: ACADÉMICO (SCHEMA factAcad)
-- ============================================================================

CREATE TABLE factAcad.DimTipoEvaluacion (
    idTipoEvaluacionSk  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idTipoEvaluacionNk  INT             NOT NULL,
    nombreTipo          VARCHAR(50)     NOT NULL,
    ponderacionPct      DECIMAL(5,2)    NOT NULL
);
GO

CREATE TABLE factAcad.DimTipoAsistencia (
    idTipoAsistenciaSk  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idTipoAsistenciaNk  TINYINT         NOT NULL,
    nombreTipo          VARCHAR(30)     NOT NULL,
    afectaNegativamente BIT             NOT NULL
);
GO

CREATE TABLE factAcad.FactRendimiento (
    idTiempoSk          INT             NOT NULL,
    idEstudianteSk      INT             NOT NULL,
    idCursoSk           INT             NOT NULL,
    idMateriaSk         INT             NOT NULL,
    idPersonalDocenteSk INT             NOT NULL,
    idTipoEvaluacionSk  INT             NOT NULL,
    
    notaObtenida        DECIMAL(5,2)    NOT NULL,
    notaMaxima          DECIMAL(5,2)    NOT NULL,
    aprobado            BIT             NOT NULL,
    
    CONSTRAINT FK_FactRend_Tiempo FOREIGN KEY (idTiempoSk) REFERENCES dim.DimTiempo(idTiempoSk),
    CONSTRAINT FK_FactRend_Estudiante FOREIGN KEY (idEstudianteSk) REFERENCES dim.DimEstudiante(idEstudianteSk),
    CONSTRAINT FK_FactRend_Curso FOREIGN KEY (idCursoSk) REFERENCES dim.DimCurso(idCursoSk),
    CONSTRAINT FK_FactRend_Materia FOREIGN KEY (idMateriaSk) REFERENCES dim.DimMateria(idMateriaSk),
    CONSTRAINT FK_FactRend_Docente FOREIGN KEY (idPersonalDocenteSk) REFERENCES dim.DimPersonal(idPersonalSk),
    CONSTRAINT FK_FactRend_TipoEval FOREIGN KEY (idTipoEvaluacionSk) REFERENCES factAcad.DimTipoEvaluacion(idTipoEvaluacionSk)
);
GO
CREATE CLUSTERED COLUMNSTORE INDEX CCI_FactRendimiento ON factAcad.FactRendimiento;
GO

CREATE TABLE factAcad.FactAsistencia (
    idTiempoMesSk       INT             NOT NULL, -- FK a un dimTiempo o mes específico
    idEstudianteSk      INT             NOT NULL,
    idCursoSk           INT             NOT NULL,
    
    diasPresentes       SMALLINT        NOT NULL,
    diasAusentes        SMALLINT        NOT NULL,
    diasAtraso          SMALLINT        NOT NULL,
    tasaAsistencia      DECIMAL(5,2)    NOT NULL,
    enRiesgo            BIT             NOT NULL,
    
    CONSTRAINT FK_FactAsist_Estudiante FOREIGN KEY (idEstudianteSk) REFERENCES dim.DimEstudiante(idEstudianteSk),
    CONSTRAINT FK_FactAsist_Curso FOREIGN KEY (idCursoSk) REFERENCES dim.DimCurso(idCursoSk)
);
GO
CREATE CLUSTERED COLUMNSTORE INDEX CCI_FactAsistencia ON factAcad.FactAsistencia;
GO

-- ============================================================================
-- DIMENSIONES ESPECÍFICAS Y TABLAS DE HECHOS: FINANCIERO (SCHEMA factFin)
-- ============================================================================

CREATE TABLE factFin.DimConceptoCobro (
    idConceptoCobroSk   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idConceptoCobroNk   INT             NOT NULL,
    nombreConcepto      VARCHAR(80)     NOT NULL,
    esRecurrente        BIT             NOT NULL
);
GO

CREATE TABLE factFin.DimMetodoPago (
    idMetodoPagoSk      INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idMetodoPagoNk      INT             NOT NULL,
    nombreMetodo        VARCHAR(40)     NOT NULL
);
GO

CREATE TABLE factFin.DimTipoBeca (
    idTipoBecaSk        INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idTipoBecaNk        INT             NOT NULL,
    nombreBeca          VARCHAR(100)    NOT NULL,
    porcentajeDescuento DECIMAL(5,2)    NOT NULL
);
GO

CREATE TABLE factFin.FactFacturacionYPago (
    idTiempoSk          INT             NOT NULL,
    idEstudianteSk      INT             NOT NULL,
    idPadreTutorSk      INT             NOT NULL,
    idConceptoCobroSk   INT             NOT NULL,
    idMetodoPagoSk      INT             NOT NULL,
    idTipoBecaSk        INT             NOT NULL, -- ID default si no hay beca
    
    montoGenerado       DECIMAL(10,2)   NOT NULL,
    montoDescuento      DECIMAL(10,2)   NOT NULL,
    montoPagado         DECIMAL(10,2)   NOT NULL,
    diasMora            INT             NOT NULL DEFAULT 0,
    pagadoATiempo       BIT             NOT NULL,
    
    CONSTRAINT FK_FactFin_Tiempo FOREIGN KEY (idTiempoSk) REFERENCES dim.DimTiempo(idTiempoSk),
    CONSTRAINT FK_FactFin_Estudiante FOREIGN KEY (idEstudianteSk) REFERENCES dim.DimEstudiante(idEstudianteSk),
    CONSTRAINT FK_FactFin_Padre FOREIGN KEY (idPadreTutorSk) REFERENCES dim.DimPadreTutor(idPadreTutorSk),
    CONSTRAINT FK_FactFin_Concepto FOREIGN KEY (idConceptoCobroSk) REFERENCES factFin.DimConceptoCobro(idConceptoCobroSk),
    CONSTRAINT FK_FactFin_Metodo FOREIGN KEY (idMetodoPagoSk) REFERENCES factFin.DimMetodoPago(idMetodoPagoSk),
    CONSTRAINT FK_FactFin_Beca FOREIGN KEY (idTipoBecaSk) REFERENCES factFin.DimTipoBeca(idTipoBecaSk)
);
GO
CREATE CLUSTERED COLUMNSTORE INDEX CCI_FactFacturacionYPago ON factFin.FactFacturacionYPago;
GO

-- ============================================================================
-- DIMENSIONES ESPECÍFICAS Y TABLAS DE HECHOS: TRANSPORTE (SCHEMA factTrans)
-- ============================================================================

CREATE TABLE factTrans.DimVehiculo (
    idVehiculoSk        INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idVehiculoNk        INT             NOT NULL,
    placa               VARCHAR(15)     NOT NULL,
    marca               VARCHAR(40)     NULL,
    capacidadAsientos   SMALLINT        NOT NULL
);
GO

CREATE TABLE factTrans.DimRuta (
    idRutaSk            INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idRutaNk            INT             NOT NULL,
    nombreRuta          VARCHAR(80)     NOT NULL,
    turno               VARCHAR(10)     NOT NULL,
    idVehiculoFk        INT             NOT NULL,
    idPersonalChoferFk  INT             NOT NULL,
    
    CONSTRAINT FK_DimRuta_Vehiculo FOREIGN KEY (idVehiculoFk) REFERENCES factTrans.DimVehiculo(idVehiculoSk),
    CONSTRAINT FK_DimRuta_Chofer FOREIGN KEY (idPersonalChoferFk) REFERENCES dim.DimPersonal(idPersonalSk)
);
GO

CREATE TABLE factTrans.FactUsoTransporte (
    idTiempoSk          INT             NOT NULL,
    idEstudianteSk      INT             NOT NULL,
    idRutaSk            INT             NOT NULL,
    
    abordoIda           BIT             NOT NULL,
    abordoVuelta        BIT             NOT NULL,
    
    CONSTRAINT FK_FactTrans_Tiempo FOREIGN KEY (idTiempoSk) REFERENCES dim.DimTiempo(idTiempoSk),
    CONSTRAINT FK_FactTrans_Estudiante FOREIGN KEY (idEstudianteSk) REFERENCES dim.DimEstudiante(idEstudianteSk),
    CONSTRAINT FK_FactTrans_Ruta FOREIGN KEY (idRutaSk) REFERENCES factTrans.DimRuta(idRutaSk)
);
GO

-- ============================================================================
-- DIMENSIONES ESPECÍFICAS: COMEDOR (SCHEMA factCom)
-- ============================================================================

CREATE TABLE factCom.DimMenu (
    idMenuSk            INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idMenuNk            INT             NOT NULL,
    tipoMenu            VARCHAR(50)     NOT NULL,
    descripcion         VARCHAR(300)    NOT NULL,
    costo               DECIMAL(8,2)    NOT NULL
);
GO

CREATE TABLE factCom.DimRestriccionAlimentaria (
    idRestriccionSk     INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idRestriccionNk     INT             NOT NULL,
    nombreRestriccion   VARCHAR(80)     NOT NULL
);
GO

CREATE TABLE factCom.FactConsumoComedor (
    idTiempoSk          INT             NOT NULL,
    idEstudianteSk      INT             NOT NULL,
    idMenuSk            INT             NOT NULL,
    
    cantidadConsumida   SMALLINT        NOT NULL,
    montoTotal          DECIMAL(8,2)    NOT NULL,
    
    CONSTRAINT FK_FactCom_Tiempo FOREIGN KEY (idTiempoSk) REFERENCES dim.DimTiempo(idTiempoSk),
    CONSTRAINT FK_FactCom_Estudiante FOREIGN KEY (idEstudianteSk) REFERENCES dim.DimEstudiante(idEstudianteSk),
    CONSTRAINT FK_FactCom_Menu FOREIGN KEY (idMenuSk) REFERENCES factCom.DimMenu(idMenuSk)
);
GO

-- ============================================================================
-- DIMENSIONES ESPECÍFICAS: BIBLIOTECA (SCHEMA factBib)
-- ============================================================================

CREATE TABLE factBib.DimLibro (
    idLibroSk           INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idLibroNk           INT             NOT NULL,
    titulo              VARCHAR(200)    NOT NULL,
    categoria           VARCHAR(80)     NOT NULL,
    editorial           VARCHAR(100)    NULL,
    autorPrincipal      VARCHAR(150)    NULL,
    anioPublicacion     SMALLINT        NULL
);
GO

CREATE TABLE factBib.FactPrestamoLibro (
    idTiempoPrestamoSk  INT             NOT NULL,
    idTiempoDevolucionSk INT            NULL,
    idEstudianteSk      INT             NOT NULL,
    idLibroSk           INT             NOT NULL,
    idPersonalAtiendeSk INT             NOT NULL,
    
    diasPrestamo        INT             NOT NULL,
    diasAtraso          INT             NOT NULL,
    esDevueltoATiempo   BIT             NOT NULL,
    
    CONSTRAINT FK_FactBib_TiempoPrestamo FOREIGN KEY (idTiempoPrestamoSk) REFERENCES dim.DimTiempo(idTiempoSk),
    CONSTRAINT FK_FactBib_TiempoDevolucion FOREIGN KEY (idTiempoDevolucionSk) REFERENCES dim.DimTiempo(idTiempoSk),
    CONSTRAINT FK_FactBib_Estudiante FOREIGN KEY (idEstudianteSk) REFERENCES dim.DimEstudiante(idEstudianteSk),
    CONSTRAINT FK_FactBib_Libro FOREIGN KEY (idLibroSk) REFERENCES factBib.DimLibro(idLibroSk),
    CONSTRAINT FK_FactBib_Personal FOREIGN KEY (idPersonalAtiendeSk) REFERENCES dim.DimPersonal(idPersonalSk)
);
GO

-- ============================================================================
-- DIMENSIONES ESPECÍFICAS: SALUD (SCHEMA factSal)
-- ============================================================================

CREATE TABLE factSal.DimCondicionMedica (
    idCondicionSk       INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idCondicionNk       INT             NOT NULL,
    nombreCondicion     VARCHAR(100)    NOT NULL,
    tipoCondicion       VARCHAR(30)     NOT NULL
);
GO

CREATE TABLE factSal.FactAtencionEnfermeria (
    idTiempoSk          INT             NOT NULL,
    idEstudianteSk      INT             NOT NULL,
    idCondicionSk       INT             NOT NULL,
    idPersonalAtiendeSk INT             NOT NULL,
    
    fueDerivadoHospital BIT             NOT NULL,
    
    CONSTRAINT FK_FactSal_Tiempo FOREIGN KEY (idTiempoSk) REFERENCES dim.DimTiempo(idTiempoSk),
    CONSTRAINT FK_FactSal_Estudiante FOREIGN KEY (idEstudianteSk) REFERENCES dim.DimEstudiante(idEstudianteSk),
    CONSTRAINT FK_FactSal_Condicion FOREIGN KEY (idCondicionSk) REFERENCES factSal.DimCondicionMedica(idCondicionSk),
    CONSTRAINT FK_FactSal_Personal FOREIGN KEY (idPersonalAtiendeSk) REFERENCES dim.DimPersonal(idPersonalSk)
);
GO

-- ============================================================================
-- DIMENSIONES ESPECÍFICAS: EXTRACURRICULAR (SCHEMA factExt)
-- ============================================================================

CREATE TABLE factExt.DimActividad (
    idActividadSk           INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idActividadNk           INT             NOT NULL,
    nombreActividad         VARCHAR(100)    NOT NULL,
    categoriaActividad      VARCHAR(60)     NOT NULL,
    idPersonalEncargadoFk   INT             NOT NULL,
    costoAdicional          DECIMAL(8,2)    NOT NULL,
    
    CONSTRAINT FK_DimActividad_Personal FOREIGN KEY (idPersonalEncargadoFk) REFERENCES dim.DimPersonal(idPersonalSk)
);
GO

CREATE TABLE factExt.FactInscripcionActividad (
    idTiempoSk          INT             NOT NULL,
    idEstudianteSk      INT             NOT NULL,
    idActividadSk       INT             NOT NULL,
    
    CONSTRAINT FK_FactExt_Tiempo FOREIGN KEY (idTiempoSk) REFERENCES dim.DimTiempo(idTiempoSk),
    CONSTRAINT FK_FactExt_Estudiante FOREIGN KEY (idEstudianteSk) REFERENCES dim.DimEstudiante(idEstudianteSk),
    CONSTRAINT FK_FactExt_Actividad FOREIGN KEY (idActividadSk) REFERENCES factExt.DimActividad(idActividadSk)
);
GO

-- ============================================================================
-- DIMENSIONES ESPECÍFICAS: EVENTOS Y COMUNICACIÓN
-- ============================================================================

CREATE TABLE factEvt.DimEvento (
    idEventoSk          INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idEventoNk          INT             NOT NULL,
    nombreEvento        VARCHAR(150)    NOT NULL,
    tipoEvento          VARCHAR(60)     NOT NULL,
    dirigidoA           VARCHAR(50)     NOT NULL,
    fechaEvento         DATE            NOT NULL
);
GO

CREATE TABLE factComu.DimTipoComunicado (
    idTipoComunicadoSk  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    idTipoComunicadoNk  INT             NOT NULL,
    nombreTipo          VARCHAR(60)     NOT NULL
);
GO

-- ============================================================================
-- TABLAS DE CONTROL ETL (SCHEMA ctl)
-- ============================================================================

CREATE TABLE ctl.LogEjecucion (
    idLog               INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    PaqueteSSIS         VARCHAR(255)    NOT NULL,
    FechaInicio         DATETIME        NOT NULL DEFAULT GETDATE(),
    FechaFin            DATETIME        NULL,
    FilasLeidas         INT             NULL,
    FilasInsertadas     INT             NULL,
    FilasActualizadas   INT             NULL,
    FilasError          INT             NULL,
    Estado              VARCHAR(20)     NOT NULL DEFAULT 'En Ejecución'
);
GO

CREATE TABLE ctl.MarcaAgua (
    TablaOrigen         VARCHAR(100)    NOT NULL PRIMARY KEY,
    UltimaFechaCarga    DATETIME        NOT NULL
);
GO
