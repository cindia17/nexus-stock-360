# Modelo físico de datos

Implementación en PostgreSQL 17 del modelo entidad-relación del informe general (sección 13). El esquema se crea **solo** mediante migraciones Flyway en [`backend/src/main/resources/db/migration`](../backend/src/main/resources/db/migration); Hibernate únicamente valida.

## Migraciones

| Versión | Archivo | Contenido |
|---|---|---|
| V1 | `V1__funciones_comunes.sql` | Función que protege los historiales inmutables |
| V2 | `V2__seguridad.sql` | `rol`, `usuario` |
| V3 | `V3__catalogo.sql` | `categoria`, `marca`, `producto` |
| V4 | `V4__inventario.sql` | `ubicacion`, `inventario`, `unidad_serializada`, `movimiento_inventario`, `transferencia`, `detalle_transferencia` |
| V5 | `V5__ventas_y_pagos.sql` | `pedido`, `reserva_stock`, `dispositivo_pos`, `venta`, `detalle_venta`, `devolucion`, `intento_pago` |
| V6 | `V6__contingencia_offline.sql` | `autorizacion_offline`, `asignacion_offline`, `operacion_offline` |
| V7 | `V7__auditoria_y_eventos.sql` | `auditoria`, `evento_outbox` |
| R | `db/datos-prueba/R__datos_prueba.sql` | Datos de prueba de la tienda (solo perfil `dev`) |

Total: **23 tablas**.

## Convenciones

| Aspecto | Convención |
|---|---|
| Nombres | Español, minúsculas y `snake_case`; tablas en singular |
| Claves primarias | `BIGINT GENERATED ALWAYS AS IDENTITY`, salvo `operacion_offline` (UUID generado por el POS) |
| Importes | `NUMERIC(12,2)`, nunca punto flotante |
| Fechas del servidor | `TIMESTAMPTZ` con valor por defecto `now()` |
| Estados | `TEXT` con `CHECK (estado IN (...))`, con los mismos nombres de los diagramas de estados del informe |
| Restricciones | Con nombre descriptivo: `uq_` (única), `ck_` (verificación), `ix_` (índice) |
| Historiales | `movimiento_inventario` y `auditoria` rechazan `UPDATE` y `DELETE` mediante trigger |

## Reglas de integridad (informe 13.4) y dónde se aplican

| Regla | Implementación | Prueba |
|---|---|---|
| Un saldo por producto y ubicación | `uq_inventario_producto_ubicacion` | `hay_un_solo_saldo_por_producto_y_ubicacion` |
| Número de serie único | `UNIQUE (numero_serie)` | `el_numero_de_serie_es_unico` |
| Claves de idempotencia únicas | `UNIQUE (idempotency_key)` en `intento_pago` y `operacion_offline` | `la_clave_de_idempotencia_del_pago_es_unica` |
| Cantidades y precios no negativos | `CHECK (... >= 0)` en cantidades, precios, totales y montos | `el_stock_fisico_no_puede_ser_negativo` |
| Lo reservado no supera lo físico | `ck_inventario_reserva_no_supera_fisico` | `lo_reservado_no_puede_superar_el_stock_fisico` |
| Todo pago pertenece a un pedido o una venta | `ck_pago_pertenece_a_pedido_o_venta` | `todo_pago_pertenece_a_un_pedido_o_a_una_venta` |
| Origen distinto del destino | `ck_transferencia_origen_distinto_destino` | `una_transferencia_no_puede_tener_el_mismo_origen_y_destino` |
| Línea serializada con cantidad 1 | `ck_*_unidad_cantidad_uno` en movimientos, detalles, reservas, devoluciones y asignaciones | `una_linea_con_numero_de_serie_tiene_cantidad_uno` |
| Movimientos y auditoría inmutables | Trigger `impedir_modificacion_historial()` | `un_movimiento_de_inventario_no_se_puede_modificar`, `..._borrar`, auditoría |
| Cantidad offline con una sola fuente de verdad | No existe columna en `inventario`; se calcula desde `asignacion_offline` | — |

Las pruebas están en [`ReglasIntegridadTest.java`](../backend/src/test/java/cl/nexusstock/backend/basedatos/ReglasIntegridadTest.java) y se ejecutan contra un PostgreSQL real y temporal (Testcontainers).

## Reglas adicionales al informe

Durante el diseño físico se agregaron estas restricciones, coherentes con el informe:

| Tabla | Agregado | Motivo |
|---|---|---|
| `usuario` | Email único sin distinguir mayúsculas | Evita cuentas duplicadas como `Ana@` y `ana@` |
| `movimiento_inventario` | Columna `motivo`; obligatoria en ajustes | HU-03 exige registrar el motivo de cada ajuste |
| `movimiento_inventario` | `unidad_id` opcional | Trazar cada número de serie de punta a punta |
| `detalle_venta` | `unidad_id` único | Una unidad serializada solo puede venderse una vez |
| `venta` | El canal exige su origen: WEB con pedido; POS con dispositivo | Coherencia entre canal y datos |
| `reserva_stock` | `creado_en` y vencimiento posterior a la creación | Control de reservas vencidas |
| `transferencia` | `recibido_en` solo cuando el estado es RECIBIDA | Coherencia del estado |
| `autorizacion_offline` | Un solo cupo abierto por dispositivo | Evita cupos superpuestos |
| `asignacion_offline` | Uso no supera lo autorizado | Base del control de sobreventa offline |
| `operacion_offline` | `numero_secuencia` único por dispositivo | Detectar operaciones fuera de orden o manipulación del reloj (informe 9.5) |
| `operacion_offline` | Una operación aceptada siempre tiene su venta | Trazabilidad entre la cola offline y la venta creada |
| `evento_outbox` | Índice parcial de eventos pendientes | El publicador solo recorre lo pendiente |

## Estados

| Tabla | Estados |
|---|---|
| `unidad_serializada` | DISPONIBLE, RESERVADA, EN_TRANSITO, ASIGNADA_OFFLINE, VENDIDA, BAJA |
| `transferencia` | PREPARADA, ENVIADA, RECIBIDA, ANULADA |
| `pedido` | PENDIENTE_PAGO, PAGADO, CANCELADO, EXPIRADO |
| `reserva_stock` | ACTIVA, CONFIRMADA, LIBERADA, VENCIDA |
| `venta` | PENDIENTE_PAGO, CONFIRMADA, ANULADA |
| `intento_pago` | PENDIENTE, APROBADO, RECHAZADO, POR_VERIFICAR, CANCELADO |
| `autorizacion_offline` | EMITIDA, VIGENTE, VENCIDA, EN_CONCILIACION, CERRADA |
| `operacion_offline` | ACCEPTED, REJECTED, CONFLICT (los estados LOCAL_PENDING, SENDING y RETRY existen solo en el POS) |

## Datos de prueba

Tienda simulada con 2 ubicaciones (Tienda Central y Bodega Central), 1 POS, 6 usuarios de demostración (uno por rol), 6 categorías, 11 marcas, 12 productos (5 serializados), 9 unidades con número de serie y 22 saldos. Cada saldo tiene su movimiento de entrada `CARGA_INICIAL`, para que historial y saldos cuadren.

Incluye **una sola Gibson Les Paul en tienda**, que es el caso de la «última guitarra» del guion de demostración (informe 17.10).

Los usuarios de demostración no tienen contraseña habilitada (`password_hash = '!'`); las credenciales reales se crean con el inicio de sesión del Sprint 2.
