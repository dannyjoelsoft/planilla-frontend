# planilla-frontend

Aplicación web de **Planilla Web**, construida con Next.js 15 + React 19 + TypeScript.

| Repo | Descripción |
|------|-------------|
| [planilla-web](https://github.com/djfernandez/planilla-web) | Paraguas: visión general y `docker-compose` de desarrollo local |
| [planilla-backend](https://github.com/djfernandez/planilla-backend) | API REST NestJS |
| **planilla-frontend** | Aplicación Next.js (este repo) |
| [planilla-docs](https://github.com/djfernandez/planilla-docs) | Arquitectura C4, secuencias y modelo de datos |
| [planilla-terraform](https://github.com/djfernandez/planilla-terraform) | Infraestructura en Azure |

## Funcionalidad

- `login`, `consentimiento` (rúbrica digital), `planilla` (nueva planilla), `historial` (V°B°, pagos, comprobantes, exportación) y `ajustes` (administración).
- Los PDFs (jsPDF / pdf-lib), los correos `.eml` y los Excel (`xlsx`) se generan **en el navegador**.
- Todas las llamadas van a `/api/v1/*`. `next.config.js` las reescribe hacia `API_URL`, así que la API y la web comparten origen y las cookies httpOnly funcionan sin CORS.

## Desarrollo local

Requisitos: Node.js 20+ y la API corriendo (ver [planilla-backend](https://github.com/djfernandez/planilla-backend)).

```bash
npm install
API_URL=http://localhost:3001 npm run dev    # PowerShell: $env:API_URL="http://localhost:3001"; npm run dev
```

La app queda en `http://localhost:3000`.

## Variables

| Variable | Momento | Descripción |
|----------|---------|-------------|
| `API_URL` | **build** y dev | URL base de la API usada por los rewrites. Por defecto `http://localhost:3001` |

> [!IMPORTANT]
> Next.js resuelve los `rewrites()` en `next build`. En Docker hay que pasar `API_URL` como **build-arg**, no solo como variable de entorno en tiempo de ejecución.

## Docker

```bash
# local (docker compose)
docker build -t planilla-web .

# Azure Container Apps (la API se resuelve por su nombre interno)
docker build --build-arg API_URL=http://ca-planilla-api-dev -t <acr>.azurecr.io/planilla-web:v1 .
```

## Scripts

```bash
npm run dev     # desarrollo en :3000
npm run build   # build de producción
npm run start   # sirve el build en :3000
```
