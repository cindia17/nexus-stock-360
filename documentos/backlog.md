# Product Backlog — NEXUS STOCK 360

**Product Goal:** entregar un sistema omnicanal que conserve las ventas autorizadas sin conexión, no las duplique al sincronizar y mantenga un inventario conciliable.

Prioridad MoSCoW · Puntos en serie de Fibonacci · Estado: Pendiente, En curso, Terminada.
Fuente: informe general V4.1, sección 17.5. Se actualiza al final de cada sprint.

| ID | Historia de usuario | Épica | Prioridad | Pts | Sprint | Estado |
|---|---|---|---|---|---|---|
| HE-01 | Como responsable del desarrollo, quiero el repositorio y el entorno Docker Compose para trabajar de forma reproducible. | E1 Plataforma | Must | 3 | S0 | Terminada |
| HE-04 | Como responsable del desarrollo, quiero integración continua (GitHub Actions) que compile y pruebe cada cambio. | E1 Plataforma | Must | 2 | S0 (cierre) | Bloqueada: cuenta de GitHub con problema de facturación |
| HE-02 | Como responsable del desarrollo, quiero el esquema PostgreSQL con restricciones, migraciones y datos de prueba para que la integridad se cumpla desde la base de datos. | E1 Plataforma | Must | 8 | S1 | En curso |
| HU-01 | Como usuario, quiero iniciar sesión según mi rol para acceder solo a las funciones permitidas. (RF-01) | E1 Plataforma | Must | 5 | S2 | Pendiente |
| HU-02 | Como administrador, quiero crear, editar y desactivar productos con categoría y marca para mantener el catálogo. (RF-02, RF-03) | E2 Catálogo | Must | 5 | S2 | Pendiente |
| HE-03 | Como responsable del desarrollo, quiero documentar la API (OpenAPI) para integrar los frontends sin ambigüedades. | E1 Plataforma | Should | 3 | S2 | Pendiente |
| HU-03 | Como bodeguero, quiero registrar recepciones, salidas y ajustes con motivo para que todo cambio de stock quede trazado. (RF-05, RF-15) | E3 Inventario | Must | 8 | S3 | Pendiente |
| HU-04 | Como bodeguero, quiero transferir productos de bodega a tienda para reponer la sala de ventas. (RF-04, RF-05) | E3 Inventario | Must | 5 | S3 | Pendiente |
| HU-05 | Como cliente, quiero que mi compra reserve el producto para que nadie más compre la misma unidad. (RF-08) | E3 Inventario | Must | 8 | S3 | Pendiente |
| HU-09 | Como vendedor, quiero registrar una venta presencial con comprobante interno para atender en el mesón. (RF-09) | E5 POS y pagos | Must | 8 | S4 | Pendiente |
| HU-21 | Como administrador, quiero un reporte básico de ventas del día y stock por ubicación para controlar la operación desde la primera versión. (RF-16) | E7 Administración | Must | 3 | S4 | Pendiente |
| HU-10 | Como cliente o vendedor, quiero que el pago simulado informe su estado real para no confirmar compras impagas. (RF-13, RF-14) | E5 POS y pagos | Must | 8 | S4 | Pendiente |
| HU-06 | Como cliente, quiero buscar y filtrar el catálogo y ver la disponibilidad real para decidir mi compra. (RF-06, RF-07) | E4 Comercio electrónico | Must | 5 | S5 | Pendiente |
| HU-07 | Como cliente, quiero gestionar mi carrito y crear un pedido para comprar en línea. (RF-07) | E4 Comercio electrónico | Must | 8 | S5 | Pendiente |
| HU-08 | Como usuario, quiero instalar la aplicación en mi teléfono o tablet y abrirla desde un ícono. (RF-19, RF-20) | E8 Responsivo y PWA | Must | 5 | S6 | Pendiente |
| HU-11 | Como administrador, quiero ver reportes de ventas e inventario para tomar decisiones. (RF-16) | E7 Administración | Should | 5 | S6 | Pendiente |
| HU-12 | Como supervisor, quiero consultar la auditoría de operaciones críticas para resolver diferencias. (RF-15) | E7 Administración | Must | 5 | S6 | Pendiente |
| HU-13 | Como administrador, quiero asignar cupos offline por dispositivo y producto para habilitar la contingencia sin sobreventa. (RF-22) | E6 Contingencia offline | Must | 8 | S7 | Pendiente |
| HU-14 | Como vendedor, quiero vender sin internet dentro del cupo autorizado para no detener la atención. (RF-10, RF-21) | E6 Contingencia offline | Must | 13 | S7 | Pendiente |
| HU-15 | Como vendedor, quiero que las ventas pendientes sigan guardadas aunque se reinicie el equipo. (RF-11) | E6 Contingencia offline | Must | 5 | S8 | Pendiente |
| HU-16 | Como sistema, quiero sincronizar las operaciones con UUID e idempotencia para no duplicar ventas. (RF-12) | E6 Contingencia offline | Must | 13 | S8 | Pendiente |
| HU-17 | Como supervisor, quiero resolver conflictos y ejecutar el cierre de contingencia para conciliar el inventario. (RF-23) | E6 Contingencia offline | Must | 8 | S9 | Pendiente |
| HU-18 | Como administrador, quiero predicciones de demanda y alertas de anomalías para planificar reposiciones. (RF-17, RF-18) | E9 IA complementaria | Could | 13 | S9 | Pendiente |
| HU-19 | Como usuario, quiero que las pantallas cumplan accesibilidad AA y las metas de rendimiento en cualquier dispositivo. (RF-19) | E8 Responsivo y PWA | Should | 8 | S10 | Pendiente |
| HU-20 | Como responsable del desarrollo, quiero ejecutar las pruebas finales y completar los manuales para la defensa del proyecto. | E10 Calidad y cierre | Must | 8 | S10 | Pendiente |

## Resumen

| | Puntos |
|---|---|
| Total | 170 |
| Terminados | 3 |
| Pendientes | 167 |

## Cambios

| Fecha | Cambio | Motivo |
|---|---|---|
| 06-12-2026 | Repositorio publicado en https://github.com/cindia17/nexus-stock-360; HE-04 pasa a En curso | Ya es posible configurar GitHub Actions |
| 06-12-2026 | HE-01 dividida en HE-01 (3 pts, terminada) y HE-04 (2 pts, integración continua) | La integración continua requiere publicar el repositorio en GitHub, decisión postergada |
