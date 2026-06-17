# 📊 Capa Semántica e Inteligencia de Negocios (Power BI)

La **Capa Semántica** traduce el modelo técnico de base de datos a un formato comprensible para el usuario de negocio. Utiliza terminología amigable y pre-calcula reglas complejas, lo que permite que analistas y tomadores de decisiones exploren los datos de manera intuitiva y ágil.

El modelo fue importado a Power BI en formato **Tabular** bajo relaciones unidireccionales `1:*` (Uno a Muchos), garantizando un rendimiento óptimo en la propagación de filtros (*Filter Context*).

## 1. Medidas DAX Principales
**DAX (Data Analysis Expressions)** es el lenguaje de fórmulas de Power BI. Se evitan las agregaciones implícitas (arrastrar y soltar columnas numéricas en los lienzos) en favor de cálculos DAX explícitos procesados en el motor en memoria *VertiPaq*:

```dax
-- Cálculo del promedio académico global, asegurando que el contexto de filtro se respete
PromedioAsistencia = AVERAGE(FactAsistencia[tasaAsistencia])

-- Identificación rápida de perfiles críticos modificando el contexto con CALCULATE
AlumnosRiesgo = 
CALCULATE(
    COUNT(FactAsistencia[idEstudianteFk]), 
    FactAsistencia[enRiesgo] = 1
)

-- Ejemplo de Inteligencia de Tiempo: Crecimiento interanual (YoY)
CrecimientoAsistencia_YoY = 
VAR AsistenciaActual = [PromedioAsistencia]
VAR AsistenciaAnterior = CALCULATE([PromedioAsistencia], SAMEPERIODLASTYEAR(DimTiempo[Fecha]))
RETURN DIVIDE(AsistenciaActual - AsistenciaAnterior, AsistenciaAnterior, 0)
```

## 2. Toma de Decisiones Estratégicas (Actionable Insights)
El Dashboard deja de ser meramente informativo para convertirse en una herramienta de acción institucional mediante hallazgos empíricos (decisiones basadas en datos):

*   **Académico:** Activación de tutorías dirigidas y refuerzos para las áreas de Ciencias Exactas tras detectar una media crítica de ~65 puntos generalizados.
*   **Operativo (Transporte):** Reestructuración de flotillas y rutas de buses por saturación masiva (>85%) identificada recurrentemente en las rutas de la Zona Norte.
*   **Preventivo:** Generación de alertas automáticas para el 8% del alumnado (aprox. 1.376 estudiantes) identificados como riesgo inminente de deserción o aplazo por inasistencias crónicas (<80%).
