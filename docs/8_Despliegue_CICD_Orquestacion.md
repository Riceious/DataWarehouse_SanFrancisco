# 🚀 Estrategia de Despliegue, Orquestación y CI/CD

![DevOps](https://img.shields.io/badge/CI%2FCD-Azure_DevOps-0078D7?style=for-the-badge&logo=azure-devops&logoColor=white)
![SQL Agent](https://img.shields.io/badge/Orquestaci%C3%B3n-SQL_Server_Agent-CC2927?style=for-the-badge&logo=microsoft-sql-server&logoColor=white)

El ecosistema de Data Warehousing del Colegio San Francisco no termina en la codificación. Para ser considerado un entorno empresarial ("Enterprise"), la solución se rige bajo un modelo de entrega continua y despliegue automatizado.

---

## 1. Integración y Entrega Continua (CI/CD)

El repositorio de GitHub (`main`) actúa como la fuente de la verdad para todo el código DDL (bases de datos), los paquetes SSIS (`.dtsx`) y el modelo de Power BI (`.pbix` / PBIP).

### Workflow Propuesto (GitHub Actions / Azure Pipelines)
1. **Control de Código Fuente (Git)**: Los ingenieros desarrollan en ramas `feature/*` y realizan Pull Requests hacia `main`.
2. **Construcción (Build)**: 
   - Para **SQL**: Se utilizan *DACPACs* (Data-Tier Applications) para compilar las bases de datos `OltpSanFrancisco` y `DW_ColegioSanFrancisco` y verificar la validez sintáctica.
   - Para **SSIS**: Se construye el archivo de despliegue de proyecto `*.ispac`.
3. **Despliegue Automático (Deploy)**: 
   - El *DACPAC* se despliega mediante `SqlPackage.exe` en los entornos de QA y Producción.
   - El `.ispac` se implementa en el Catálogo de SSIS (`SSISDB`) del servidor destino.
   - Las credenciales y cadenas de conexión se inyectan a través de Variables de Entorno de SSIS.

---

## 2. Orquestación del Pipeline ETL (SQL Server Agent)

La ejecución del flujo ETL se automatiza utilizando los Trabajos (Jobs) de **SQL Server Agent**.

### Configuración del Job Nocturno (`Job_Carga_DW_Diaria`)
Este trabajo está programado para ejecutarse todos los días a las **02:00 AM** (cuando el sistema OLTP tiene mínima carga).

* **Paso 1: Extracción a Staging (02:00)**
  - Ejecuta el paquete `01_Extract_OLTP_to_STG.dtsx`.
  - Trunca las tablas de Staging y realiza una carga incremental basada en marcas de agua (Watermarking).
* **Paso 2: Procesamiento de Dimensiones (02:15)**
  - Ejecuta el paquete `02_Load_Dimensions.dtsx`.
  - Procesa SCDs (insertando nuevos registros, actualizando o caducando históricos).
* **Paso 3: Carga de Hechos (02:30)**
  - Ejecuta el paquete `03_Load_Facts.dtsx`.
  - Realiza búsquedas de llaves (Lookups) para obtener los `Surrogate Keys` de las dimensiones correspondientes e inserta la nueva data transaccional.
* **Paso 4: Procesamiento de Cubos/Modelos Tabulares (03:00)**
  - Envía un comando XMLA (o PowerShell) para refrescar el modelo semántico en Power BI Service o SSAS Tabular.

### Manejo de Errores y Alertas
- Si cualquier paso falla, se registra en la tabla `ctl.LogEjecucion` y se desencadena una alerta por correo electrónico utilizando `Database Mail` al equipo de Data Analytics.

---

## 3. Arquitectura de Actualización en Power BI (Gateway)

Para que el reporte de Power BI publicado en la nube (Power BI Service) pueda comunicarse de manera segura con el Data Warehouse On-Premise, se requiere el uso de un **On-Premises Data Gateway**.

```mermaid
sequenceDiagram
    participant User as Usuario Final (Power BI Service)
    participant Cloud as PBI Service
    participant Gateway as Data Gateway (On-Prem Server)
    participant DW as SQL Server (DW_SanFrancisco)

    User->>Cloud: Accede al Dashboard / Solicita actualización
    Cloud->>Gateway: Envía petición encriptada de refresh
    Gateway->>DW: Ejecuta consultas DAX/SQL locales
    DW-->>Gateway: Retorna dataset comprimido
    Gateway-->>Cloud: Carga data de forma segura
    Cloud-->>User: Refresca las visualizaciones
```

**Configuraciones Recomendadas:**
- **Modo de Conexión:** **Import Mode** para máximo rendimiento del motor VertiPaq, con refrescos programados (Schedule Refresh) cada 4 horas (en licencias Pro) o cada 30 min (Premium).
- En el caso del Datamart Académico en épocas de cierre de notas, se puede utilizar **DirectQuery** mixto para obtener las notas en tiempo real sin esperar la carga nocturna (Arquitectura Lambda/Híbrida).
