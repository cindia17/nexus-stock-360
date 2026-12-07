# Sprint 0 — Preparación del entorno

| Campo | Detalle |
|---|---|
| Proyecto | NEXUS STOCK 360 |
| Sprint | 0 (preparación) |
| Duración planificada | 1 semana |
| Inicio | 06-12-2026 |
| Término | 06-12-2026 (el trabajo técnico se completó en la primera jornada) |
| Responsable | Estudiante a cargo del proyecto (Product Owner, Scrum Master y Developer) |
| Stakeholder | Docente guía |
| Hito asociado | H1: alcance, requisitos y Product Backlog inicial aprobados |
| Referencia | Informe general V4.1, sección 17 |

---

## 1. Sprint Planning

### 1.1 Sprint Goal

> Dejar preparado un entorno de desarrollo reproducible y gratuito en el que la base de datos, el backend y el frontend funcionen conectados, para comenzar el Sprint 1 sin bloqueos técnicos.

### 1.2 Historias seleccionadas

| ID | Historia | Prioridad | Puntos |
|---|---|---|---|
| HE-01 | Como responsable del desarrollo, quiero el repositorio, el entorno Docker Compose y la integración continua para trabajar de forma reproducible. | Must | 5 |

### 1.3 Criterios de aceptación de HE-01

1. PostgreSQL se inicia con un solo comando (`docker compose up -d`) y queda en estado *healthy*.
2. El backend se conecta a PostgreSQL y responde en una ruta de verificación.
3. El frontend consulta al backend y muestra el estado de la conexión.
4. Ninguna contraseña queda escrita en el código ni se guarda en Git.
5. Cada parte tiene instrucciones para ejecutarse (README).
6. Existe integración continua que compila y prueba el proyecto en cada cambio.

### 1.4 Desglose de tareas (Sprint Backlog)

| N.º | Tarea | Estado |
|---|---|---|
| 1 | Instalar Java 21 (Eclipse Temurin) | Hecha |
| 2 | Instalar extensiones de Java y Spring Boot en VS Code | Hecha |
| 3 | Crear la estructura del repositorio (`backend/`, `frontend/`, `documentos/`) | Hecha |
| 4 | Configurar PostgreSQL 17 en Docker Compose con volumen persistente y *healthcheck* | Hecha |
| 5 | Generar contraseña aleatoria en `.env` y plantilla `.env.example` | Hecha |
| 6 | Crear backend Spring Boot 4.2 con JPA, Flyway, validación y Actuator | Hecha |
| 7 | Crear ruta `GET /api/estado` y su prueba automática | Hecha |
| 8 | Configurar respuestas de error en formato estándar RFC 9457 | Hecha |
| 9 | Crear frontend Next.js 16 con TypeScript y Tailwind CSS | Hecha |
| 10 | Página de inicio que muestra el estado de la conexión | Hecha |
| 11 | Redactar README del proyecto, backend y frontend | Hecha |
| 12 | Iniciar repositorio Git local con `.gitignore` | Hecha |
| 13 | Configurar integración continua (GitHub Actions) | **Pendiente**: requiere publicar el repositorio en GitHub, decisión postergada por la estudiante |

---

## 2. Decisiones técnicas tomadas

| Decisión | Motivo |
|---|---|
| Solo herramientas gratuitas | Restricción del proyecto: no se paga ningún servicio ni licencia. |
| PostgreSQL 17 en Docker | Mismo entorno en cualquier equipo, sin instalar el motor en Windows. |
| Backend en puerto **8090** | El puerto 8080 está ocupado por otro proyecto local (Sonido Vivo). Es configurable con `BACKEND_PORT`. |
| Credenciales en `.env` | Las claves no se escriben en el código; `.env` está excluido de Git. |
| Esquema controlado por Flyway (`ddl-auto=validate`) | Cada cambio de base de datos queda versionado en una migración SQL; Hibernate solo valida. |
| Errores RFC 9457 (`problem+json`) | Formato estándar y uniforme para todos los errores de la API. |
| Paquetes por módulo del negocio | Cada módulo (catálogo, inventario, venta, offline) se entiende y prueba por separado. |
| Frontend consulta la API desde el servidor | La dirección del backend no se expone al navegador. |
| VS Code como editor único | Sirve para Java y TypeScript en una sola herramienta gratuita. |

### Versiones del entorno

| Herramienta | Versión |
|---|---|
| Java | 21.0.13 LTS (Eclipse Temurin) |
| Spring Boot | 4.2.0 |
| PostgreSQL | 17.12 |
| Node.js | 24.20.0 |
| Next.js | 16.5.0 |
| React | 19.3.1 |
| Docker | 29.9.2 |

---

## 3. Incremento entregado

- Repositorio local con la estructura del proyecto y documentación.
- Base de datos PostgreSQL funcionando en Docker con datos persistentes.
- Backend que responde en `http://localhost:8090/api/estado` y `http://localhost:8090/actuator/health`.
- Frontend en `http://localhost:3000` que muestra «Sistema conectado» con la versión de la base de datos y la hora del servidor.

