/* ============================================================================
   BASE DE DATOS OPERACIONAL (OLTP)
   COLEGIO "SAN FRANCISCO DE LA TERCERA ORDEN FRANCISCANA"
   ============================================================================
   Motor:        SQL Server 2022
   Nivel:        Totalmente normalizado (3FN / BCNF donde aplica)
   Convención:   CamelCase (PascalCase para Tablas, camelCase para columnas)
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

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'OltpSanFrancisco')
    DROP DATABASE OltpSanFrancisco;
GO

CREATE DATABASE OltpSanFrancisco;
GO

USE OltpSanFrancisco;
GO

-- ============================================================================
-- CREACIÓN DE SCHEMAS
-- ============================================================================
CREATE SCHEMA seg;  GO
CREATE SCHEMA per;  GO
CREATE SCHEMA acad; GO
CREATE SCHEMA fin;  GO
CREATE SCHEMA trans;GO
CREATE SCHEMA com;  GO
CREATE SCHEMA bib;  GO
CREATE SCHEMA sal;  GO
CREATE SCHEMA ext;  GO
CREATE SCHEMA evt;  GO
CREATE SCHEMA inf;  GO
CREATE SCHEMA comu; GO

/* ============================================================================
   MÓDULO: seg (Seguridad y Catálogos Generales)
   ============================================================================ */

CREATE TABLE seg.Pais
(
    idPais         INT             IDENTITY(1,1) NOT NULL,
    nombrePais     VARCHAR(80)     NOT NULL,
    codigoIso      CHAR(3)         NOT NULL,
    CONSTRAINT PkPais PRIMARY KEY (idPais),
    CONSTRAINT UqPaisIso UNIQUE (codigoIso)
);
GO

CREATE TABLE seg.Departamento
(
    idDepartamento INT             IDENTITY(1,1) NOT NULL,
    idPaisFk       INT             NOT NULL,
    nombreDepartamento VARCHAR(80) NOT NULL,
    CONSTRAINT PkDepartamento PRIMARY KEY (idDepartamento),
    CONSTRAINT FkDepartamentoPais FOREIGN KEY (idPaisFk) REFERENCES seg.Pais(idPais)
);
GO

CREATE TABLE seg.Ciudad
(
    idCiudad           INT             IDENTITY(1,1) NOT NULL,
    idDepartamentoFk   INT             NOT NULL,
    nombreCiudad       VARCHAR(80)     NOT NULL,
    CONSTRAINT PkCiudad PRIMARY KEY (idCiudad),
    CONSTRAINT FkCiudadDepartamento FOREIGN KEY (idDepartamentoFk) REFERENCES seg.Departamento(idDepartamento)
);
GO

CREATE TABLE seg.Direccion
(
    idDireccion    INT             IDENTITY(1,1) NOT NULL,
    idCiudadFk     INT             NOT NULL,
    calleAvenida   VARCHAR(150)    NOT NULL,
    numero         VARCHAR(20)     NULL,
    zonaBarrio     VARCHAR(80)     NULL,
    referencia     VARCHAR(200)    NULL,
    latitud        DECIMAL(9,6)    NULL,
    longitud       DECIMAL(9,6)    NULL,
    CONSTRAINT PkDireccion PRIMARY KEY (idDireccion),
    CONSTRAINT FkDireccionCiudad FOREIGN KEY (idCiudadFk) REFERENCES seg.Ciudad(idCiudad)
);
GO

CREATE TABLE seg.TipoDocumento
(
    idTipoDocumento   INT             IDENTITY(1,1) NOT NULL,
    nombreTipo        VARCHAR(50)     NOT NULL,
    CONSTRAINT PkTipoDocumento PRIMARY KEY (idTipoDocumento)
);
GO

CREATE TABLE seg.Sexo
(
    idSexo         TINYINT         NOT NULL,
    descripcion    VARCHAR(20)     NOT NULL,
    CONSTRAINT PkSexo PRIMARY KEY (idSexo)
);
GO

CREATE TABLE seg.TipoSangre
(
    idTipoSangre   TINYINT         IDENTITY(1,1) NOT NULL,
    descripcion    VARCHAR(5)      NOT NULL,   
    CONSTRAINT PkTipoSangre PRIMARY KEY (idTipoSangre)
);
GO

CREATE TABLE seg.Religion
(
    idReligion     SMALLINT        IDENTITY(1,1) NOT NULL,
    nombreReligion VARCHAR(60)     NOT NULL,
    CONSTRAINT PkReligion PRIMARY KEY (idReligion)
);
GO

CREATE TABLE seg.Parentesco
(
    idParentesco     SMALLINT        IDENTITY(1,1) NOT NULL,
    nombreParentesco VARCHAR(40)     NOT NULL,    
    CONSTRAINT PkParentesco PRIMARY KEY (idParentesco)
);
GO

/* ============================================================================
   MÓDULO: per (Personas)
   ============================================================================ */

CREATE TABLE per.Persona
(
    idPersona            INT             IDENTITY(1,1) NOT NULL,
    idTipoDocumentoFk    INT             NOT NULL,
    numeroDocumento      VARCHAR(20)     NOT NULL,
    nombres              VARCHAR(100)    NOT NULL,
    apellidoPaterno      VARCHAR(60)     NOT NULL,
    apellidoMaterno      VARCHAR(60)     NULL,
    idSexoFk             TINYINT         NOT NULL,
    fechaNacimiento      DATE            NOT NULL,
    idPaisNacimientoFk   INT             NULL,
    idDireccionFk        INT             NULL,
    telefonoPrincipal    VARCHAR(20)     NULL,
    telefonoSecundario   VARCHAR(20)     NULL,
    correoElectronico    VARCHAR(120)    NULL,
    idTipoSangreFk       TINYINT         NULL,
    idReligionFk         SMALLINT        NULL,
    fotoUrl              VARCHAR(255)    NULL,
    fechaRegistro        DATETIME        NOT NULL DEFAULT GETDATE(),
    activo               BIT             NOT NULL DEFAULT 1,
    CONSTRAINT PkPersona PRIMARY KEY (idPersona),
    CONSTRAINT UqPersonaDocumento UNIQUE (idTipoDocumentoFk, numeroDocumento),
    CONSTRAINT FkPersonaTipoDoc   FOREIGN KEY (idTipoDocumentoFk) REFERENCES seg.TipoDocumento(idTipoDocumento),
    CONSTRAINT FkPersonaSexo      FOREIGN KEY (idSexoFk) REFERENCES seg.Sexo(idSexo),
    CONSTRAINT FkPersonaPaisNac   FOREIGN KEY (idPaisNacimientoFk) REFERENCES seg.Pais(idPais),
    CONSTRAINT FkPersonaDireccion FOREIGN KEY (idDireccionFk) REFERENCES seg.Direccion(idDireccion),
    CONSTRAINT FkPersonaTipoSangre FOREIGN KEY (idTipoSangreFk) REFERENCES seg.TipoSangre(idTipoSangre),
    CONSTRAINT FkPersonaReligion  FOREIGN KEY (idReligionFk) REFERENCES seg.Religion(idReligion)
);
GO

CREATE TABLE seg.Usuario
(
    idUsuario             INT             IDENTITY(1,1) NOT NULL,
    idPersonaFk           INT             NOT NULL,
    nombreUsuario         VARCHAR(50)     NOT NULL,
    contrasenaHash        VARBINARY(256)  NOT NULL,
    salt                  VARBINARY(64)   NOT NULL,
    correoInstitucional   VARCHAR(120)    NOT NULL,
    ultimoAcceso          DATETIME        NULL,
    requiereCambioClave   BIT             NOT NULL DEFAULT 1,
    bloqueado             BIT             NOT NULL DEFAULT 0,
    fechaCreacion         DATETIME        NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PkUsuario PRIMARY KEY (idUsuario),
    CONSTRAINT UqUsuarioNombre UNIQUE (nombreUsuario),
    CONSTRAINT UqUsuarioCorreoInst UNIQUE (correoInstitucional),
    CONSTRAINT UqUsuarioPersona UNIQUE (idPersonaFk),
    CONSTRAINT FkUsuarioPersona FOREIGN KEY (idPersonaFk) REFERENCES per.Persona(idPersona)
);
GO

