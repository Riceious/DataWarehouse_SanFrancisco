# ⚙️ Diccionario de Extracción ETL (SSIS) - Dimensiones

A continuación se detallan las consultas SQL de origen utilizadas en los componentes *OLE DB Source* dentro de los *Data Flow Tasks* de SSIS para poblar las 18 dimensiones del Data Warehouse.

## Módulo Personas y Académico

### 1. Dimensión Padre/Tutor (`dim.DimPadreTutor`)
```sql
SELECT 
    pt.idPadreTutor as idPadreTutorNk,
    CAST(p.nombres + ' ' + p.apellidoPaterno + ISNULL(' ' + p.apellidoMaterno, '') AS VARCHAR(200)) as nombreCompleto,
    CAST(pt.ocupacion AS VARCHAR(100)) as ocupacion,
    CAST(pt.esResponsablePago AS BIT) as esResponsablePago,
    CAST(ISNULL(p.telefonoPrincipal, p.telefonoSecundario) AS VARCHAR(20)) as telefono,
    CAST(p.correoElectronico AS VARCHAR(120)) as correoElectronico
FROM OltpSanFrancisco.per.PadreTutor pt
INNER JOIN OltpSanFrancisco.per.Persona p ON pt.idPersonaFk = p.idPersona;
```

### 2. Dimensión Personal (`dim.DimPersonal`)
```sql
SELECT 
    emp.idPersonal as idPersonalNk,
    CAST(emp.codigoEmpleado AS VARCHAR(20)) as codigoEmpleado,
    CAST(p.nombres + ' ' + p.apellidoPaterno + ISNULL(' ' + p.apellidoMaterno, '') AS VARCHAR(200)) as nombreCompleto,
    CAST(c.nombreCargo AS VARCHAR(80)) as cargo,
    CAST(c.esDocente AS BIT) as esDocente,
    CAST(ISNULL(esp.nombreEspecialidad, 'Sin Especialidad') AS VARCHAR(100)) as especialidad,
    CAST(emp.turno AS VARCHAR(10)) as turno,
    emp.fechaContratacion,
    CAST(emp.activo AS BIT) as activo
FROM OltpSanFrancisco.per.Personal emp
INNER JOIN OltpSanFrancisco.per.Persona p ON emp.idPersonaFk = p.idPersona
INNER JOIN OltpSanFrancisco.per.Cargo c ON emp.idCargoFk = c.idCargo
LEFT JOIN (
    SELECT idPersonalFk, MIN(idEspecialidadFk) as idEspecialidadFk
    FROM OltpSanFrancisco.per.PersonalEspecialidad
    GROUP BY idPersonalFk
) pe ON emp.idPersonal = pe.idPersonalFk
LEFT JOIN OltpSanFrancisco.per.Especialidad esp ON pe.idEspecialidadFk = esp.idEspecialidad;
```

### 3. Dimensión Curso (`dim.DimCurso`)
```sql
SELECT 
    c.idCurso as idCursoNk,
    CAST(n.nombreNivel AS VARCHAR(20)) as nivel,
    CAST(g.numeroGrado AS TINYINT) as grado,
    CAST(g.nombreGrado AS VARCHAR(30)) as nombreGrado,
    CAST(c.paralelo AS CHAR(2)) as paralelo,
    CAST(c.turno AS VARCHAR(10)) as turno,
    CAST(n.nombreNivel + ' - ' + g.nombreGrado + ' ' + c.paralelo AS VARCHAR(50)) as descripcionCurso,
    CAST(c.capacidadMax AS SMALLINT) as capacidadMaxima
FROM OltpSanFrancisco.acad.Curso c
INNER JOIN OltpSanFrancisco.acad.Grado g ON c.idGradoFk = g.idGrado
INNER JOIN OltpSanFrancisco.acad.NivelEducativo n ON g.idNivelFk = n.idNivel;
```

