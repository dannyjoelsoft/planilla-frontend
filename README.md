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
docker build --build-arg API_URL=http://ca-planilla-api-dev -t <acr>.azurecr.io/planilla-web-dev:v1 .
```

## CI/CD (GitHub Actions -> ACR y Container Apps)

El workflow [.github/workflows/docker-acr.yml](.github/workflows/docker-acr.yml) compila la imagen multi-stage (`linux/amd64`) pasando `API_URL=http://ca-planilla-api-<env>` en tiempo de build, la publica en el ACR configurado en `planilla-terraform/bootstrap/` y actualiza el Container App correspondiente:

| Evento | Imagen en ACR (`API_URL` build-arg) | Tags | Despliegue en ACA |
|---|---|---|---|
| `pull_request` -> `main` | Solo validación de build (`push: false`, `http://ca-planilla-api-dev`) | — | No |
| `push` -> `main` | `acrplanillawestcentralus.azurecr.io/planilla-web-dev` (`http://ca-planilla-api-dev`) | `latest`, `sha-<7>` | Sí (`ca-planilla-web-dev`) |
| `workflow_dispatch` | `acrplanillawestcentralus.azurecr.io/planilla-web-<env>` (`http://ca-planilla-api-<env>`) | `latest`, `sha-<7>` + `tag` opcional | Opcional (`desplegar: true` por defecto) |

### Configuración requerida en GitHub y Azure
- **Secreto requerido:** `AZURE_CREDENTIALS_PLANILLA` en **Settings -> Secrets and variables -> Actions** (mismo JSON del Service Principal usado en `planilla-terraform`, con rol **`AcrPush`** sobre `acrplanillawestcentralus` y **`Contributor`** sobre `rg-planilla-westcentralus`).
- **Variables opcionales:** `ACR_NAME` (por defecto `acrplanillawestcentralus`) y `AZURE_RESOURCE_GROUP` (por defecto `rg-planilla-westcentralus`).
- **Prerrequisito:** para el despliegue automático (`desplegar: true`), `bootstrap/` y `envs/<env>/` deben haber sido aplicados previamente en Azure. Si solo deseas subir la imagen antes de aplicar Terraform, ejecuta el workflow manualmente con `desplegar` desmarcado.

## Scripts

```bash
npm run dev                         # desarrollo en :3000
npm run build                       # build de producción (output: 'standalone')
node .next/standalone/server.js     # sirve el build standalone en :3000 (después de copiar public y .next/static)
```