CREATE TABLE seg.Rol
(
    idRol           INT             IDENTITY(1,1) NOT NULL,
    nombreRol       VARCHAR(50)     NOT NULL,   
    descripcion     VARCHAR(200)    NULL,
    CONSTRAINT PkRol PRIMARY KEY (idRol),
    CONSTRAINT UqRolNombre UNIQUE (nombreRol)
);
GO

CREATE TABLE seg.UsuarioRol
(
    idUsuarioFk     INT             NOT NULL,
    idRolFk         INT             NOT NULL,
    fechaAsignacion DATETIME        NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PkUsuarioRol PRIMARY KEY (idUsuarioFk, idRolFk),
    CONSTRAINT FkUsuarioRolUsuario FOREIGN KEY (idUsuarioFk) REFERENCES seg.Usuario(idUsuario),
    CONSTRAINT FkUsuarioRolRol     FOREIGN KEY (idRolFk) REFERENCES seg.Rol(idRol)
);
GO

CREATE TABLE per.Estudiante
(
    idEstudiante         INT             IDENTITY(1,1) NOT NULL,
    idPersonaFk          INT             NOT NULL,
    codigoEstudiante     VARCHAR(20)     NOT NULL,   
    fechaIngresoColegio  DATE            NOT NULL,
    idNacionalidadFk     INT             NULL,
    idiomaMaterno        VARCHAR(50)     NULL,
    observacionesGenerales VARCHAR(500)  NULL,
    estado               VARCHAR(20)     NOT NULL DEFAULT 'Activo', 
    CONSTRAINT PkEstudiante PRIMARY KEY (idEstudiante),
    CONSTRAINT UqEstudiantePersona UNIQUE (idPersonaFk),
    CONSTRAINT UqEstudianteCodigo UNIQUE (codigoEstudiante),
    CONSTRAINT FkEstudiantePersona FOREIGN KEY (idPersonaFk) REFERENCES per.Persona(idPersona),
    CONSTRAINT FkEstudianteNacionalidad FOREIGN KEY (idNacionalidadFk) REFERENCES seg.Pais(idPais),
    CONSTRAINT ChkEstudianteEstado CHECK (estado IN ('Activo','Retirado','Egresado','Suspendido'))
);
GO

CREATE TABLE per.PadreTutor
(
    idPadreTutor         INT             IDENTITY(1,1) NOT NULL,
    idPersonaFk          INT             NOT NULL,
    ocupacion            VARCHAR(100)    NULL,
    lugarTrabajo         VARCHAR(120)    NULL,
    telefonoTrabajo      VARCHAR(20)     NULL,
    nivelEducativo       VARCHAR(50)     NULL,
    esResponsablePago    BIT             NOT NULL DEFAULT 0,
    CONSTRAINT PkPadreTutor PRIMARY KEY (idPadreTutor),
    CONSTRAINT UqPadreTutorPersona UNIQUE (idPersonaFk),
    CONSTRAINT FkPadreTutorPersona FOREIGN KEY (idPersonaFk) REFERENCES per.Persona(idPersona)
);
GO

CREATE TABLE per.EstudianteTutor
(
    idEstudianteFk       INT             NOT NULL,
    idPadreTutorFk       INT             NOT NULL,
    idParentescoFk       SMALLINT        NOT NULL,
    viveConEstudiante    BIT             NOT NULL DEFAULT 1,
    esContactoEmergencia BIT             NOT NULL DEFAULT 0,
    ordenContacto        TINYINT         NOT NULL DEFAULT 1,   
    CONSTRAINT PkEstudianteTutor PRIMARY KEY (idEstudianteFk, idPadreTutorFk),
    CONSTRAINT FkEtEstudiante FOREIGN KEY (idEstudianteFk) REFERENCES per.Estudiante(idEstudiante),
    CONSTRAINT FkEtPadreTutor FOREIGN KEY (idPadreTutorFk) REFERENCES per.PadreTutor(idPadreTutor),
    CONSTRAINT FkEtParentesco FOREIGN KEY (idParentescoFk) REFERENCES seg.Parentesco(idParentesco)
);
GO

CREATE TABLE per.Cargo
(
    idCargo         INT             IDENTITY(1,1) NOT NULL,
    nombreCargo     VARCHAR(80)     NOT NULL,   
    esDocente       BIT             NOT NULL DEFAULT 0,
    CONSTRAINT PkCargo PRIMARY KEY (idCargo)
);
GO

CREATE TABLE per.Personal
(
    idPersonal           INT             IDENTITY(1,1) NOT NULL,
    idPersonaFk          INT             NOT NULL,
    codigoEmpleado       VARCHAR(20)     NOT NULL,
    idCargoFk            INT             NOT NULL,
    fechaContratacion    DATE            NOT NULL,
    fechaCese            DATE            NULL,
    tipoContrato         VARCHAR(30)     NOT NULL DEFAULT 'Indefinido', 
    salarioBase          DECIMAL(10,2)   NULL,
    turno                VARCHAR(10)     NULL,  
    activo               BIT             NOT NULL DEFAULT 1,
    CONSTRAINT PkPersonal PRIMARY KEY (idPersonal),
    CONSTRAINT UqPersonalPersona UNIQUE (idPersonaFk),
    CONSTRAINT UqPersonalCodigo UNIQUE (codigoEmpleado),
    CONSTRAINT FkPersonalPersona FOREIGN KEY (idPersonaFk) REFERENCES per.Persona(idPersona),
    CONSTRAINT FkPersonalCargo   FOREIGN KEY (idCargoFk) REFERENCES per.Cargo(idCargo)
);
GO

CREATE TABLE per.Especialidad
(
    idEspecialidad      INT             IDENTITY(1,1) NOT NULL,
    nombreEspecialidad  VARCHAR(100)    NOT NULL,
    CONSTRAINT PkEspecialidad PRIMARY KEY (idEspecialidad)
);
GO

CREATE TABLE per.PersonalEspecialidad
(
    idPersonalFk        INT             NOT NULL,
    idEspecialidadFk    INT             NOT NULL,
    tituloObtenido      VARCHAR(150)    NULL,
    institucionEmisora  VARCHAR(150)    NULL,
    anioObtencion       SMALLINT        NULL,
    CONSTRAINT PkPersonalEspecialidad PRIMARY KEY (idPersonalFk, idEspecialidadFk),
    CONSTRAINT FkPePersonal     FOREIGN KEY (idPersonalFk) REFERENCES per.Personal(idPersonal),
    CONSTRAINT FkPeEspecialidad FOREIGN KEY (idEspecialidadFk) REFERENCES per.Especialidad(idEspecialidad)
);
GO

/* ============================================================================
   MÓDULO: inf (Infraestructura)
   ============================================================================ */

CREATE TABLE inf.Pabellon
(
    idPabellon       INT             IDENTITY(1,1) NOT NULL,
    nombrePabellon   VARCHAR(60)     NOT NULL,   
    numeroPisos      TINYINT         NULL,
    anioConstruccion SMALLINT        NULL,
    CONSTRAINT PkPabellon PRIMARY KEY (idPabellon)
);
GO

CREATE TABLE inf.TipoAmbiente
(
    idTipoAmbiente   INT            IDENTITY(1,1) NOT NULL,
    nombreTipo       VARCHAR(60)    NOT NULL,
    CONSTRAINT PkTipoAmbiente PRIMARY KEY (idTipoAmbiente)
);
GO

