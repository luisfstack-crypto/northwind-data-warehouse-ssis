# Proceso ETL

[English](etl-process.md)

```mermaid
flowchart TD
    A["Limpiar tablas DW (ejecutar SQL)"] --> P["DFT Products · Productos"]
    A --> C["DFT Customers · Clientes"]
    A --> E["DFT Employees · Empleados"]
    A --> S["DFT Suppliers · Proveedores"]
    A --> T["DFT Time · Fechas"]
    P --> O["DFT Orders · Detalles de pedidos"]
    C --> O
    E --> O
    S --> O
    T --> O
```

Las diez restricciones de precedencia requieren una ejecución exitosa. Las cinco dimensiones pueden cargarse en paralelo y todas deben finalizar correctamente antes de cargar Orders. La limpieza elimina Orders primero y, después, Time, Products, Customers, Employees y Suppliers. Cada flujo utiliza un origen OLE DB con consulta SQL y un destino OLE DB con carga rápida, TABLOCK y CHECK_CONSTRAINTS. Las transformaciones se realizan mediante SQL.

| Tarea | Extracción y transformación |
| --- | --- |
| Products | Unión interna con Categories e incorporación del nombre de categoría. |
| Customers | Selección de ID, empresa, ciudad y país. |
| Employees | Renombrado de ReportsTo a Reports. |
| Suppliers | Selección de ID, empresa y país. |
| Time | Fechas distintas y no nulas, conversión a DATE y derivación de año, mes (idioma de la sesión) y día. El destino genera el ID. |
| Orders | Unión de Order Details, Orders, Products y Time del destino por fecha. Se requieren IDs de cliente, empleado y proveedor. Se mapean el precio unitario histórico y la cantidad. |

El origen expone Price como DT_CY y Amount como DT_I2, mientras que los metadatos de destino esperan DT_R8 (FLOAT) y DT_I4 (INT). Se conservan los mappings actuales. La unión por fecha excluye fechas nulas o ausentes. Un producto sin categoría asociada puede quedar fuera de la dimensión y seguir seleccionado para la tabla de hechos, lo que provocaría un rechazo de clave foránea. Los atributos opcionales admiten valores nulos.

El paquete carece de auditoría de filas rechazadas y de una transacción global. Si una carga falla, el almacén puede quedar incompleto. Evita ejecuciones concurrentes y vuelve a ejecutar el paquete completo después de corregir el problema.

Las [consultas de origen](../sql/03_source_queries.sql) emplean esquemas explícitos y equivalen a las del paquete. La [limpieza manual](../sql/02_clean_data_warehouse.sql) es transaccional y la limpieza integrada en el paquete conserva su implementación original.

![Flujo de control](screenshots/06_flujo_control.png)

![Flujo de datos de Products](screenshots/07_dataflow_products.png)

![Mapeo de Products](screenshots/09_mappings_products.png)
