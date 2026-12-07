# Sprint 1 — Modelo de datos y base

| Campo | Detalle |
|---|---|
| Proyecto | NEXUS STOCK 360 |
| Sprint | 1 |
| Duración planificada | 2 semanas (semanas 2 y 3) |
| Inicio | 06-12-2026 |
| Término planificado | 27-12-2026 |
| Responsable | Estudiante a cargo del proyecto (Product Owner, Scrum Master y Developer) |
| Stakeholder | Docente guía |
| Hito asociado | H2: modelo entidad-relación y base de datos revisados |
| Informe de avance | Se reporta en el **Informe 1** (semana 3), junto con el Sprint 0 |
| Referencia | Informe general V4.1, secciones 13 y 17 |

---

## 1. Sprint Planning

### 1.1 Sprint Goal

> Contar con la base de datos PostgreSQL del modelo entidad-relación, creada mediante migraciones versionadas, con las reglas de integridad aplicadas en la propia base de datos y con datos de prueba de la tienda de instrumentos.

### 1.2 Historias seleccionadas

| ID | Historia | Prioridad | Puntos |
|---|---|---|---|
| HE-02 | Como responsable del desarrollo, quiero el esquema PostgreSQL con restricciones, migraciones y datos de prueba para que la integridad se cumpla desde la base de datos. | Must | 8 |

### 1.3 Criterios de aceptación de HE-02

1. Las 23 tablas de la sección 13.3 del informe existen y se crean solo mediante migraciones Flyway.
2. Las migraciones están separadas por módulo y se aplican en orden sobre una base vacía sin errores.
3. Se cumplen en la base de datos las reglas de la sección 13.4:
   - stock y cantidades nunca negativas;
   - un solo saldo por producto y ubicación;
   - número de serie único;
   - claves de idempotencia únicas;
   - todo pago pertenece a un pedido o a una venta;
   - una transferencia no puede tener el mismo origen y destino;
   - una línea con número de serie tiene cantidad 1;
   - el historial de movimientos y la auditoría no se pueden modificar ni borrar.
4. Los importes usan NUMERIC y las fechas del servidor usan TIMESTAMPTZ.
5. Existen datos de prueba coherentes (productos, marcas, categorías, ubicaciones, saldos y unidades serializadas), separados de las migraciones del esquema.
6. Pruebas automáticas verifican cada regla contra un PostgreSQL real y aislado.
7. El modelo queda documentado para la revisión del docente guía.

### 1.4 Desglose de tareas (Sprint Backlog)

| N.º | Tarea | Estado |
|---|---|---|
| 1 | Definir convenciones de nombres, tipos y estados | Hecha |
| 2 | Migración V1: funciones comunes (protección de historiales) | Hecha |
| 3 | Migración V2: seguridad (rol, usuario) | Hecha |
| 4 | Migración V3: catálogo (categoría, marca, producto) | Hecha |
| 5 | Migración V4: inventario (ubicación, saldos, unidades, movimientos, transferencias) | Hecha |
| 6 | Migración V5: ventas y pagos (pedido, reserva, dispositivo POS, venta, detalle, devolución, pago) | Hecha |
| 7 | Migración V6: contingencia offline (autorización, asignación, operación) | Hecha |
| 8 | Migración V7: auditoría y eventos (auditoría, evento_outbox) | Hecha |
| 9 | Datos de prueba de la tienda, con historial de carga inicial | Hecha |
| 10 | Pruebas automáticas de las reglas de integridad con Testcontainers | Hecha (20 pruebas) |
| 11 | Documentar el modelo físico ([`modelo-datos.md`](../modelo-datos.md)) | Hecha |
| 12 | Revisión del modelo con el docente guía (Hito H2) y cierre del sprint | Pendiente |

---

## 2. Decisiones técnicas

| Decisión | Motivo |
|---|---|
| Una migración por módulo (V1 a V7) | Cada archivo se lee y revisa de forma independiente; el orden respeta las dependencias entre tablas. |
| Las reglas de integridad viven en la base de datos | Aunque el backend tuviera un error, PostgreSQL impide datos inválidos (stock negativo, series duplicadas, pagos huérfanos). |
| Historiales inmutables por trigger | `movimiento_inventario` y `auditoria` no se pueden modificar ni borrar; las correcciones son movimientos compensatorios. |
| Estados como `TEXT` + `CHECK` | Más legibles que códigos numéricos y con los mismos nombres de los diagramas del informe. |
| Datos de prueba separados del esquema | Se cargan solo en el perfil `dev` mediante una migración repetible; nunca llegan a producción. |
| Testcontainers para las pruebas | Cada ejecución usa un PostgreSQL 17 nuevo y descartable: las pruebas no dependen ni modifican la base de desarrollo. |
| Pruebas transaccionales | Cada prueba se revierte al terminar, así son independientes entre sí. |
| Restricciones adicionales al informe | Detalladas en [`modelo-datos.md`](../modelo-datos.md#reglas-adicionales-al-informe); por ejemplo, número de secuencia por dispositivo para detectar manipulación del reloj del POS. |

### Corrección respecto de la planificación

Al planificar se escribió «22 tablas»; al implementar y contar la sección 13.3 del informe se verificó que son **23**. Se corrigió el criterio de aceptación.

## 3. Incremento entregado

*(Se completa al cierre.)*

## 4. Evidencias

*(Se completa al cierre.)*

## 5. Revisión de la Definition of Done

*(Se completa al cierre.)*

## 6. Sprint Review

*(Se completa al cierre.)*

## 7. Sprint Retrospective

*(Se completa al cierre.)*

## 8. Impedimentos

| Impedimento | Estado |
|---|---|
| GitHub Actions bloqueado por un problema de facturación de la cuenta (heredado del Sprint 0) | Abierto: se revisa la cuenta; las pruebas se ejecutan localmente |

## 9. Métricas

*(Se completa al cierre.)*