CREATE TABLE inf.Ambiente
(
    idAmbiente           INT             IDENTITY(1,1) NOT NULL,
    idPabellonFk         INT             NOT NULL,
    idTipoAmbienteFk     INT             NOT NULL,
    nombreAmbiente       VARCHAR(60)     NOT NULL,   
    piso                 TINYINT         NULL,
    capacidad            SMALLINT        NULL,
    tieneProyector       BIT             NOT NULL DEFAULT 0,
    tieneAireAcond       BIT             NOT NULL DEFAULT 0,
    estado               VARCHAR(20)     NOT NULL DEFAULT 'Operativo', 
    CONSTRAINT PkAmbiente PRIMARY KEY (idAmbiente),
    CONSTRAINT FkAmbientePabellon FOREIGN KEY (idPabellonFk) REFERENCES inf.Pabellon(idPabellon),
    CONSTRAINT FkAmbienteTipo     FOREIGN KEY (idTipoAmbienteFk) REFERENCES inf.TipoAmbiente(idTipoAmbiente)
);
GO

/* ============================================================================
   MÓDULO: acad (Académico)
   ============================================================================ */

CREATE TABLE acad.NivelEducativo
(
    idNivel         TINYINT         IDENTITY(1,1) NOT NULL,
    nombreNivel     VARCHAR(30)     NOT NULL,
    orden           TINYINT         NOT NULL,
    CONSTRAINT PkNivelEducativo PRIMARY KEY (idNivel)
);
GO

CREATE TABLE acad.Gestion
(
    idGestion       INT             IDENTITY(1,1) NOT NULL,
    anio            SMALLINT        NOT NULL,
    nombreGestion   VARCHAR(20)     NOT NULL,   
    fechaInicio     DATE            NOT NULL,
    fechaFin        DATE            NOT NULL,
    estado          VARCHAR(20)     NOT NULL DEFAULT 'Planificada', 
    CONSTRAINT PkGestion PRIMARY KEY (idGestion),
    CONSTRAINT UqGestionAnio UNIQUE (anio)
);
GO

CREATE TABLE acad.Periodo
(
    idPeriodo       INT             IDENTITY(1,1) NOT NULL,
    idGestionFk     INT             NOT NULL,
    numeroPeriodo   TINYINT         NOT NULL,   
    nombrePeriodo   VARCHAR(30)     NOT NULL,   
    fechaInicio     DATE            NOT NULL,
    fechaFin        DATE            NOT NULL,
    fechaCierreNotas DATE           NULL,
    CONSTRAINT PkPeriodo PRIMARY KEY (idPeriodo),
    CONSTRAINT FkPeriodoGestion FOREIGN KEY (idGestionFk) REFERENCES acad.Gestion(idGestion),
    CONSTRAINT UqPeriodoGestionNum UNIQUE (idGestionFk, numeroPeriodo)
);
GO

CREATE TABLE acad.Grado
(
    idGrado         INT             IDENTITY(1,1) NOT NULL,
    idNivelFk       TINYINT         NOT NULL,
    numeroGrado     TINYINT         NOT NULL,
    nombreGrado     VARCHAR(30)     NOT NULL,   
    CONSTRAINT PkGrado PRIMARY KEY (idGrado),
    CONSTRAINT FkGradoNivel FOREIGN KEY (idNivelFk) REFERENCES acad.NivelEducativo(idNivel),
    CONSTRAINT UqGradoNivelNum UNIQUE (idNivelFk, numeroGrado)
);
GO

CREATE TABLE acad.Curso
(
    idCurso             INT             IDENTITY(1,1) NOT NULL,
    idGradoFk           INT             NOT NULL,
    idGestionFk         INT             NOT NULL,
    paralelo            CHAR(2)         NOT NULL,   
    turno               VARCHAR(10)     NOT NULL,   
    idAmbienteFk        INT             NULL,       
    idPersonalTutorFk   INT             NULL,       
    capacidadMax        SMALLINT        NOT NULL DEFAULT 30,
    CONSTRAINT PkCurso PRIMARY KEY (idCurso),
    CONSTRAINT UqCursoGradoGestParalTurno UNIQUE (idGradoFk, idGestionFk, paralelo, turno),
    CONSTRAINT FkCursoGrado    FOREIGN KEY (idGradoFk) REFERENCES acad.Grado(idGrado),
    CONSTRAINT FkCursoGestion  FOREIGN KEY (idGestionFk) REFERENCES acad.Gestion(idGestion),
    CONSTRAINT FkCursoAmbiente FOREIGN KEY (idAmbienteFk) REFERENCES inf.Ambiente(idAmbiente),
    CONSTRAINT FkCursoTutor    FOREIGN KEY (idPersonalTutorFk) REFERENCES per.Personal(idPersonal)
);
GO

CREATE TABLE acad.AreaCurricular
(
    idArea          INT             IDENTITY(1,1) NOT NULL,
    nombreArea      VARCHAR(80)     NOT NULL,
    CONSTRAINT PkAreaCurricular PRIMARY KEY (idArea)
);
GO

CREATE TABLE acad.Materia
(
    idMateria           INT             IDENTITY(1,1) NOT NULL,
    idAreaFk            INT             NOT NULL,
    nombreMateria       VARCHAR(100)    NOT NULL,
    esTroncal           BIT             NOT NULL DEFAULT 1,
    esIdiomaExtranjero  BIT             NOT NULL DEFAULT 0,
    CONSTRAINT PkMateria PRIMARY KEY (idMateria),
    CONSTRAINT FkMateriaArea FOREIGN KEY (idAreaFk) REFERENCES acad.AreaCurricular(idArea)
);
GO

CREATE TABLE acad.PlanEstudio
(
    idPlanEstudio   INT             IDENTITY(1,1) NOT NULL,
    idGradoFk       INT             NOT NULL,
    idMateriaFk     INT             NOT NULL,
    horasSemana     TINYINT         NOT NULL DEFAULT 4,
    CONSTRAINT PkPlanEstudio PRIMARY KEY (idPlanEstudio),
    CONSTRAINT UqPlanEstudioGradoMateria UNIQUE (idGradoFk, idMateriaFk),
    CONSTRAINT FkPlanEstudioGrado   FOREIGN KEY (idGradoFk) REFERENCES acad.Grado(idGrado),
    CONSTRAINT FkPlanEstudioMateria FOREIGN KEY (idMateriaFk) REFERENCES acad.Materia(idMateria)
);
GO

CREATE TABLE acad.AsignacionDocente
(
    idAsignacion    INT             IDENTITY(1,1) NOT NULL,
    idCursoFk       INT             NOT NULL,
    idMateriaFk     INT             NOT NULL,
    idPersonalFk    INT             NOT NULL,
    CONSTRAINT PkAsignacionDocente PRIMARY KEY (idAsignacion),
    CONSTRAINT UqAsignacionCursoMateria UNIQUE (idCursoFk, idMateriaFk),
    CONSTRAINT FkAsignacionCurso   FOREIGN KEY (idCursoFk) REFERENCES acad.Curso(idCurso),
    CONSTRAINT FkAsignacionMateria FOREIGN KEY (idMateriaFk) REFERENCES acad.Materia(idMateria),
    CONSTRAINT FkAsignacionPersonal FOREIGN KEY (idPersonalFk) REFERENCES per.Personal(idPersonal)
);
GO

CREATE TABLE acad.BloqueHorario
(
    idBloque        INT             IDENTITY(1,1) NOT NULL,
    nombreBloque    VARCHAR(20)     NOT NULL,   
    horaInicio      TIME            NOT NULL,
    horaFin         TIME            NOT NULL,
    CONSTRAINT PkBloqueHorario PRIMARY KEY (idBloque)
);
GO

CREATE TABLE acad.Horario
(
    idHorario       INT             IDENTITY(1,1) NOT NULL,
    idAsignacionFk  INT             NOT NULL,
    diaSemana       TINYINT         NOT NULL,   
    idBloqueFk      INT             NOT NULL,
    idAmbienteFk    INT             NULL,
    CONSTRAINT PkHorario PRIMARY KEY (idHorario),
    CONSTRAINT FkHorarioAsignacion FOREIGN KEY (idAsignacionFk) REFERENCES acad.AsignacionDocente(idAsignacion),
    CONSTRAINT FkHorarioBloque     FOREIGN KEY (idBloqueFk) REFERENCES acad.BloqueHorario(idBloque),
    CONSTRAINT FkHorarioAmbiente   FOREIGN KEY (idAmbienteFk) REFERENCES inf.Ambiente(idAmbiente),
    CONSTRAINT ChkHorarioDia CHECK (diaSemana BETWEEN 1 AND 7)
);
GO

