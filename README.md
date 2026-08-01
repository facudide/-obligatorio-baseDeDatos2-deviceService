# Sistema de reparaciones — Base de Datos 2 (DeviceService)

Modelado, consultas avanzadas, procedimientos, funciones, triggers, vistas y una colección NoSQL para un sistema de gestión de reparaciones de dispositivos, desarrollado como obligatorio de la materia Base de Datos 2 en Universidad ORT Uruguay.

## Descripción

El sistema registra reparaciones de unidades de producto: qué empleado la realizó, si pasó control de calidad, y el historial de cambios de estado (Iniciado → En testing → Terminado / Cancelado). Además, cada reparación tiene una bitácora detallada (eventos, notas técnicas y archivos adjuntos) modelada en una base NoSQL, ya que ese contenido es más flexible y variable en estructura que el resto del sistema.

## Contenido

- **`deviceService.sql`** — script único con el modelo relacional completo (DDL), datos de ejemplo (DML), índices, consultas avanzadas, procedimiento almacenado, función escalar, triggers y vista.
- **`mongoDB.js`** — colección `Reparaciones` en MongoDB con la bitácora de cada reparación, y las consultas NoSQL pedidas por la letra.

## Por qué una base relacional y otra NoSQL

Los datos estructurados y con relaciones claras (empleados, productos, unidades, reparaciones) viven en SQL Server, donde la integridad referencial importa. La bitácora de cada reparación (eventos, notas, adjuntos) es más irregular en forma —cada reparación puede tener una cantidad distinta de eventos o adjuntos— y no necesita relacionarse con otras colecciones, por lo que un modelo de documentos como MongoDB es más natural para esa parte.

## Funcionalidades destacadas

- **Procedimiento almacenado** (`sp_RegistrarReparacion`): valida existencia de unidad y empleado, evita registrar dos reparaciones de la misma unidad por el mismo empleado el mismo día, y valida que el costo no sea negativo.
- **Función escalar** (`fn_CalcularTiempoReparacion`): calcula la cantidad de días distintos en que una unidad estuvo en reparación.
- **Triggers**: uno registra en una tabla de historial cada cambio de estado a Terminado/Cancelado; otro impide eliminar reparaciones que ya fueron Terminadas o están En testing (guardando igual un registro de qué se intentó borrar).
- **Vista** (`vw_ReparacionesActivas`): reparaciones que siguen en curso (Iniciado o En testing), con los datos de producto y empleado ya resueltos.
- **Consultas NoSQL**: búsqueda por reparación, por texto en eventos, por tipo de adjunto, y conteo por patrón de texto.

## Capturas

### Consultas SQL

**1. Control de calidad y costo por producto**
![Consulta 1](screenshots/consulta1-control-calidad.png)

**2. Empleado con mayor cantidad de reparaciones**
![Consulta 2](screenshots/consulta2-empleado-mas-reparaciones.png)

**3. Productos con costo total de reparaciones mayor a $200**
![Consulta 3](screenshots/consulta3-productos-mayor-200.png)

**4. Producto más reparado**
![Consulta 4](screenshots/consulta4-producto-mas-reparado.png)

**5. Costo total de reparaciones por empleado y resumen general**
![Consulta 5](screenshots/consulta5-costo-por-empleado.png)

**6. Empleados técnicos que repararon todos los productos**
![Consulta 6](screenshots/consulta6-repararon-todos.png)

**7. Clasificación salarial y cantidad de reparaciones por empleado**
![Consulta 7](screenshots/consulta7-clasificacion-salarial.png)

### Consultas MongoDB

**a. Búsqueda por Id de reparación**
![Mongo parte a](screenshots/mongo-parte-a.png)

**b. Eventos que mencionan "placa"**
![Mongo parte b](screenshots/mongo-parte-b.png)

**c. Reparaciones con adjuntos de tipo imagen**
![Mongo parte c](screenshots/mongo-parte-c.png)

**d. Conteo de eventos por patrón de texto**
![Mongo parte d](screenshots/mongo-parte-d.png)

## Autores

- [Facundo Dide](https://github.com/facudide)
- Richard Osorio

Proyecto desarrollado en equipo como obligatorio de la materia Base de Datos 2, Universidad ORT Uruguay.
