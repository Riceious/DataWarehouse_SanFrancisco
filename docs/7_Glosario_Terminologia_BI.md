# 📖 Glosario y Terminología de Business Intelligence

![BI](https://img.shields.io/badge/Business_Intelligence-Terminology-8E44AD?style=for-the-badge&logo=bookmeter&logoColor=white)
![Kimball](https://img.shields.io/badge/Metodolog%C3%ADa-Ralph_Kimball-F39C12?style=for-the-badge&logo=dataiku&logoColor=white)

Este documento centraliza los conceptos técnicos y teóricos utilizados en la construcción del Data Warehouse del Colegio San Francisco. Es material de lectura obligatoria para ingenieros de datos y analistas BI que se integran al proyecto.

---

## 📊 Arquitectura de Datos

### 1. OLTP (On-Line Transactional Processing)
Sistemas optimizados para transacciones rápidas y concurrentes (INSERT, UPDATE, DELETE). El OLTP del colegio (`OltpSanFrancisco`) está en 3ra Forma Normal (3FN), minimizando la redundancia de datos. No es óptimo para consultas analíticas pesadas.

### 2. OLAP (On-Line Analytical Processing)
Sistemas optimizados para la lectura masiva y análisis multidimensional. Los datos se desnormalizan. Nuestro Data Warehouse (`DW_ColegioSanFrancisco`) es un sistema OLAP basado en estructuras de esquema en estrella.

### 3. Data Warehouse (DW)
Un repositorio central de datos integrados provenientes de una o múltiples fuentes disparatadas. Almacena datos históricos y actuales, utilizados para crear informes analíticos y cuadros de mando.

### 4. Datamart
Un subconjunto de un Data Warehouse orientado a una línea de negocio específica (ej. Datamart Académico, Datamart Financiero). En la metodología Kimball, el Data Warehouse es la unión lógica de todos los Datamarts de la organización mediante Dimensiones Conformes.

---

## 📐 Modelado Dimensional

### 5. Esquema en Estrella (Star Schema)
Arquitectura donde una tabla central de hechos está rodeada de tablas de dimensiones desnormalizadas. Recuerda la forma de una estrella. Proporciona consultas muy rápidas (JOINs simples) y es altamente intuitivo para herramientas como Power BI.

### 6. Tabla de Hechos (Fact Table)
Almacena métricas o eventos cuantitativos del negocio. Contiene claves foráneas hacia las dimensiones y medidas numéricas (ej. `montoPagado`, `notaObtenida`, `cantidadAsistencias`).
* **Hechos Transaccionales**: Ocurren en un momento específico (ej. un pago).
* **Hechos Snapshot (Periódicos)**: Muestran el estado en intervalos regulares (ej. saldos a fin de mes).
* **Factless Fact Tables (Tablas de Hechos sin Hechos)**: Registran eventos que no tienen métricas cuantificables (ej. asistencia de un estudiante un día específico; el hecho es "asistió").

### 7. Tablas de Dimensiones (Dimension Tables)
Almacenan atributos descriptivos (texto) que dan contexto a los números en las tablas de hechos. Responden a las preguntas: Quién, Qué, Dónde, Cuándo y Por Qué (ej. Estudiante, Curso, Tiempo).

### 8. Llaves Sustitutas (Surrogate Keys - SK)
Llaves primarias artificiales (generalmente enteros incrementales) creadas en el DW. Desvinculan el DW de las llaves primarias del sistema origen (`idPersona`). Esto permite manejar cambios en el origen y gestionar historiales (SCD).

### 9. Llaves Naturales (Business / Natural Keys - NK)
Identificador original del registro en el sistema fuente (ej. `codigoEstudiante`, o el `idPersona` del OLTP).

### 10. Dimensiones Lentamente Cambiantes (SCD - Slowly Changing Dimensions)
Técnicas para gestionar modificaciones en los atributos de las dimensiones con el tiempo.
* **SCD Tipo 1 (Sobrescribir)**: Actualiza el registro existente perdiendo el historial. Se usa para correcciones (ej. corregir la ortografía de un nombre).
* **SCD Tipo 2 (Historial completo)**: Crea una nueva fila en la dimensión con un nuevo `Surrogate Key`, marcando el registro anterior como "inactivo" y con una fecha de fin. Útil para mantener la trazabilidad (ej. un estudiante se muda de ciudad).
* **SCD Tipo 3 (Columnas alternativas)**: Agrega una nueva columna al registro para guardar el "estado previo" y el "estado actual".

### 11. Dimensión Conforme (Conformed Dimension)
Una dimensión que se utiliza de la misma manera en múltiples Datamarts (ej. `DimEstudiante` se enlaza con `FactRendimiento` y `FactFacturacion`). Es el "pegamento" que permite cruzar métricas de distintas áreas de negocio de la institución.

---

## ⚙️ Ingeniería ETL

### 12. ETL (Extract, Transform, Load)
Proceso que **Extrae** datos de las fuentes, los **Transforma** (limpieza, enriquecimiento, validación) y los **Carga** en el Data Warehouse. Herramienta utilizada: SSIS (SQL Server Integration Services).

### 13. Staging Area (Capa de Staging)
Un área de almacenamiento temporal (base de datos o zona de archivos) usada durante el proceso ETL. Los datos se extraen de las fuentes a esta zona casi sin transformaciones para minimizar el impacto (bloqueos) en el sistema transaccional vivo.

### 14. Watermarking (Marca de Agua / Carga Incremental)
Técnica para extraer únicamente los registros que han sido insertados o modificados desde la última extracción exitosa. Utiliza columnas de auditoría como `fecha_modificacion` y se almacena el último valor procesado en una tabla de control (`ctl.MarcaAgua`).

---

## 📈 Capa Semántica (Power BI)

### 15. Modelo Tabular (Analysis Services / Power BI)
Motor de análisis en memoria (VertiPaq) que comprime los datos de las columnas y permite cálculos a la velocidad del rayo utilizando el lenguaje DAX.

### 16. DAX (Data Analysis Expressions)
Lenguaje de fórmulas y consultas utilizado en Power BI. Permite crear medidas calculadas avanzadas, inteligencia de tiempo y filtros contextuales.

### 17. Contexto de Filtro y Contexto de Fila
Conceptos fundamentales de evaluación en DAX. El **Contexto de Fila** aplica al cálculo fila por fila (iteradores o columnas calculadas). El **Contexto de Filtro** es el conjunto de filtros aplicados por visualizaciones, slicers y cross-filtering que limitan los datos antes de calcular una medida.
