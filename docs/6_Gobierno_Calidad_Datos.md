# 🛡️ Gobierno, Calidad y Seguridad de Datos (Data Governance)

![Gobernanza](https://img.shields.io/badge/Gobernanza_de_Datos-DAMA_DMBOK-1A5276?style=for-the-badge&logo=databricks&logoColor=white)
![Calidad](https://img.shields.io/badge/Calidad_de_Datos-Data_Quality_Services-27AE60?style=for-the-badge&logo=microsoft&logoColor=white)

El gobierno de datos es el marco de políticas, procesos y métricas que garantizan que los datos del **Colegio San Francisco** sean un activo estratégico, seguro y de alta calidad. 

---

## 1. 🧹 Framework de Calidad de Datos (DQA - Data Quality Assurance)

Para asegurar la veracidad de la información que llega a los tableros de Power BI, nuestro pipeline ETL en SSIS implementa reglas estrictas basadas en las 6 dimensiones de la calidad de datos de DAMA:

| Dimensión | Definición | Implementación en ETL |
| :--- | :--- | :--- |
| **Completitud** | Proporción de datos requeridos que están presentes. | Uso de *Conditional Splits* para detectar nulos en `idEstudiante` o `montoTotal`. Los nulos se envían a una tabla de cuarentena. |
| **Exactitud** | Grado en que los datos reflejan fielmente el mundo real. | Tablas de *Lookup* contra catálogos (ej. Departamentos, Tipos de Documento) para validar códigos correctos. |
| **Consistencia** | Ausencia de contradicciones entre distintas tablas. | Integridad referencial forzada en el Data Warehouse mediante Foreign Keys (FK) hacia dimensiones con conformadas. |
| **Validez** | Cumplimiento de formatos, tipos y rangos de valor. | *Derived Columns* en SSIS usan `(DT_DATE)` o RegEx para validar correos, teléfonos y fechas de nacimiento coherentes. |
| **Unicidad** | Ninguna entidad existe más de una vez en el conjunto de datos. | Uso de `Sort` con eliminación de duplicados y *Fuzzy Grouping* en SSIS para limpiar nombres de tutores repetidos. |
| **Oportunidad** | Los datos representan el estado actual y están disponibles a tiempo. | El paquete ETL se ejecuta mediante SQL Server Agent cada noche a las 02:00 AM para asegurar frescura diaria (T+1). |

---

## 2. 🔐 Seguridad y Privacidad de la Información (Data Privacy)

Al tratar con información sensible de menores de edad y registros financieros, la arquitectura implementa los siguientes controles:

### 2.1. Seguridad a Nivel de Fila (RLS) en Power BI
Se aplica RLS dinámico utilizando la función `USERPRINCIPALNAME()` en DAX. 
* **Docentes**: Solo pueden ver el rendimiento académico de los cursos donde tienen una asignación (`AsignacionDocente`).
* **Finanzas**: Acceso irrestricto al Datamart Financiero, pero bloqueado para expedientes de enfermería (Salud).
* **Directores**: Acceso consolidado a toda su sección o nivel educativo (Primaria / Secundaria).

### 2.2. Enmascaramiento Dinámico de Datos (Dynamic Data Masking)
En SQL Server 2022, las columnas altamente sensibles del OLTP (y opcionalmente del DW) se enmascaran para roles no administrativos.

```sql
-- Ejemplo de Enmascaramiento de Correo y Teléfono en el DW
ALTER TABLE dim.DimPadreTutor
ALTER COLUMN correoElectronico ADD MASKED WITH (FUNCTION = 'email()');

ALTER TABLE dim.DimPadreTutor
ALTER COLUMN telefono ADD MASKED WITH (FUNCTION = 'default()');
```

---

## 3. 📝 Master Data Management (MDM)
Se utilizan las **Dimensiones Conformes** del framework de Kimball para fungir como nuestros "Golden Records" o Datos Maestros.

* **La Dimensión Estudiante (`dim.DimEstudiante`)**: Centraliza la identidad del estudiante. En lugar de tener un "estudiante académico", un "estudiante financiero" y un "estudiante de biblioteca", existe un único registro maestro vinculado a todos los Datamarts (`FactRendimiento`, `FactFacturacion`, `FactPrestamoLibro`).
* **Gestión de Cambios**: Mediante SCD (Slowly Changing Dimensions) Tipo 2, se mantiene un historial inmutable de cualquier cambio de dirección, tutor o estado civil del registro maestro, asegurando la trazabilidad.

```mermaid
graph TD
    A[Sistemas Fuente] -->|Extracción| B(Área de Staging)
    B -->|Limpieza & DQS| C{Master Data Services}
    C -->|Golden Record| D[Data Warehouse]
    D -->|Dimensión Conforme| E(DimEstudiante)
    E --> F[FactAcad]
    E --> G[FactFin]
    E --> H[FactTrans]
```