CREATE TABLE acad.Matricula
(
    idMatricula          INT             IDENTITY(1,1) NOT NULL,
    idEstudianteFk       INT             NOT NULL,
    idCursoFk            INT             NOT NULL,
    fechaInscripcion     DATE            NOT NULL,
    esEstudianteNuevo    BIT             NOT NULL DEFAULT 0,
    estado               VARCHAR(20)     NOT NULL DEFAULT 'Activa', 
    fechaRetiro          DATE            NULL,
    motivoRetiro         VARCHAR(150)    NULL,
    CONSTRAINT PkMatricula PRIMARY KEY (idMatricula),
    CONSTRAINT UqMatriculaEstCurso UNIQUE (idEstudianteFk, idCursoFk),
    CONSTRAINT FkMatriculaEstudiante FOREIGN KEY (idEstudianteFk) REFERENCES per.Estudiante(idEstudiante),
    CONSTRAINT FkMatriculaCurso      FOREIGN KEY (idCursoFk) REFERENCES acad.Curso(idCurso),
    CONSTRAINT ChkMatriculaEstado CHECK (estado IN ('Activa','Retirada','Trasladada'))
);
GO

CREATE TABLE acad.TipoEvaluacion
(
    idTipoEvaluacion INT           IDENTITY(1,1) NOT NULL,
    nombreTipo       VARCHAR(50)   NOT NULL,
    ponderacionPct   DECIMAL(5,2)  NOT NULL DEFAULT 100.00,   
    CONSTRAINT PkTipoEvaluacion PRIMARY KEY (idTipoEvaluacion)
);
GO

CREATE TABLE acad.Evaluacion
(
    idEvaluacion          INT             IDENTITY(1,1) NOT NULL,
    idAsignacionFk        INT             NOT NULL,
    idPeriodoFk           INT             NOT NULL,
    idTipoEvaluacionFk    INT             NOT NULL,
    nombreEvaluacion      VARCHAR(150)    NOT NULL,
    fechaEvaluacion       DATE            NOT NULL,
    notaMaxima            DECIMAL(5,2)    NOT NULL DEFAULT 100.00,
    CONSTRAINT PkEvaluacion PRIMARY KEY (idEvaluacion),
    CONSTRAINT FkEvaluacionAsignacion FOREIGN KEY (idAsignacionFk) REFERENCES acad.AsignacionDocente(idAsignacion),
    CONSTRAINT FkEvaluacionPeriodo    FOREIGN KEY (idPeriodoFk) REFERENCES acad.Periodo(idPeriodo),
    CONSTRAINT FkEvaluacionTipo       FOREIGN KEY (idTipoEvaluacionFk) REFERENCES acad.TipoEvaluacion(idTipoEvaluacion)
);
GO

CREATE TABLE acad.Calificacion
(
    idCalificacion      BIGINT          IDENTITY(1,1) NOT NULL,
    idEvaluacionFk      INT             NOT NULL,
    idMatriculaFk       INT             NOT NULL,
    notaObtenida        DECIMAL(5,2)    NOT NULL,
    observacion         VARCHAR(300)    NULL,
    fechaRegistro       DATETIME        NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PkCalificacion PRIMARY KEY (idCalificacion),
    CONSTRAINT UqCalificacionEvalMatricula UNIQUE (idEvaluacionFk, idMatriculaFk),
    CONSTRAINT FkCalificacionEvaluacion FOREIGN KEY (idEvaluacionFk) REFERENCES acad.Evaluacion(idEvaluacion),
    CONSTRAINT FkCalificacionMatricula  FOREIGN KEY (idMatriculaFk) REFERENCES acad.Matricula(idMatricula),
    CONSTRAINT ChkCalificacionNota CHECK (notaObtenida >= 0)
);
GO

CREATE TABLE acad.PromedioBimestral
(
    idPromedio          BIGINT          IDENTITY(1,1) NOT NULL,
    idMatriculaFk       INT             NOT NULL,
    idAsignacionFk      INT             NOT NULL,
    idPeriodoFk         INT             NOT NULL,
    notaPromedio        DECIMAL(5,2)    NOT NULL,
    aprobado            BIT             NOT NULL,
    fechaCalculo        DATETIME        NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PkPromedioBimestral PRIMARY KEY (idPromedio),
    CONSTRAINT UqPromedioMatAsigPer UNIQUE (idMatriculaFk, idAsignacionFk, idPeriodoFk),
    CONSTRAINT FkPromedioMatricula  FOREIGN KEY (idMatriculaFk) REFERENCES acad.Matricula(idMatricula),
    CONSTRAINT FkPromedioAsignacion FOREIGN KEY (idAsignacionFk) REFERENCES acad.AsignacionDocente(idAsignacion),
    CONSTRAINT FkPromedioPeriodo    FOREIGN KEY (idPeriodoFk) REFERENCES acad.Periodo(idPeriodo)
);
GO

CREATE TABLE acad.TipoAsistencia
(
    idTipoAsistencia     TINYINT         IDENTITY(1,1) NOT NULL,
    nombreTipo           VARCHAR(30)     NOT NULL,
    afectaNegativamente  BIT             NOT NULL DEFAULT 0,
    CONSTRAINT PkTipoAsistencia PRIMARY KEY (idTipoAsistencia)
);
GO

CREATE TABLE acad.Asistencia
(
    idAsistencia          BIGINT          IDENTITY(1,1) NOT NULL,
    idMatriculaFk         INT             NOT NULL,
    fecha                 DATE            NOT NULL,
    idTipoAsistenciaFk    TINYINT         NOT NULL,
    horaRegistro          TIME            NULL,
    justificativo         VARCHAR(300)    NULL,
    idPersonalRegistraFk  INT             NULL,   
    CONSTRAINT PkAsistencia PRIMARY KEY (idAsistencia),
    CONSTRAINT UqAsistenciaMatriculaFecha UNIQUE (idMatriculaFk, fecha),
    CONSTRAINT FkAsistenciaMatricula FOREIGN KEY (idMatriculaFk) REFERENCES acad.Matricula(idMatricula),
    CONSTRAINT FkAsistenciaTipo      FOREIGN KEY (idTipoAsistenciaFk) REFERENCES acad.TipoAsistencia(idTipoAsistencia),
    CONSTRAINT FkAsistenciaPersonal  FOREIGN KEY (idPersonalRegistraFk) REFERENCES per.Personal(idPersonal)
);
GO

CREATE TABLE acad.TipoIncidenciaConducta
(
    idTipoIncidencia    INT             IDENTITY(1,1) NOT NULL,
    nombreTipo          VARCHAR(80)     NOT NULL,   
    esPositiva          BIT             NOT NULL DEFAULT 0,
    puntos              INT             NOT NULL DEFAULT 0,    
    CONSTRAINT PkTipoIncidenciaConducta PRIMARY KEY (idTipoIncidencia)
);
GO

CREATE TABLE acad.IncidenciaConducta
(
    idIncidencia          BIGINT         IDENTITY(1,1) NOT NULL,
    idMatriculaFk         INT            NOT NULL,
    idTipoIncidenciaFk    INT            NOT NULL,
    idPersonalReportaFk   INT            NOT NULL,
    fecha                 DATE           NOT NULL,
    descripcion           VARCHAR(500)   NOT NULL,
    accionTomada          VARCHAR(300)   NULL,
    notificadoTutor       BIT            NOT NULL DEFAULT 0,
    CONSTRAINT PkIncidenciaConducta PRIMARY KEY (idIncidencia),
    CONSTRAINT FkIncidenciaMatricula FOREIGN KEY (idMatriculaFk) REFERENCES acad.Matricula(idMatricula),
    CONSTRAINT FkIncidenciaTipo      FOREIGN KEY (idTipoIncidenciaFk) REFERENCES acad.TipoIncidenciaConducta(idTipoIncidencia),
    CONSTRAINT FkIncidenciaPersonal  FOREIGN KEY (idPersonalReportaFk) REFERENCES per.Personal(idPersonal)
);
GO