### 4. Dimensión Materia (`dim.DimMateria`)
```sql
SELECT 
    m.idMateria as idMateriaNk,
    CAST(m.nombreMateria AS VARCHAR(100)) as nombreMateria,
    CAST(a.nombreArea AS VARCHAR(80)) as area,
    CAST(m.esTroncal AS BIT) as esTroncal,
    CAST(m.esIdiomaExtranjero AS BIT) as esIdiomaExtranjero
FROM OltpSanFrancisco.acad.Materia m
INNER JOIN OltpSanFrancisco.acad.AreaCurricular a ON m.idAreaFk = a.idArea;
```

### 5. Dimensión Tipo Evaluación (`factAcad.DimTipoEvaluacion`)
```sql
SELECT 
    idTipoEvaluacion as idTipoEvaluacionNk,
    CAST(nombreTipo AS VARCHAR(50)) as nombreTipo,
    CAST(ponderacionPct AS DECIMAL(5,2)) as ponderacionPct
FROM OltpSanFrancisco.acad.TipoEvaluacion;
```

### 6. Dimensión Tipo Asistencia (`factAcad.DimTipoAsistencia`)
```sql
SELECT 
    idTipoAsistencia as idTipoAsistenciaNk,
    CAST(nombreTipo AS VARCHAR(30)) as nombreTipo,
    CAST(afectaNegativamente AS BIT) as afectaNegativamente
FROM OltpSanFrancisco.acad.TipoAsistencia;
```

## Módulo Financiero

### 7. Dimensión Concepto Cobro (`factFin.DimConceptoCobro`)
```sql
SELECT 
    idConcepto as idConceptoCobroNk, 
    CAST(nombreConcepto AS VARCHAR(80)) as nombreConcepto, 
    CAST(esRecurrente AS BIT) as esRecurrente 
FROM OltpSanFrancisco.fin.ConceptoCobro;
```

### 8. Dimensión Método Pago (`factFin.DimMetodoPago`)
```sql
SELECT 
    idMetodoPago as idMetodoPagoNk, 
    CAST(nombreMetodo AS VARCHAR(40)) as nombreMetodo 
FROM OltpSanFrancisco.fin.MetodoPago;
```

### 9. Dimensión Tipo Beca (`factFin.DimTipoBeca`)
```sql
SELECT 
    idTipoBeca as idTipoBecaNk, 
    CAST(nombreBeca AS VARCHAR(100)) as nombreBeca, 
    CAST(porcentajeDescuento AS DECIMAL(5,2)) as porcentajeDescuento 
FROM OltpSanFrancisco.fin.TipoBeca;
```

## Módulo Transporte

### 10. Dimensión Vehículo (`factTrans.DimVehiculo`)
```sql
SELECT 
    idVehiculo as idVehiculoNk, 
    CAST(placa AS VARCHAR(15)) as placa, 
    CAST(marca AS VARCHAR(40)) as marca, 
    CAST(capacidadAsientos AS SMALLINT) as capacidadAsientos 
FROM OltpSanFrancisco.trans.Vehiculo;
```

### 11. Dimensión Ruta (`factTrans.DimRuta`)
> [!WARNING]
> Debes ejecutar este flujo DESPUÉS de haber cargado Vehículo y Personal.
```sql
SELECT    
    r.idRuta as idRutaNk,
    CAST(r.nombreRuta AS VARCHAR(80)) as nombreRuta,
    CAST(r.turno AS VARCHAR(10)) as turno,
    v.idVehiculoSk as idVehiculoFk,
    p.idPersonalSk as idPersonalChoferFk
FROM OltpSanFrancisco.trans.Ruta r
INNER JOIN DW_ColegioSanFrancisco.factTrans.DimVehiculo v ON r.idVehiculoFk = v.idVehiculoNk
INNER JOIN DW_ColegioSanFrancisco.dim.DimPersonal p ON r.idPersonalChoferFk = p.idPersonalNk;
```

## Módulo Comedor

### 12. Dimensión Menú (`factCom.DimMenu`)
```sql
SELECT    
    m.idMenu as idMenuNk,
    CAST(tm.nombreTipo AS VARCHAR(50)) as tipoMenu,
    CAST(m.descripcion AS VARCHAR(300)) as descripcion,
    CAST(m.costo AS DECIMAL(8,2)) as costo
FROM OltpSanFrancisco.com.Menu m
INNER JOIN OltpSanFrancisco.com.TipoMenu tm ON m.idTipoMenuFk = tm.idTipoMenu;
```

