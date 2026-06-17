# 🏛️ Data Warehouse Corporativo - Colegio San Francisco

![SQL Server](https://img.shields.io/badge/SQL_Server-2019-CC2927?style=for-the-badge&logo=microsoft-sql-server&logoColor=white)
![SSIS](https://img.shields.io/badge/ETL-SSIS-0078D7?style=for-the-badge&logo=microsoft&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-DAX-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Univalle](https://img.shields.io/badge/Univalle-Ing_Sistemas_Informáticos-8B0000?style=for-the-badge)

## 📌 Resumen Ejecutivo
Diseño e implementación de un Data Warehouse bajo arquitectura *Star Schema* para la centralización analítica de procesos educativos multimodelo. El sistema procesa un volumen operacional de **5 millones de registros** (OLTP 3FN) distribuidos en 11 esquemas operativos, transformándolos en un almacén analítico optimizado. Este proyecto busca resolver problemas de rendimiento en consultas y centralizar la información para una toma de decisiones informada y estratégica.

**Postulante:** John Martin Zabaleta Cano  
**Institución:** Universidad Privada del Valle (Univalle) - Sede La Paz  
**Facultad:** Ingeniería  

## 📂 Estructura del Repositorio

```text
📦 DataWarehouse_SanFrancisco
 ┣ 📂 docs/                # Documentación técnica y arquitectónica
 ┃ ┣ 📜 1_Arquitectura_Hefesto.md
 ┃ ┣ 📜 2_Modelo_Dimensional.md
 ┃ ┣ 📜 3_Pipeline_ETL.md
 ┃ ┣ 📜 4_Capa_Semantica_DAX.md
 ┃ ┗ 📜 5_Diccionario_Extraccion_SSIS.md # Consultas SSIS para dimensiones
 ┣ 📂 sql/                 # Scripts DDL/DML para OLTP, DW y UDFs
 ┃ ┣ 📜 01_OLTP_SanFrancisco_Completo.sql # Creación del sistema transaccional origen (3FN)
 ┃ ┗ 📜 02_DW_SanFrancisco_Completo.sql # Creación del modelo analítico (Star Schema)
 ┣ 📂 ssis_etl/            # Solución de Visual Studio (Integration Services)
 ┣ 📂 powerbi/             # Archivos .pbix y reportes
 ┣ 📜 .gitignore
 ┗ 📜 README.md
```

## 🚀 Despliegue Rápido
1. Ejecutar los scripts de la carpeta `sql/` para desplegar la base de datos `DW_SanAndres`.
2. Abrir la solución `.sln` en `ssis_etl/` usando Visual Studio 2022 con SSDT.
3. Ejecutar el flujo de control maestro para el poblamiento de dimensiones e inserción de hechos.
4. Abrir `powerbi/Dashboard_SanFrancisco.pbix` y actualizar credenciales de origen de datos.

Para detalles profundos de implementación, revisar la carpeta `/docs`.