/* ============================================================================
   MÓDULO: fin (Financiero)
   ============================================================================ */

CREATE TABLE fin.ConceptoCobro
(
    idConcepto          INT             IDENTITY(1,1) NOT NULL,
    nombreConcepto      VARCHAR(80)     NOT NULL,
    esRecurrente        BIT             NOT NULL DEFAULT 1,  
    CONSTRAINT PkConceptoCobro PRIMARY KEY (idConcepto)
);
GO

CREATE TABLE fin.Tarifario
(
    idTarifa            INT             IDENTITY(1,1) NOT NULL,
    idConceptoFk        INT             NOT NULL,
    idGradoFk           INT             NOT NULL,
    idGestionFk         INT             NOT NULL,
    monto               DECIMAL(10,2)   NOT NULL,
    moneda              CHAR(3)         NOT NULL DEFAULT 'BOB',
    CONSTRAINT PkTarifario PRIMARY KEY (idTarifa),
    CONSTRAINT UqTarifarioConcGradoGest UNIQUE (idConceptoFk, idGradoFk, idGestionFk),
    CONSTRAINT FkTarifarioConcepto FOREIGN KEY (idConceptoFk) REFERENCES fin.ConceptoCobro(idConcepto),
    CONSTRAINT FkTarifarioGrado    FOREIGN KEY (idGradoFk) REFERENCES acad.Grado(idGrado),
    CONSTRAINT FkTarifarioGestion  FOREIGN KEY (idGestionFk) REFERENCES acad.Gestion(idGestion)
);
GO

CREATE TABLE fin.TipoBeca
(
    idTipoBeca           INT             IDENTITY(1,1) NOT NULL,
    nombreBeca           VARCHAR(100)    NOT NULL,    
    porcentajeDescuento  DECIMAL(5,2)    NOT NULL,    
    requiereAprobacion   BIT             NOT NULL DEFAULT 1,
    CONSTRAINT PkTipoBeca PRIMARY KEY (idTipoBeca),
    CONSTRAINT ChkTipoBecaPct CHECK (porcentajeDescuento BETWEEN 0 AND 100)
);
GO

CREATE TABLE fin.BecaEstudiante
(
    idBecaEstudiante       INT             IDENTITY(1,1) NOT NULL,
    idEstudianteFk         INT             NOT NULL,
    idTipoBecaFk           INT             NOT NULL,
    idGestionFk            INT             NOT NULL,
    fechaOtorgamiento      DATE            NOT NULL,
    idPersonalApruebaFk    INT             NULL,
    estado                 VARCHAR(20)     NOT NULL DEFAULT 'Vigente', 
    observaciones          VARCHAR(300)    NULL,
    CONSTRAINT PkBecaEstudiante PRIMARY KEY (idBecaEstudiante),
    CONSTRAINT FkBecaEstudiante FOREIGN KEY (idEstudianteFk) REFERENCES per.Estudiante(idEstudiante),
    CONSTRAINT FkBecaTipo       FOREIGN KEY (idTipoBecaFk) REFERENCES fin.TipoBeca(idTipoBeca),
    CONSTRAINT FkBecaGestion    FOREIGN KEY (idGestionFk) REFERENCES acad.Gestion(idGestion),
    CONSTRAINT FkBecaPersonal   FOREIGN KEY (idPersonalApruebaFk) REFERENCES per.Personal(idPersonal)
);
GO

CREATE TABLE fin.Factura
(
    idFactura                     BIGINT          IDENTITY(1,1) NOT NULL,
    idEstudianteFk                INT             NOT NULL,
    idPadreTutorResponsableFk     INT             NOT NULL,
    numeroFactura                 VARCHAR(30)     NOT NULL,
    fechaEmision                  DATE            NOT NULL,
    fechaVencimiento              DATE            NOT NULL,
    montoTotal                    DECIMAL(10,2)   NOT NULL,
    montoDescuento                DECIMAL(10,2)   NOT NULL DEFAULT 0,
    montoNeto                     DECIMAL(10,2)   NOT NULL,
    estado                        VARCHAR(20)     NOT NULL DEFAULT 'Pendiente', 
    CONSTRAINT PkFactura PRIMARY KEY (idFactura),
    CONSTRAINT UqFacturaNumero UNIQUE (numeroFactura),
    CONSTRAINT FkFacturaEstudiante FOREIGN KEY (idEstudianteFk) REFERENCES per.Estudiante(idEstudiante),
    CONSTRAINT FkFacturaResponsable FOREIGN KEY (idPadreTutorResponsableFk) REFERENCES per.PadreTutor(idPadreTutor),
    CONSTRAINT ChkFacturaEstado CHECK (estado IN ('Pendiente','Pagada','Vencida','Anulada','Pago Parcial'))
);
GO

CREATE TABLE fin.DetalleFactura
(
    idDetalleFactura    BIGINT          IDENTITY(1,1) NOT NULL,
    idFacturaFk         BIGINT          NOT NULL,
    idConceptoFk        INT             NOT NULL,
    descripcion         VARCHAR(150)    NOT NULL,
    montoUnitario       DECIMAL(10,2)   NOT NULL,
    cantidad            SMALLINT        NOT NULL DEFAULT 1,
    subtotal            DECIMAL(10,2)   NOT NULL,
    CONSTRAINT PkDetalleFactura PRIMARY KEY (idDetalleFactura),
    CONSTRAINT FkDetFacturaFactura  FOREIGN KEY (idFacturaFk) REFERENCES fin.Factura(idFactura),
    CONSTRAINT FkDetFacturaConcepto FOREIGN KEY (idConceptoFk) REFERENCES fin.ConceptoCobro(idConcepto)
);
GO

CREATE TABLE fin.MetodoPago
(
    idMetodoPago        INT             IDENTITY(1,1) NOT NULL,
    nombreMetodo        VARCHAR(40)     NOT NULL,   
    CONSTRAINT PkMetodoPago PRIMARY KEY (idMetodoPago)
);
GO

CREATE TABLE fin.Pago
(
    idPago                BIGINT         IDENTITY(1,1) NOT NULL,
    idFacturaFk           BIGINT         NOT NULL,
    idMetodoPagoFk        INT            NOT NULL,
    fechaPago             DATETIME       NOT NULL DEFAULT GETDATE(),
    montoPagado           DECIMAL(10,2)  NOT NULL,
    numeroComprobante     VARCHAR(40)    NULL,
    idPersonalCobraFk     INT            NULL,
    CONSTRAINT PkPago PRIMARY KEY (idPago),
    CONSTRAINT FkPagoFactura  FOREIGN KEY (idFacturaFk) REFERENCES fin.Factura(idFactura),
    CONSTRAINT FkPagoMetodo   FOREIGN KEY (idMetodoPagoFk) REFERENCES fin.MetodoPago(idMetodoPago),
    CONSTRAINT FkPagoPersonal FOREIGN KEY (idPersonalCobraFk) REFERENCES per.Personal(idPersonal)
);
GO

/* ============================================================================
   MÓDULO: trans (Transporte Escolar)
   ============================================================================ */

CREATE TABLE trans.Vehiculo
(
    idVehiculo          INT             IDENTITY(1,1) NOT NULL,
    placa               VARCHAR(15)     NOT NULL,
    marca               VARCHAR(40)     NULL,
    modelo              VARCHAR(40)     NULL,
    anioFabricacion     SMALLINT        NULL,
    capacidadAsientos   SMALLINT        NOT NULL,
    estado              VARCHAR(20)     NOT NULL DEFAULT 'Operativo', 
    CONSTRAINT PkVehiculo PRIMARY KEY (idVehiculo),
    CONSTRAINT UqVehiculoPlaca UNIQUE (placa)
);
GO