### Cómo verificarlo

```bash
docker compose up -d                      # raíz del proyecto
cd backend  && mvnw.cmd spring-boot:run   # terminal 1
cd frontend && npm run dev                # terminal 2
```

Abrir `http://localhost:3000`: debe aparecer el recuadro verde «Sistema conectado».

---

## 4. Evidencias

Archivos en [`documentos/evidencias/sprint-00/`](../evidencias/sprint-00/):

| Archivo | Qué demuestra |
|---|---|
| `01-inicio-sistema-conectado.png` | Frontend conectado con backend y base de datos |
| `02-respuesta-api-estado.json` | Respuesta real de `GET /api/estado` |
| `03-salud-backend.json` | Backend en estado `UP` |
| `04-version-postgresql.txt` | PostgreSQL 17.12 respondiendo dentro de Docker |
| `05-pruebas-backend.txt` | 2 pruebas ejecutadas, 0 fallas |
| `06-lint-frontend.txt` | Revisión de código del frontend sin errores |

---

## 5. Revisión de la Definition of Done

| Criterio (informe, sección 17.6) | Resultado |
|---|---|
| Código en el repositorio, integrado por pull request y vinculado al ID de la historia | Parcial: código en repositorio local; sin pull request hasta publicar en GitHub |
| Pruebas unitarias y de integración pasan en la integración continua | Parcial: las pruebas pasan localmente (2/2); falta la integración continua |
| Cumple sus criterios de aceptación | 5 de 6 (falta el criterio 6) |
| Funciona en teléfono, tablet y escritorio sin desbordes | Cumple en la página de inicio |
| Cambios de base de datos mediante migraciones versionadas | Cumple: Flyway configurado (aún sin migraciones; comienzan en el Sprint 1) |
| Sin secretos en el repositorio ni errores críticos abiertos | Cumple |
| Documentación actualizada | Cumple (3 README y este registro) |
| Aceptada por el Product Owner en la Sprint Review | Pendiente de validación del docente guía |

### Decisión sobre HE-01

Como la integración continua no puede hacerse sin publicar el repositorio, HE-01 se **divide**:

- **HE-01** (3 puntos): entorno, repositorio local y Docker Compose → **terminada**.
- **HE-04** (2 puntos, nueva): integración continua con GitHub Actions → vuelve al Product Backlog para cuando se publique el repositorio.

---

## 6. Sprint Review

**Qué se muestra al docente guía:**

1. La página de inicio con el estado «Sistema conectado».
2. El apagado del backend y cómo la página informa «Sin conexión con el backend».
3. La estructura del repositorio y los README.
4. El Product Backlog actualizado (ver [`backlog.md`](../backlog.md)).

**Retroalimentación del docente guía:**

| Fecha | Comentario | Acción |
|---|---|---|
| | | |

---

## 7. Sprint Retrospective

**Qué funcionó bien**
- Preparar el entorno antes de programar funciones evitó bloqueos: todo quedó probado de punta a punta.
- Usar Docker para PostgreSQL permitió tener la base de datos lista en minutos.
- Documentar mientras se trabaja (bitácora, README) deja evidencia sin esfuerzo extra.

**Qué se puede mejorar**
- El choque con el puerto 8080 se detectó al ejecutar; conviene revisar puertos ocupados al inicio.
- La integración continua quedó pendiente por depender de GitHub.

**Acciones para el próximo sprint**
1. Antes de cada sesión, abrir Docker Desktop y verificar que los servicios estén encendidos.
2. Guardar una versión en Git (local) al terminar cada historia.

---

## 8. Impedimentos

| Impedimento | Resolución |
|---|---|
| Puerto 8080 ocupado por otro proyecto | Backend movido al puerto 8090 (configurable) |
| Docker Desktop cerrado al iniciar | Se abrió manualmente; queda como paso inicial de cada sesión |
| GitHub Actions no ejecuta los trabajos: «account is locked due to a billing issue» (primera ejecución, 06-12-2026) | El flujo de CI ya está en el repositorio; HE-04 queda bloqueada hasta regularizar la facturación de la cuenta. Mientras tanto, las pruebas se ejecutan localmente antes de cada commit |

---

## 9. Métricas

| Métrica | Valor |
|---|---|
| Puntos comprometidos | 5 |
| Puntos terminados | 3 (HE-01 dividida) |
| Puntos devueltos al backlog | 2 (HE-04) |
| Pruebas automáticas | 2 pasan, 0 fallan |

---

## 10. Próximo sprint

**Sprint 1 — Modelo de datos y base** (semanas 2 y 3)

- **Sprint Goal propuesto:** contar con la base PostgreSQL del modelo entidad-relación, con restricciones, migraciones Flyway y datos de prueba.
- **Historia:** HE-02 (8 puntos).
- **Hito:** H2, modelo entidad-relación y base de datos revisados.
