# 🗄️ Diseño del Modelo Dimensional (Star Schema)

El **Star Schema** (Esquema en Estrella) es una arquitectura de modelo de datos donde una tabla de hechos central contiene métricas rodeada de tablas de dimensiones descriptivas. 

El diseño abandona las claves naturales (`Nk` - *Natural Keys*) del OLTP para adoptar **Claves Subrogadas (`Sk` - *Surrogate Keys*)** autoincrementales (enteros). Esto aísla el DW de refactorizaciones o reciclaje de claves en el sistema origen y acelera drásticamente la indexación y los JOINs.

## 1. Slowly Changing Dimensions (SCD Tipo 2)
Las *Slowly Changing Dimensions* (Dimensiones Lentamente Cambiantes) gestionan cómo se refleja el cambio de los atributos a lo largo del tiempo. 
El **Tipo 2** crea un nuevo registro cada vez que hay un cambio, preservando el historial completo. Se ha implementado en `Dim.DimEstudiante` para preservar la trazabilidad histórica de los alumnos:
*   `FechaInicioVigencia` (DATE): Indica cuándo el registro comenzó a ser válido.
*   `FechaFinVigencia` (DATE, NULLABLE): Indica cuándo el registro dejó de ser válido.
*   `EsVigente` (BIT): Flag rápido (1 o 0) para filtrar el estado actual sin comparar fechas.

## 2. FactRendimiento (Granularidad Fina)
La granularidad define el nivel de detalle de una sola fila en la tabla de hechos.
*   **Nivel de Detalle:** Una fila por estudiante, materia, bimestre y gestión. (Granularidad transaccional).
*   **Métricas:** `NotaObtenida`, `PromedioMateria`, `Aprobado` (Booleano evaluado en carga para evitar cálculos repetitivos).
*   **Volumen:** 2.007.120 registros consolidados, optimizados con índices Columnstore.

## 3. FactAsistencia (Periodic Snapshot)
Los hechos de *Instantánea Periódica* resumen la actividad al final de un período predefinido.
Para evitar la explosión combinatoria de datos diarios (167,260 registros origen por día), se modeló como una **Instantánea Mensual**:
*   **Nivel de Detalle:** Resumen mensual acumulado por estudiante y curso.
*   **Lógica Derivada:** Cálculo de `DiasPresentes`, `DiasAusentes` y `TasaAsistencia`.
*   **Volumen Optimizado:** Reducción a 9.557 registros analíticos ultra-rápidos que facilitan las tendencias temporales.