CREATE TABLE trans.Ruta
(
    idRuta               INT             IDENTITY(1,1) NOT NULL,
    nombreRuta           VARCHAR(80)     NOT NULL,    
    turno                VARCHAR(10)     NOT NULL,    
    idVehiculoFk         INT             NOT NULL,
    idPersonalChoferFk   INT             NOT NULL,
    CONSTRAINT PkRuta PRIMARY KEY (idRuta),
    CONSTRAINT FkRutaVehiculo FOREIGN KEY (idVehiculoFk) REFERENCES trans.Vehiculo(idVehiculo),
    CONSTRAINT FkRutaChofer   FOREIGN KEY (idPersonalChoferFk) REFERENCES per.Personal(idPersonal)
);
GO

CREATE TABLE trans.RutaAcompanante
(
    idRutaFk            INT             NOT NULL,
    idPersonalFk        INT             NOT NULL,
    CONSTRAINT PkRutaAcompanante PRIMARY KEY (idRutaFk, idPersonalFk),
    CONSTRAINT FkRutaAcRuta     FOREIGN KEY (idRutaFk) REFERENCES trans.Ruta(idRuta),
    CONSTRAINT FkRutaAcPersonal FOREIGN KEY (idPersonalFk) REFERENCES per.Personal(idPersonal)
);
GO

CREATE TABLE trans.Parada
(
    idParada            INT             IDENTITY(1,1) NOT NULL,
    idRutaFk            INT             NOT NULL,
    idDireccionFk       INT             NOT NULL,
    orden               TINYINT         NOT NULL,
    horaEstimada        TIME            NOT NULL,
    CONSTRAINT PkParada PRIMARY KEY (idParada),
    CONSTRAINT UqParadaRutaOrden UNIQUE (idRutaFk, orden),
    CONSTRAINT FkParadaRuta      FOREIGN KEY (idRutaFk) REFERENCES trans.Ruta(idRuta),
    CONSTRAINT FkParadaDireccion FOREIGN KEY (idDireccionFk) REFERENCES seg.Direccion(idDireccion)
);
GO

CREATE TABLE trans.SuscripcionTransporte
(
    idSuscripcion        INT             IDENTITY(1,1) NOT NULL,
    idEstudianteFk       INT             NOT NULL,
    idParadaFk           INT             NOT NULL,
    idGestionFk          INT             NOT NULL,
    tipoServicio         VARCHAR(20)     NOT NULL DEFAULT 'Ida y Vuelta', 
    fechaInicio          DATE            NOT NULL,
    fechaFin             DATE            NULL,
    estado               VARCHAR(20)     NOT NULL DEFAULT 'Activa',
    CONSTRAINT PkSuscripcionTransporte PRIMARY KEY (idSuscripcion),
    CONSTRAINT FkSuscTransEstudiante FOREIGN KEY (idEstudianteFk) REFERENCES per.Estudiante(idEstudiante),
    CONSTRAINT FkSuscTransParada     FOREIGN KEY (idParadaFk) REFERENCES trans.Parada(idParada),
    CONSTRAINT FkSuscTransGestion    FOREIGN KEY (idGestionFk) REFERENCES acad.Gestion(idGestion)
);
GO

CREATE TABLE trans.RegistroTransporte
(
    idRegistroTransporte BIGINT        IDENTITY(1,1) NOT NULL,
    idSuscripcionFk      INT           NOT NULL,
    fecha                DATE          NOT NULL,
    abordoIda            BIT           NOT NULL DEFAULT 0,
    abordoVuelta         BIT           NOT NULL DEFAULT 0,
    horaAbordajeIda      TIME          NULL,
    horaAbordajeVuelta   TIME          NULL,
    CONSTRAINT PkRegistroTransporte PRIMARY KEY (idRegistroTransporte),
    CONSTRAINT UqRegTransSuscFecha UNIQUE (idSuscripcionFk, fecha),
    CONSTRAINT FkRegTransSuscripcion FOREIGN KEY (idSuscripcionFk) REFERENCES trans.SuscripcionTransporte(idSuscripcion)
);
GO

/* ============================================================================
   MÓDULO: com (Comedor / Cafetería)
   ============================================================================ */

CREATE TABLE com.TipoMenu
(
    idTipoMenu           INT             IDENTITY(1,1) NOT NULL,
    nombreTipo           VARCHAR(50)     NOT NULL,    
    CONSTRAINT PkTipoMenu PRIMARY KEY (idTipoMenu)
);
GO

CREATE TABLE com.Menu
(
    idMenu                 INT             IDENTITY(1,1) NOT NULL,
    idTipoMenuFk           INT             NOT NULL,
    fecha                  DATE            NOT NULL,
    descripcion            VARCHAR(300)    NOT NULL,
    infoNutricional        VARCHAR(300)    NULL,
    contieneAlergenos      VARCHAR(200)    NULL,
    costo                  DECIMAL(8,2)    NOT NULL,
    CONSTRAINT PkMenu PRIMARY KEY (idMenu),
    CONSTRAINT FkMenuTipo FOREIGN KEY (idTipoMenuFk) REFERENCES com.TipoMenu(idTipoMenu)
);
GO

CREATE TABLE com.RestriccionAlimentaria
(
    idRestriccion         INT             IDENTITY(1,1) NOT NULL,
    nombreRestriccion     VARCHAR(80)     NOT NULL,   
    CONSTRAINT PkRestriccionAlimentaria PRIMARY KEY (idRestriccion)
);
GO

CREATE TABLE com.EstudianteRestriccion
(
    idEstudianteFk        INT             NOT NULL,
    idRestriccionFk       INT             NOT NULL,
    observacion           VARCHAR(200)    NULL,
    CONSTRAINT PkEstudianteRestriccion PRIMARY KEY (idEstudianteFk, idRestriccionFk),
    CONSTRAINT FkErEstudiante   FOREIGN KEY (idEstudianteFk) REFERENCES per.Estudiante(idEstudiante),
    CONSTRAINT FkErRestriccion  FOREIGN KEY (idRestriccionFk) REFERENCES com.RestriccionAlimentaria(idRestriccion)
);
GO

CREATE TABLE com.SuscripcionComedor
(
    idSuscripcionComedor INT            IDENTITY(1,1) NOT NULL,
    idEstudianteFk       INT            NOT NULL,
    idGestionFk          INT            NOT NULL,
    tipoPlan             VARCHAR(20)    NOT NULL DEFAULT 'Mensual', 
    fechaInicio          DATE           NOT NULL,
    fechaFin             DATE           NULL,
    estado               VARCHAR(20)    NOT NULL DEFAULT 'Activa',
    CONSTRAINT PkSuscripcionComedor PRIMARY KEY (idSuscripcionComedor),
    CONSTRAINT FkSuscComEstudiante FOREIGN KEY (idEstudianteFk) REFERENCES per.Estudiante(idEstudiante),
    CONSTRAINT FkSuscComGestion    FOREIGN KEY (idGestionFk) REFERENCES acad.Gestion(idGestion)
);
GO

CREATE TABLE com.ConsumoComedor
(
    idConsumo                 BIGINT        IDENTITY(1,1) NOT NULL,
    idSuscripcionComedorFk    INT           NOT NULL,
    idMenuFk                  INT           NOT NULL,
    fecha                     DATE          NOT NULL,
    consumido                 BIT           NOT NULL DEFAULT 1,
    CONSTRAINT PkConsumoComedor PRIMARY KEY (idConsumo),
    CONSTRAINT FkConsumoSuscripcion FOREIGN KEY (idSuscripcionComedorFk) REFERENCES com.SuscripcionComedor(idSuscripcionComedor),
    CONSTRAINT FkConsumoMenu        FOREIGN KEY (idMenuFk) REFERENCES com.Menu(idMenu)
);
GO

