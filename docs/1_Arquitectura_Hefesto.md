# 🏛️ Metodología HEFESTO y Arquitectura Conceptual

## ¿Qué es la Metodología HEFESTO?
HEFESTO es una metodología propia para la construcción de Data Warehouses, que se destaca por estar orientada a las necesidades del usuario y alineada a los objetivos del negocio. Se enfoca en identificar los requerimientos analíticos antes de diseñar el modelo de datos, garantizando que el producto final responda a las verdaderas preguntas estratégicas de la organización.

## 1. Análisis de Requerimientos y OLTP Origen
El sistema transaccional origen (`OltpSanFrancisco`) está normalizado en **Tercera Forma Normal (3FN)** con 87 tablas.  
El volumen operativo es crítico: **17.200 estudiantes** y **>2.000.000 de calificaciones**. La consulta directa sobre este motor degradaba el rendimiento por *bloqueos de tabla* e incapacidad de resolución de Joins masivos en memoria. La necesidad de un Data Warehouse surge para aliviar esta carga y ofrecer tiempos de respuesta analítica casi instantáneos.

## 2. Aplicación de Metodología HEFESTO
Se derivaron las preguntas de negocio a un **Bus de Data Warehouse**, definiendo la matriz de procesos de negocio y sus respectivas dimensiones:
*   **Perspectivas (Dimensiones):** Tiempo, Estudiante, Curso, Materia, Personal, Gestión. Éstas representan los ejes de análisis por los cuales se filtrarán y agruparán los datos.
*   **Indicadores (Hechos):** Promedios Académicos, Tasa de Asistencia Mensual, Facturación, Morosidad. Estos son los valores numéricos y métricas que miden el rendimiento del proceso de negocio.

## 3. Arquitectura del Almacén (`DW_SanAndres`)
Se configuró una base de datos analítica segmentada lógicamente en esquemas para aislar el acoplamiento y mejorar la seguridad y el mantenimiento:
*   `Dim`: Dimensiones conformadas compartidas a lo largo de los datamarts.
*   `FactAcad`, `FactFin`, `FactTrans`: Datamarts departamentales en arquitectura estrella (Star Schema).
*   `Ctl`: Gobernanza de carga (LogEjecucion, ErroresEtl, MarcaAgua para cargas incrementales o deltas).
*   `Stg`: *Staging Area* (Área de preparación) temporal para pre-procesamiento, limpieza y cruce en memoria antes de impactar el DW final.
