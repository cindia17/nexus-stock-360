# Backend NEXUS STOCK 360

API REST con Java 21, Spring Boot 4, Spring Data JPA, Flyway y PostgreSQL.

## Ejecutar

Requiere PostgreSQL encendido (`docker compose up -d` en la raíz del proyecto).

```bash
./mvnw spring-boot:run      # en Windows: mvnw.cmd spring-boot:run
```

- API: http://localhost:8090/api/estado
- Salud: http://localhost:8090/actuator/health

Las credenciales se leen del archivo `.env` de la raíz; no se escriben en el código.

## Pruebas

```bash
./mvnw verify
```

Las pruebas de integración levantan su propio PostgreSQL 17 temporal con Testcontainers (requiere Docker Desktop abierto); nunca tocan la base de desarrollo.

## Base de datos

- Esquema: migraciones por módulo en `src/main/resources/db/migration` (`V1` a `V7`).
- Datos de prueba: `src/main/resources/db/datos-prueba`, solo en el perfil `dev` (perfil por defecto en desarrollo).
- Documentación del modelo: [`documentos/modelo-datos.docx`](../documentos/modelo-datos.docx).

## Organización del código

Un paquete por módulo del negocio (no por capa técnica), para que cada módulo se entienda solo:

```
cl.nexusstock.backend
├── estado/        verificación de la API (Sprint 0)
├── catalogo/      productos, categorías y marcas        (Sprint 2)
├── inventario/    saldos, movimientos y transferencias  (Sprint 3)
├── venta/         POS, pedidos y pagos simulados        (Sprints 4-5)
└── offline/       cupos, operaciones y sincronización   (Sprints 7-9)
```

Dentro de cada módulo:

| Clase | Responsabilidad |
|---|---|
| `XxxController` | Recibe la petición HTTP y valida la entrada. Sin lógica de negocio. |
| `XxxService` | Reglas de negocio y transacciones. |
| `XxxRepository` | Acceso a datos (Spring Data JPA). |
| `Xxx` (entidad) | Tabla de la base de datos. |
| `XxxRequest` / `XxxResponse` | Datos que entran y salen de la API (records). Nunca se expone la entidad. |

## Reglas

- El esquema de la base de datos solo cambia mediante migraciones Flyway en `src/main/resources/db/migration` (`V1__descripcion.sql`, `V2__...`). Hibernate solo valida.
- Los errores se responden en formato estándar RFC 9457 (`application/problem+json`).
- Todo el código, nombres y mensajes en español; nombres de clases y métodos descriptivos.
- Cada historia de usuario lleva sus pruebas antes de considerarse terminada (Definition of Done).