/* ============================================================================
   MÓDULO: bib (Biblioteca)
   ============================================================================ */

CREATE TABLE bib.Categoria
(
    idCategoria           INT             IDENTITY(1,1) NOT NULL,
    nombreCategoria       VARCHAR(80)     NOT NULL,   
    CONSTRAINT PkCategoria PRIMARY KEY (idCategoria)
);
GO

CREATE TABLE bib.Editorial
(
    idEditorial            INT            IDENTITY(1,1) NOT NULL,
    nombreEditorial        VARCHAR(100)   NOT NULL,
    CONSTRAINT PkEditorial PRIMARY KEY (idEditorial)
);
GO

CREATE TABLE bib.Autor
(
    idAutor                 INT            IDENTITY(1,1) NOT NULL,
    nombreCompleto          VARCHAR(150)   NOT NULL,
    nacionalidad            VARCHAR(60)    NULL,
    CONSTRAINT PkAutor PRIMARY KEY (idAutor)
);
GO

CREATE TABLE bib.Libro
(
    idLibro                   INT          IDENTITY(1,1) NOT NULL,
    isbn                      VARCHAR(20)  NULL,
    titulo                    VARCHAR(200) NOT NULL,
    idCategoriaFk             INT          NOT NULL,
    idEditorialFk             INT          NULL,
    anioPublicacion           SMALLINT     NULL,
    numeroPaginas             SMALLINT     NULL,
    CONSTRAINT PkLibro PRIMARY KEY (idLibro),
    CONSTRAINT FkLibroCategoria FOREIGN KEY (idCategoriaFk) REFERENCES bib.Categoria(idCategoria),
    CONSTRAINT FkLibroEditorial FOREIGN KEY (idEditorialFk) REFERENCES bib.Editorial(idEditorial)
);
GO

CREATE TABLE bib.LibroAutor
(
    idLibroFk               INT            NOT NULL,
    idAutorFk               INT            NOT NULL,
    CONSTRAINT PkLibroAutor PRIMARY KEY (idLibroFk, idAutorFk),
    CONSTRAINT FkLibroAutorLibro FOREIGN KEY (idLibroFk) REFERENCES bib.Libro(idLibro),
    CONSTRAINT FkLibroAutorAutor FOREIGN KEY (idAutorFk) REFERENCES bib.Autor(idAutor)
);
GO

CREATE TABLE bib.Ejemplar
(
    idEjemplar                INT          IDENTITY(1,1) NOT NULL,
    idLibroFk                 INT          NOT NULL,
    codigoInventario          VARCHAR(30)  NOT NULL,
    estadoFisico              VARCHAR(20)  NOT NULL DEFAULT 'Bueno', 
    disponible                BIT          NOT NULL DEFAULT 1,
    CONSTRAINT PkEjemplar PRIMARY KEY (idEjemplar),
    CONSTRAINT UqEjemplarCodigo UNIQUE (codigoInventario),
    CONSTRAINT FkEjemplarLibro FOREIGN KEY (idLibroFk) REFERENCES bib.Libro(idLibro)
);
GO

CREATE TABLE bib.Prestamo
(
    idPrestamo                   INT          IDENTITY(1,1) NOT NULL,
    idEjemplarFk                 INT          NOT NULL,
    idEstudianteFk               INT          NULL,
    idPersonalFk                 INT          NULL,
    fechaPrestamo                DATE         NOT NULL,
    fechaDevolucionEsperada      DATE         NOT NULL,
    fechaDevolucionReal          DATE         NULL,
    estado                       VARCHAR(20)  NOT NULL DEFAULT 'Prestado', 
    idPersonalAtiendeFk          INT          NOT NULL,
    CONSTRAINT PkPrestamo PRIMARY KEY (idPrestamo),
    CONSTRAINT FkPrestamoEjemplar  FOREIGN KEY (idEjemplarFk) REFERENCES bib.Ejemplar(idEjemplar),
    CONSTRAINT FkPrestamoEstudiante FOREIGN KEY (idEstudianteFk) REFERENCES per.Estudiante(idEstudiante),
    CONSTRAINT FkPrestamoPersonal   FOREIGN KEY (idPersonalFk) REFERENCES per.Personal(idPersonal),
    CONSTRAINT FkPrestamoAtiende    FOREIGN KEY (idPersonalAtiendeFk) REFERENCES per.Personal(idPersonal),
    CONSTRAINT ChkPrestamoSolicitante CHECK (
        (idEstudianteFk IS NOT NULL AND idPersonalFk IS NULL) OR
        (idEstudianteFk IS NULL AND idPersonalFk IS NOT NULL)
    )
);
GO

/* ============================================================================
   MÓDULO: sal (Salud / Enfermería)
   ============================================================================ */

CREATE TABLE sal.FichaMedica
(
    idFichaMedica               INT          IDENTITY(1,1) NOT NULL,
    idEstudianteFk              INT          NOT NULL,
    pesoKg                      DECIMAL(5,2) NULL,
    tallaCm                     DECIMAL(5,2) NULL,
    seguroMedico                VARCHAR(100) NULL,
    numeroPoliza                VARCHAR(50)  NULL,
    contactoEmergenciaNombre    VARCHAR(150) NULL,
    contactoEmergenciaTelefono  VARCHAR(20)  NULL,
    medicoCabecera              VARCHAR(150) NULL,
    telefonoMedico              VARCHAR(20)  NULL,
    observacionesGenerales      VARCHAR(500) NULL,
    fechaActualizacion          DATETIME     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PkFichaMedica PRIMARY KEY (idFichaMedica),
    CONSTRAINT UqFichaMedicaEstudiante UNIQUE (idEstudianteFk),
    CONSTRAINT FkFichaMedicaEstudiante FOREIGN KEY (idEstudianteFk) REFERENCES per.Estudiante(idEstudiante)
);
GO

CREATE TABLE sal.CondicionMedica
(
    idCondicion               INT          IDENTITY(1,1) NOT NULL,
    nombreCondicion           VARCHAR(100) NOT NULL,    
    tipo                      VARCHAR(30)  NOT NULL,   
    CONSTRAINT PkCondicionMedica PRIMARY KEY (idCondicion)
);
GO

CREATE TABLE sal.FichaCondicion
(
    idFichaMedicaFk             INT        NOT NULL,
    idCondicionFk               INT        NOT NULL,
    severidad                   VARCHAR(20) NULL,  
    tratamiento                 VARCHAR(300) NULL,
    CONSTRAINT PkFichaCondicion PRIMARY KEY (idFichaMedicaFk, idCondicionFk),
    CONSTRAINT FkFcFicha     FOREIGN KEY (idFichaMedicaFk) REFERENCES sal.FichaMedica(idFichaMedica),
    CONSTRAINT FkFcCondicion FOREIGN KEY (idCondicionFk) REFERENCES sal.CondicionMedica(idCondicion)
);
GO

CREATE TABLE sal.Vacuna
(
    idVacuna                   INT         IDENTITY(1,1) NOT NULL,
    nombreVacuna               VARCHAR(80) NOT NULL,
    CONSTRAINT PkVacuna PRIMARY KEY (idVacuna)
);
GO

CREATE TABLE sal.EstudianteVacuna
(
    idEstudianteVacuna            INT       IDENTITY(1,1) NOT NULL,
    idEstudianteFk                INT       NOT NULL,
    idVacunaFk                    INT       NOT NULL,
    fechaAplicacion               DATE      NOT NULL,
    dosis                         VARCHAR(20) NULL,
    CONSTRAINT PkEstudianteVacuna PRIMARY KEY (idEstudianteVacuna),
    CONSTRAINT FkEvEstudiante FOREIGN KEY (idEstudianteFk) REFERENCES per.Estudiante(idEstudiante),
    CONSTRAINT FkEvVacuna     FOREIGN KEY (idVacunaFk) REFERENCES sal.Vacuna(idVacuna)
);
GO

