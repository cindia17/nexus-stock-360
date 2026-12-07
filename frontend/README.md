# Frontend NEXUS STOCK 360

Tienda web, POS y panel administrativo con Next.js 16 (App Router), React 19, TypeScript y Tailwind CSS 4.

## Ejecutar

Requiere el backend encendido en http://localhost:8090.

```bash
cp .env.example .env.local   # la primera vez
npm install
npm run dev                  # http://localhost:3000
```

## Comandos

| Comando | Uso |
|---|---|
| `npm run dev` | Desarrollo con recarga automática |
| `npm run lint` | Revisión de código con ESLint |
| `npm run build` | Compilación de producción |
| `npm run start` | Ejecuta la compilación de producción |

## Organización

```
src/
├── app/          páginas y rutas (App Router)
├── components/   componentes reutilizables
└── lib/          cliente de la API y utilidades
```

## Reglas

- Las llamadas a la API se hacen desde Server Components mediante `src/lib/api.ts`; la URL del backend no se expone al navegador.
- Los datos que cambian se muestran dentro de `<Suspense>` con un estado de carga (Cache Components está activado).
- Diseño mobile-first: cada pantalla se revisa en 360, 768, 1024 y 1920 px.
- Textos de la interfaz en español; atributos de accesibilidad (`aria-*`, `role`) donde corresponda.
