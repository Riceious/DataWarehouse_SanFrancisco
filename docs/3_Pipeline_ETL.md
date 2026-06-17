# ⚙️ Ingeniería ETL: SQL Server Integration Services (SSIS)

El proceso **ETL (Extract, Transform, Load)** es el corazón de la integración de datos, responsable de extraer datos de múltiples fuentes, limpiarlos, transformarlos para adaptarlos a las necesidades de negocio y cargarlos en el Data Warehouse.

El pipeline fue orquestado en Visual Studio utilizando **SSIS**, aislando la ejecución mediante flujos de control dependientes y modulares.

## 1. Extracción (Extract)
La extracción obtiene los datos crudos del sistema fuente. Se realiza una extracción directa del motor SQL mediante conexiones `OLE DB` de alto rendimiento. Se empleó el uso de funciones T-SQL nativas para pre-transformar la data minimizando el uso de memoria (buffers) en SSIS:
*   Limpieza de valores nulos mediante `ISNULL() / COALESCE()`.
*   Alineación y casteo de tipos de datos mediante `CAST() / CONVERT()`.

## 2. Transformaciones Complejas (Transform)
La etapa de transformación aplica las reglas de negocio. Destaca la resolución de la tabla `FactAsistencia`, integrando lógicas algorítmicas directamente en el *Data Flow*:
```sql
-- Generación algorítmica del flag 'enRiesgo' en vuelo durante el pipeline:
CAST(
  CASE 
    WHEN ((SUM(CASE WHEN afectaNeg = 0 THEN 1 ELSE 0 END) * 100.0) / 22) < 80.0 THEN 1 
    ELSE 0 
  END AS BIT
) AS enRiesgo
```
Además, se realizan búsquedas (Lookups) contra las tablas de dimensiones para obtener las *Surrogate Keys* correspondientes.

## 3. Carga y Gobernanza (Load)
La fase de carga inserta los datos en el destino final (`DW_SanAndres`).
*   **Bulk Insert Optimizados:** Se utilizan modos de acceso de *Carga Rápida* (Fast Load) en los destinos OLE DB, con `CHECK CONSTRAINTS` deshabilitados temporalmente y controlados.
*   **Control de Fallos:** Mapeo paramétrico exacto de errores. La inserción se bloquea o desvía a una tabla de errores (salida de rechazos) si faltan métricas críticas como la `Tasa` o si el ID del calendario (`DimTiempo`) arroja un *Constraint Violation*.
*   **Auditoría:** Cada paquete actualiza tablas de log indicando filas leídas, filas insertadas, y tiempos de ejecución.