CREATE TABLE sal.VisitaEnfermeria
(
    idVisita                    BIGINT     IDENTITY(1,1) NOT NULL,
    idEstudianteFk              INT        NOT NULL,
    idPersonalAtiendeFk         INT        NOT NULL,
    fechaHora                   DATETIME   NOT NULL DEFAULT GETDATE(),
    motivo                      VARCHAR(300) NOT NULL,
    sintomas                    VARCHAR(300) NULL,
    tratamientoAplicado         VARCHAR(300) NULL,
    requirioRetiro              BIT        NOT NULL DEFAULT 0,
    notificadoTutor             BIT        NOT NULL DEFAULT 0,
    CONSTRAINT PkVisitaEnfermeria PRIMARY KEY (idVisita),
    CONSTRAINT FkVisitaEstudiante FOREIGN KEY (idEstudianteFk) REFERENCES per.Estudiante(idEstudiante),
    CONSTRAINT FkVisitaPersonal   FOREIGN KEY (idPersonalAtiendeFk) REFERENCES per.Personal(idPersonal)
);
GO

/* ============================================================================
   MÓDULO: ext (Actividades Extracurriculares)
   ============================================================================ */

CREATE TABLE ext.CategoriaActividad
(
    idCategoriaActividad       INT         IDENTITY(1,1) NOT NULL,
    nombreCategoria            VARCHAR(60) NOT NULL,    
    CONSTRAINT PkCategoriaActividad PRIMARY KEY (idCategoriaActividad)
);
GO

CREATE TABLE ext.ActividadExtracurricular
(
    idActividad                  INT       IDENTITY(1,1) NOT NULL,
    idCategoriaActividadFk       INT       NOT NULL,
    nombreActividad              VARCHAR(100) NOT NULL,  
    descripcion                  VARCHAR(300) NULL,
    idPersonalEncargadoFk        INT       NOT NULL,
    idAmbienteFk                 INT       NULL,
    cupoMaximo                   SMALLINT  NULL,
    costoAdicional               DECIMAL(8,2) NOT NULL DEFAULT 0,
    CONSTRAINT PkActividadExtracurricular PRIMARY KEY (idActividad),
    CONSTRAINT FkActividadCategoria FOREIGN KEY (idCategoriaActividadFk) REFERENCES ext.CategoriaActividad(idCategoriaActividad),
    CONSTRAINT FkActividadPersonal  FOREIGN KEY (idPersonalEncargadoFk) REFERENCES per.Personal(idPersonal),
    CONSTRAINT FkActividadAmbiente  FOREIGN KEY (idAmbienteFk) REFERENCES inf.Ambiente(idAmbiente)
);
GO

CREATE TABLE ext.HorarioActividad
(
    idHorarioActividad          INT        IDENTITY(1,1) NOT NULL,
    idActividadFk               INT        NOT NULL,
    diaSemana                   TINYINT    NOT NULL,
    horaInicio                  TIME       NOT NULL,
    horaFin                     TIME       NOT NULL,
    CONSTRAINT PkHorarioActividad PRIMARY KEY (idHorarioActividad),
    CONSTRAINT FkHorarioActActividad FOREIGN KEY (idActividadFk) REFERENCES ext.ActividadExtracurricular(idActividad),
    CONSTRAINT ChkHorarioActDia CHECK (diaSemana BETWEEN 1 AND 7)
);
GO

CREATE TABLE ext.InscripcionActividad
(
    idInscripcionActividad        INT      IDENTITY(1,1) NOT NULL,
    idEstudianteFk                INT      NOT NULL,
    idActividadFk                 INT      NOT NULL,
    idGestionFk                   INT      NOT NULL,
    fechaInscripcion              DATE     NOT NULL,
    estado                        VARCHAR(20) NOT NULL DEFAULT 'Activa',
    CONSTRAINT PkInscripcionActividad PRIMARY KEY (idInscripcionActividad),
    CONSTRAINT UqInscActEstActGest UNIQUE (idEstudianteFk, idActividadFk, idGestionFk),
    CONSTRAINT FkInscActEstudiante FOREIGN KEY (idEstudianteFk) REFERENCES per.Estudiante(idEstudiante),
    CONSTRAINT FkInscActActividad  FOREIGN KEY (idActividadFk) REFERENCES ext.ActividadExtracurricular(idActividad),
    CONSTRAINT FkInscActGestion    FOREIGN KEY (idGestionFk) REFERENCES acad.Gestion(idGestion)
);
GO

CREATE TABLE ext.LogroActividad
(
    idLogro                        BIGINT  IDENTITY(1,1) NOT NULL,
    idInscripcionActividadFk       INT     NOT NULL,
    nombreLogro                    VARCHAR(150) NOT NULL,   
    fechaLogro                     DATE    NOT NULL,
    nivelCompetencia               VARCHAR(50)  NULL,    
    CONSTRAINT PkLogroActividad PRIMARY KEY (idLogro),
    CONSTRAINT FkLogroInscripcion FOREIGN KEY (idInscripcionActividadFk) REFERENCES ext.InscripcionActividad(idInscripcionActividad)
);
GO

/* ============================================================================
   MÓDULO: evt (Eventos Institucionales)
   ============================================================================ */

CREATE TABLE evt.TipoEvento
(
    idTipoEvento               INT         IDENTITY(1,1) NOT NULL,
    nombreTipo                 VARCHAR(60) NOT NULL,    
    CONSTRAINT PkTipoEvento PRIMARY KEY (idTipoEvento)
);
GO

CREATE TABLE evt.Evento
(
    idEvento                     INT       IDENTITY(1,1) NOT NULL,
    idTipoEventoFk               INT       NOT NULL,
    nombreEvento                 VARCHAR(150) NOT NULL,
    descripcion                  VARCHAR(500) NULL,
    fechaInicio                  DATETIME  NOT NULL,
    fechaFin                     DATETIME  NOT NULL,
    idAmbienteFk                 INT       NULL,
    idPersonalOrganizaFk         INT       NOT NULL,
    dirigidoA                    VARCHAR(50) NOT NULL DEFAULT 'Toda la comunidad', 
    CONSTRAINT PkEvento PRIMARY KEY (idEvento),
    CONSTRAINT FkEventoTipo     FOREIGN KEY (idTipoEventoFk) REFERENCES evt.TipoEvento(idTipoEvento),
    CONSTRAINT FkEventoAmbiente FOREIGN KEY (idAmbienteFk) REFERENCES inf.Ambiente(idAmbiente),
    CONSTRAINT FkEventoPersonal FOREIGN KEY (idPersonalOrganizaFk) REFERENCES per.Personal(idPersonal)
);
GO

/* ============================================================================
   MÓDULO: comu (Comunicación)
   ============================================================================ */

CREATE TABLE comu.TipoComunicado
(
    idTipoComunicado  INT             IDENTITY(1,1) NOT NULL,
    nombreTipo        VARCHAR(60)     NOT NULL,
    CONSTRAINT PkTipoComunicado PRIMARY KEY (idTipoComunicado)
);
GO

CREATE TABLE comu.Comunicado
(
    idComunicado            INT             IDENTITY(1,1) NOT NULL,
    idTipoComunicadoFk      INT             NOT NULL,
    titulo                  VARCHAR(150)    NOT NULL,
    mensaje                 VARCHAR(MAX)    NOT NULL,
    fechaEnvio              DATETIME        NOT NULL DEFAULT GETDATE(),
    idPersonalRemitenteFk   INT             NOT NULL,
    CONSTRAINT PkComunicado PRIMARY KEY (idComunicado),
    CONSTRAINT FkComunicadoTipo FOREIGN KEY (idTipoComunicadoFk) REFERENCES comu.TipoComunicado(idTipoComunicado),
    CONSTRAINT FkComunicadoPersonal FOREIGN KEY (idPersonalRemitenteFk) REFERENCES per.Personal(idPersonal)
);
GO

-- Fin del script OLTP
