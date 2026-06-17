# 🏛️ Data Warehouse Corporativo - Colegio San Francisco

# 🏛️ Data Warehouse Corporativo y Business Intelligence - Colegio San Francisco

<div align="center">
   <img src="https://img.shields.io/badge/SQL_Server-2022-CC2927?style=for-the-badge&logo=microsoft-sql-server&logoColor=white" />
   <img src="https://img.shields.io/badge/ETL-SSIS-0078D7?style=for-the-badge&logo=microsoft-sql-server&logoColor=white" />
   <img src="https://img.shields.io/badge/Business_Intelligence-Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black" />
   <img src="https://img.shields.io/badge/Metodología-Ralph_Kimball-1E88E5?style=for-the-badge&logo=dataiku&logoColor=white" />
   <img src="https://img.shields.io/badge/Estado-Despliegue_Empresarial-27AE60?style=for-the-badge" />
</div>

<br>

> **Repositorio de Arquitectura Analítica de Nivel Empresarial** diseñado para centralizar, depurar y transformar los datos del ecosistema escolar (OLTP 3FN) en conocimiento estratégico, métricas de alto impacto (KPIs) y análisis predictivo. 

---

## 🗺️ Mapa del Ecosistema de Datos

Nuestra solución consolida **12 Datamarts distintos** bajo un único **Modelo Dimensional Conforme** de la metodología HEFESTO y Kimball. 

```mermaid
graph TD
    subgraph "1. Fuentes de Datos (OLTP Transaccional)"
        A1[(Módulo Académico)]
        A2[(Módulo Financiero)]
        A3[(Módulo Biblioteca, Comedor, RRHH)]
    end

    subgraph "2. Pipeline de Integración (SSIS ETL)"
        B[Staging Area]
        C((Data Quality Services & Limpieza))
        B --> C
    end

    subgraph "3. Enterprise Data Warehouse (EDW)"
        D[(DW_ColegioSanFrancisco)]
        E{Dimensiones Conformes SCD2}
        F[FactTables Académico, Finanzas...]
        D --- E
        D --- F
    end

    subgraph "4. Capa Semántica y Analítica (Power BI)"
        G[Modelo Tabular VertiPaq]
        H(Dashboards Directivos)
        I(Reportes Académicos)
        G --> H
        G --> I
    end

    A1 -->|SSIS Extract| B
    A2 -->|SSIS Extract| B
    A3 -->|SSIS Extract| B
    C -->|SSIS Transform & Load| D
    D -->|Import/DirectQuery| G
```

---

## 📂 Estructura Extensa del Proyecto

El proyecto está diseñado bajo prácticas estrictas de ingeniería de software para datos. Cada carpeta contiene componentes vitales para el ciclo de vida de los datos:

```text
📦 DataWarehouse_SanFrancisco
 ┣ 📂 docs/                                  # Documentación Exhaustiva y Gobernanza
 ┃ ┣ 📜 1_Arquitectura_Hefesto.md            # Definición de la metodología de construcción
 ┃ ┣ 📜 2_Modelo_Dimensional.md              # Diseño de Esquema en Estrella y Dimensiones
 ┃ ┣ 📜 3_Pipeline_ETL.md                    # Lógica de extracción, transformación y carga
 ┃ ┣ 📜 4_Capa_Semantica_DAX.md              # Patrones DAX, Inteligencia de Tiempo y RLS
 ┃ ┣ 📜 5_Diccionario_Extraccion_SSIS.md     # Mapeo de consultas de origen para Integración
 ┃ ┣ 📜 6_Gobierno_Calidad_Datos.md          # Reglas DQA, cuarentena y MDM (Master Data)
 ┃ ┣ 📜 7_Glosario_Terminologia_BI.md        # Definiciones técnicas (SCD, Surrogate Keys, etc)
 ┃ ┣ 📜 8_Despliegue_CICD_Orquestacion.md    # Pipelines DevOps, SQL Agent y Power BI Gateways
 ┃ ┗ 📜 9_Diccionario_Datos_DW.md            # Metadatos del Modelo Estrella
 ┣ 📂 sql/                                   # Repositorio de Código Base de Datos
 ┃ ┣ 📜 01_OLTP_SanFrancisco_Completo.sql    # DDL Completo del Origen (12 módulos, camelCase)
 ┃ ┗ 📜 02_DW_SanFrancisco_Completo.sql      # DDL Completo del DW (Columnstore, Dimensiones)
 ┣ 📂 ssis_etl/                              # Solución Enterprise SSIS (.sln / .dtproj)
 ┣ 📂 powerbi/                               # Modelos Semánticos (.pbix / .pbip)
 ┣ 📜 .gitignore
 ┗ 📜 README.md                              # Usted está aquí
```

---

## ⚙️ Características Técnicas Avanzadas

1. **Rendimiento Extremo**: Uso nativo de `CLUSTERED COLUMNSTORE INDEX` en SQL Server 2022 para las Tablas de Hechos, logrando compresiones de hasta 10x y velocidades de análisis fulgurantes.
2. **Historial y Trazabilidad**: Implementación de **Slowly Changing Dimensions (SCD Tipo 2)** en entidades core como `DimEstudiante` para no perder la "fotografía" histórica si un alumno cambia de estatus o tutor.
3. **Seguridad y Privacidad**: Diseño de perfiles asimétricos con **Row-Level Security (RLS)** bidireccional en Power BI, más *Dynamic Data Masking* en el backend para cumplir con leyes de protección de datos de menores.
4. **Gobierno de Datos**: Mecanismos de auditoría propios (`ctl.LogEjecucion`) para medir filas leídas, escritas y con error por cada ejecución del ETL. Todo es verificable.

---

### 👨‍💻 Acerca del Autor
Este repositorio ha sido arquitectado siguiendo estándares corporativos masivos, demostrando capacidad integral como **Data Engineer / BI Developer**, controlando la cadena completa de valor de los datos: desde la base de datos normalizada, la tubería ETL, el modelado dimensional, hasta el impacto final en los tableros de BI. de datos.

Para detalles profundos de implementación, revisar la carpeta `/docs`.