### 13. Dimensión Restricción Alimentaria (`factCom.DimRestriccionAlimentaria`)
```sql
SELECT 
    idRestriccion as idRestriccionNk, 
    CAST(nombreRestriccion AS VARCHAR(80)) as nombreRestriccion 
FROM OltpSanFrancisco.com.RestriccionAlimentaria;
```

## Módulo Biblioteca

### 14. Dimensión Libro (`factBib.DimLibro`)
```sql
SELECT    
    l.idLibro as idLibroNk,
    CAST(l.titulo AS VARCHAR(200)) as titulo,
    CAST(c.nombreCategoria AS VARCHAR(80)) as categoria,
    CAST(e.nombreEditorial AS VARCHAR(100)) as editorial,
    CAST((SELECT TOP 1 a.nombreCompleto FROM OltpSanFrancisco.bib.LibroAutor la INNER JOIN OltpSanFrancisco.bib.Autor a ON la.idAutorFk = a.idAutor WHERE la.idLibroFk = l.idLibro) AS VARCHAR(150)) as autorPrincipal,
    CAST(l.anioPublicacion AS SMALLINT) as anioPublicacion
FROM OltpSanFrancisco.bib.Libro l
INNER JOIN OltpSanFrancisco.bib.Categoria c ON l.idCategoriaFk = c.idCategoria
LEFT JOIN OltpSanFrancisco.bib.Editorial e ON l.idEditorialFk = e.idEditorial;
```

## Módulo Salud

### 15. Dimensión Condición Médica (`factSal.DimCondicionMedica`)
```sql
SELECT 
    idCondicion as idCondicionNk, 
    CAST(nombreCondicion AS VARCHAR(100)) as nombreCondicion, 
    CAST(tipo AS VARCHAR(30)) as tipoCondicion 
FROM OltpSanFrancisco.sal.CondicionMedica;
```

## Módulo Extracurricular

### 16. Dimensión Actividad (`factExt.DimActividad`)
> [!WARNING]
> Ejecutar DESPUÉS de haber cargado Personal.
```sql
SELECT    
    a.idActividad as idActividadNk,
    CAST(a.nombreActividad AS VARCHAR(100)) as nombreActividad,
    CAST(ca.nombreCategoria AS VARCHAR(60)) as categoriaActividad,
    p.idPersonalSk as idPersonalEncargadoFk,
    CAST(a.costoAdicional AS DECIMAL(8,2)) as costoAdicional
FROM OltpSanFrancisco.ext.ActividadExtracurricular a
INNER JOIN OltpSanFrancisco.ext.CategoriaActividad ca ON a.idCategoriaActividadFk = ca.idCategoriaActividad
INNER JOIN DW_ColegioSanFrancisco.dim.DimPersonal p ON a.idPersonalEncargadoFk = p.idPersonalNk;
```

## Módulos Eventos y Comunicación

### 17. Dimensión Evento (`factEvt.DimEvento`)
```sql
SELECT    
    e.idEvento as idEventoNk,
    CAST(e.nombreEvento AS VARCHAR(150)) as nombreEvento,
    CAST(te.nombreTipo AS VARCHAR(60)) as tipoEvento,
    CAST(e.dirigidoA AS VARCHAR(50)) as dirigidoA,
    CAST(e.fechaInicio AS DATE) as fechaEvento
FROM OltpSanFrancisco.evt.Evento e
INNER JOIN OltpSanFrancisco.evt.TipoEvento te ON e.idTipoEventoFk = te.idTipoEvento;
```

### 18. Dimensión Tipo Comunicado (`factComu.DimTipoComunicado`)
```sql
SELECT 
    idTipoComunicado as idTipoComunicadoNk, 
    CAST(nombreTipo AS VARCHAR(60)) as nombreTipo 
FROM OltpSanFrancisco.comu.TipoComunicado;
```
