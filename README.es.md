# Northwind Data Warehouse | SQL Server & SSIS

[English](README.md)

Data warehouse para el análisis de ventas a partir de la base transaccional Northwind. Utiliza un esquema dimensional en estrella y un proceso ETL de carga completa con SSIS, acompañado de consultas SQL analíticas y de conciliación de datos.

![SQL Server](https://img.shields.io/badge/SQL_Server-2025-CC2927?logo=microsoftsqlserver&logoColor=white) ![SSIS](https://img.shields.io/badge/SSIS-ETL-0078D4) ![T-SQL](https://img.shields.io/badge/T--SQL-An%C3%A1lisis-555555)

![Portada de Northwind con la arquitectura del almacén de datos en español](docs/social-preview.es.png)

## Descripción general

El proyecto modela líneas de detalle de ventas y dimensiones de cliente, empleado, proveedor y fecha. El ETL original está implementado en Visual Studio y documentado a partir de los metadatos reales del paquete. Incluye scripts SQL reproducibles y capturas históricas.

## Problema de negocio

Las tablas operativas normalizadas facilitan el procesamiento transaccional. Los analistas necesitan resumir ventas por fecha, categoría, país del cliente, empleado y proveedor sin repetir las relaciones de origen.

## Objetivos del proyecto

- Construir un esquema relacional en estrella con integridad referencial.
- Implementar un proceso repetible de extracción y carga completa.
- Conciliar conteos, exclusiones, integridad referencial y ventas brutas.
- Proporcionar consultas interpretables de Business Intelligence.

## Tecnologías

| Componente | Función |
| --- | --- |
| SQL Server 2025 | Versión objetivo del proyecto y motor del almacén |
| SSIS + Visual Studio | Desarrollo y ejecución ETL |
| Microsoft OLE DB Driver | Conectividad de origen y destino |
| SSMS + T-SQL | Esquema, validación y análisis |
| Northwind | Datos transaccionales de muestra |

## Arquitectura de datos

```mermaid
flowchart LR
    NW["Northwind OLTP"] --> SSIS["SSIS ETL"]
    SSIS --> DW["DW_Northwind"]
    DW --> SQL["Análisis SQL"]
```

Northwind se consulta mediante conexiones OLE DB del paquete. Las consultas SQL realizan las uniones, filtros y derivaciones; los destinos OLE DB cargan DW_Northwind. Ambas bases deben residir en la misma instancia por la búsqueda de fecha de los hechos. [Arquitectura](docs/architecture.es.md).

## Modelado dimensional

Orders tiene granularidad de **línea de detalle de pedido elegible**. Se relaciona con Products, Customers, Employees, Suppliers y Time. El DDL revisado agrega unicidad de fecha e índices de claves foráneas y conserva las columnas mapeadas en SSIS.

![Modelo en estrella en SSMS](docs/screenshots/13_diagrama_estrella.png)

[Diagrama ER](docs/architecture.es.md) y [diccionario de datos](docs/data-dictionary.md).

## Proceso ETL

Primero se eliminan los datos de destino. Se cargan las cinco dimensiones mediante flujos OLE DB directos y, cuando todas terminan correctamente, se carga Orders mediante uniones de detalles, pedidos, productos y Time del almacén.

![Flujo de control SSIS](docs/screenshots/06_flujo_control.png)

![Flujo de datos Products](docs/screenshots/07_dataflow_products.png)

![Mapeo de Products](docs/screenshots/09_mappings_products.png)

[Diagrama y transformaciones](docs/etl-process.es.md).

## Calidad y validación de datos

[Consultas de calidad](sql/06_data_quality_checks.sql) comparan conteos de extracción y destino, comprueban valores obligatorios, huérfanos, estado de claves foráneas, fechas, cantidades y precios, y concilian ventas brutas. Reportan exclusiones y filas proyectadas repetidas. Sin identificadores de pedido, estas repeticiones no permiten demostrar duplicaciones.

## Análisis de negocio y consultas SQL

Las [diez consultas analíticas](sql/05_business_analysis.sql) cubren ventas brutas, tendencias anuales y mensuales, productos, volumen por cliente, país, empleados, categorías, participación por proveedor y crecimiento mensual. Emplean CTE, agregaciones, rankings y funciones de ventana, incluido LAG.

Ventas brutas = precio unitario × cantidad. El almacén no conserva descuentos, por lo que no se pueden calcular ventas netas ni contar pedidos distintos con fiabilidad.

## Estructura del proyecto

```text
.
├── README.md
├── README.es.md
├── .gitignore
├── docs/
│   ├── architecture.md
│   ├── architecture.es.md
│   ├── data-dictionary.md
│   ├── etl-process.md
│   ├── etl-process.es.md
│   ├── installation.md
│   ├── audit.md
│   ├── verification.md
│   ├── github-presentation.md
│   ├── social-preview.png
│   ├── social-preview.es.png
│   ├── screenshots/
│   └── academic-reference/
├── sql/
│   ├── 01_create_data_warehouse.sql
│   ├── 02_clean_data_warehouse.sql
│   ├── 03_source_queries.sql
│   ├── 04_data_validation.sql
│   ├── 05_business_analysis.sql
│   ├── 06_data_quality_checks.sql
│   └── migrations/
└── ssis/
    ├── README.md
    └── ETL_Northwind/
```

## Instalación y ejecución

1. Instalar SQL Server 2025, SSMS, Visual Studio con SSIS Projects y Microsoft OLE DB Driver. Instalar Northwind clásico.
2. Ejecutar el [DDL del almacén](sql/01_create_data_warehouse.sql) en SSMS.
3. Abrir la [solución SSIS](ssis/ETL_Northwind/ETL_Northwind.slnx) y probar ambas conexiones.
4. Ejecutar Package.dtsx en Visual Studio.
5. Ejecutar [validación](sql/04_data_validation.sql), [calidad](sql/06_data_quality_checks.sql) y [análisis](sql/05_business_analysis.sql).

**El paquete elimina todas las filas de destino antes de realizar una carga completa.** Usar un almacén de desarrollo dedicado y evitar ejecuciones concurrentes. [Instalación detallada](docs/installation.md).

## Resultados de ejecución

Las capturas corresponden a la ejecución académica original y muestran la finalización del paquete, conteos y resultados de una consulta de unión. También se probaron los scripts SQL revisados de forma independiente en SQL Server 2022 utilizando las seis consultas de origen del paquete. Los 22 controles pasaron en dos ciclos de carga. Queda pendiente validar el runtime SSIS 2025. [Resultados de verificación](docs/verification.md).

![Ejecución histórica de SSIS](docs/screenshots/10_ejecucion_exitosa.png)

![Conteos históricos del almacén](docs/screenshots/11_conteo_registros.png)

![Consulta histórica de unión](docs/screenshots/12_consulta_general.png)

[Galería completa (13 capturas)](docs/screenshots/README.es.md).

## Decisiones técnicas

- Conservar mappings del paquete y claves naturales de las dimensiones; generar una clave de fecha.
- Mantener la carga completa y hacer transaccional la limpieza independiente.
- Aplicar unicidad de fechas e indexar claves foráneas de hechos.
- Usar conversiones a DECIMAL para el análisis bruto y conservar Price FLOAT en el destino.
- Documentar los cambios que requieren recarga en la [propuesta de migración opcional](sql/migrations/01_fact_design_proposal.sql).

## Limitaciones

La tabla de hechos carece de clave de línea de origen y descuento; el tipo FLOAT es aproximado. La carga completa puede quedar parcial si falla. Se cargan fechas observadas, se sobrescribe el historial dimensional y pueden existir exclusiones de origen. No se incluye un dashboard.

## Mejoras futuras

Conservar OrderID y Discount tras validar los mappings, migrar a DECIMAL, crear una clave de hechos, implementar staging y publicación atómica, registro de rechazos y cargas incrementales. [Auditoría técnica](docs/audit.md).

## Autor

**Ek Pech Luis Alfonso** · [GitHub](https://github.com/luisfstack-crypto)

Desarrollado originalmente como práctica universitaria en la Universidad Tecnológica Metropolitana, a partir de una referencia de clase. Se conservan el [informe original y atribuciones](docs/academic-reference/README.md).
