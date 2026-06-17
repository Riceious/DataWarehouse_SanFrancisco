# 📘 Diccionario de Datos del Data Warehouse (DW_ColegioSanFrancisco)

![Data Dictionary](https://img.shields.io/badge/Data_Dictionary-Reference-0052CC?style=for-the-badge&logo=confluence&logoColor=white)

El Diccionario de Datos es un componente crítico del Gobierno de Datos. Define explícitamente el significado, el tipo de dato y el origen de cada campo en el Data Warehouse, permitiendo que analistas de negocio, científicos de datos y desarrolladores hablen un lenguaje estandarizado.

---

## 🧩 1. Tablas de Dimensiones Conformes (`dim.*`)

### `dim.DimEstudiante`
Representa al alumno de la institución. Centraliza el perfil demográfico. Implementa SCD Tipo 2 para trazar cambios de situación.

| Nombre de Columna | Tipo de Dato | Llave | Descripción | Origen Lógico (OLTP) |
| :--- | :--- | :---: | :--- | :--- |
| `idEstudianteSk` | `INT` | **PK** | Surrogate Key (Incremental) de la dimensión. | - (Generado en ETL) |
| `idEstudianteNk` | `INT` | NK | Natural Key. Identificador interno de sistema. | `per.Estudiante.idEstudiante` |
| `codigoEstudiante` | `VARCHAR(20)` | | Matrícula o RUT público del estudiante. | `per.Estudiante.codigoEstudiante` |
| `nombreCompleto` | `VARCHAR(200)`| | Nombre completo concatenado para facilitar visualización. | `per.Persona.nombres` + apellidos |
| `sexo` | `VARCHAR(20)` | | Género biológico del estudiante ('Masculino', 'Femenino'). | `seg.Sexo.descripcion` |
| `FechaInicioVigencia` | `DATE` | | [Auditoría SCD2] Inicio de validez de este registro. | - (Generado en ETL) |
| `EsVigente` | `BIT` | | [Auditoría SCD2] 1 si es el registro actual, 0 si es histórico. | - (Generado en ETL) |

### `dim.DimTiempo`
La dimensión más crítica. Permite hacer *Time Intelligence* en Power BI (YTD, MTD, SAMEPERIODLASTYEAR).

| Nombre de Columna | Tipo de Dato | Llave | Descripción | Origen |
| :--- | :--- | :---: | :--- | :--- |
| `idTiempoSk` | `INT` | **PK** | Llave inteligente en formato `YYYYMMDD` (ej. 20260617). | Generado por Script |
| `Fecha` | `DATE` | | Fecha estándar de base de datos. | Generado por Script |
| `Trimestre` | `TINYINT` | | Trimestre del año (1 a 4). | `DATEPART(QUARTER)` |
| `EsFinDeSemana` | `BIT` | | 1 si es Sábado o Domingo, 0 si es día de semana. | Evaluación de Día |

---

## 📈 2. Datamart Académico (`factAcad.*`)

### `factAcad.FactRendimiento`
**Granularidad:** Un registro por cada Estudiante, que toma una Evaluación específica, de una Materia en un Curso.
**Tipo de Tabla:** Hechos Transaccionales.

| Nombre de Columna | Tipo de Dato | Llave | Descripción |
| :--- | :--- | :---: | :--- |
| `idTiempoSk` | `INT` | **FK** | Referencia a la fecha en que se tomó o registró la evaluación. |
| `idEstudianteSk` | `INT` | **FK** | Alumno evaluado. |
| `idMateriaSk` | `INT` | **FK** | Materia correspondiente (ej. 'Matemáticas', 'Física'). |
| `idTipoEvaluacionSk`| `INT` | **FK** | Tipo de la evaluación (Parcial, Final, Proyecto). |
| `notaObtenida` | `DECIMAL(5,2)`| **Medida**| La calificación que obtuvo el estudiante en la prueba. |
| `aprobado` | `BIT` | **Medida**| Booleano: 1 si aprobó, 0 si reprobó (precalculado en ETL). |

### `factAcad.FactAsistencia`
**Granularidad:** Un registro por Estudiante y Curso acumulado mensualmente.
**Tipo de Tabla:** Hechos Snapshot Periódico.

| Nombre de Columna | Tipo de Dato | Llave | Descripción |
| :--- | :--- | :---: | :--- |
| `idTiempoMesSk` | `INT` | **FK** | Referencia al mes reportado (Suele ser el día 1 del mes). |
| `diasPresentes` | `SMALLINT` | **Medida**| Total de días que asistió. |
| `diasAusentes` | `SMALLINT` | **Medida**| Total de faltas injustificadas. |
| `tasaAsistencia`| `DECIMAL(5,2)`| **Medida**| KPI Precalculado: (diasPresentes / TotalDíasLectivos) * 100. |
| `enRiesgo` | `BIT` | **Medida**| 1 si `tasaAsistencia` es menor al mínimo exigido por ley (ej. 80%). |

---

## 💰 3. Datamart Financiero (`factFin.*`)

### `factFin.FactFacturacionYPago`
**Granularidad:** Un registro a nivel de Detalle de Factura o concepto cobrado.

| Nombre de Columna | Tipo de Dato | Llave | Descripción |
| :--- | :--- | :---: | :--- |
| `idTiempoSk` | `INT` | **FK** | Fecha de emisión / vencimiento / pago según análisis. |
| `idPadreTutorSk` | `INT` | **FK** | Tutor responsable del pago. |
| `montoGenerado` | `DECIMAL(10,2)`| **Medida**| Dinero facturado por la institución. |
| `montoDescuento` | `DECIMAL(10,2)`| **Medida**| Descuentos aplicados (ej. por concepto de `DimTipoBeca`). |
| `montoPagado` | `DECIMAL(10,2)`| **Medida**| Dinero realmente ingresado en caja. |
| `diasMora` | `INT` | **Medida**| KPI: Diferencia entre Fecha de Pago y Fecha de Vencimiento. |
| `pagadoATiempo` | `BIT` | **Medida**| 1 si pagó antes o el mismo día del vencimiento. |
