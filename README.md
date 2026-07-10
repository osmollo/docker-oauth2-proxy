# docker-oauth2-proxy

Dockerized binary of [oauth2-proxy](https://oauth2-proxy.github.io/oauth2-proxy/) v7.15.3 — a reverse proxy that provides authentication via OAuth2/OpenID Connect.

## Dependencies

| Component | Version | Description |
|---|---|---|
| Alpine Linux | 3.24.1 | Base image (builder + runtime) |
| oauth2-proxy | v7.15.3 | Binario de autenticación proxy |
| ca-certificates | latest | Certificados CA para conexiones TLS |
| curl | latest | Descarga del binario (solo build) |
| grep/sed | latest | Procesamiento del tarball (solo build) |

## Registros Docker

| Registro | URL |
|---|---|
| DockerHub | `osmollo/docker-oauth2-proxy` |
| GitHub Container Registry | `ghcr.io/osmollo/docker-oauth2-proxy` |

### Tags disponibles

| Tag | Descripción |
|---|---|
| `latest` | Última versión en la rama `main` |
| `<version>` | Versión específica (ej. `0.1`) |
| `<version>-<sha>` | Versión + commit SHA |
| `sha-<commit>` | Solo el SHA del commit |

## GitHub Actions

### docker-publish

Se ejecuta automáticamente al hacer push a `main`. Compila la imagen y la sube a DockerHub y GHCR.

**Secrets requeridos:**

| Secret | Descripción |
|---|---|
| `DOCKERHUB_USERNAME` | Usuario de DockerHub |
| `DOCKERHUB_TOKEN` | Token de DockerHub (no la password) |

`GITHUB_TOKEN` se inyecta automáticamente para GHCR.

### test-registry

Workflow manual (`workflow_dispatch`) para verificar la conectividad con los registros sin subir la imagen del proyecto.

## Configuración

Toda la configuración se realiza mediante variables de entorno con el prefijo `OAUTH2_PROXY_`. Cada flag de oauth2-proxy se convierte en variable de entorno capitalizando y reemplazando `-` por `_`.

### Variables obligatorias

| Variable | Descripción |
|---|---|
| `OAUTH2_PROXY_PROVIDER` | Proveedor OAuth (ver [proveedores soportados](#proveedores-soportados)) |
| `OAUTH2_PROXY_CLIENT_ID` | Client ID de la aplicación OAuth |
| `OAUTH2_PROXY_CLIENT_SECRET` | Client Secret de la aplicación OAuth |
| `OAUTH2_PROXY_COOKIE_SECRET` | Secreto para cifrar la cookie de sesión |

### Generar cookie secret

```bash
openssl rand -base64 32 | tr -- '+/' '-_'
```

### Variables de configuración del ejemplo

| Variable | Valor ejemplo | Descripción |
|---|---|---|
| `OAUTH2_PROXY_OIDC_ISSUER_URL` | `https://login.microsoftonline.com/{tenant}/v2.0` | URL del emisor OIDC |
| `OAUTH2_PROXY_HTTP_ADDRESS` | `0.0.0.0:4180` | Dirección y puerto de escucha |
| `OAUTH2_PROXY_UPSTREAMS` | `static://200` | Destino tras autenticar (respuesta estática 200) |
| `OAUTH2_PROXY_EMAIL_DOMAINS` | `*` | Dominios de email permitidos (`*` = todos) |
| `OAUTH2_PROXY_ALLOWED_GROUPS` | `group1,group2` | Grupos permitidos (separados por coma) |
| `OAUTH2_PROXY_OIDC_GROUPS_CLAIM` | `groups` | Claim OIDC que contiene los grupos |
| `OAUTH2_PROXY_SCOPE` | `openid email profile` | Scopes OAuth solicitados |
| `OAUTH2_PROXY_PROXY_PREFIX` | `/oauth2` | Ruta base del proxy |
| `OAUTH2_PROXY_COOKIE_SECURE` | `true` | Solo enviar cookie por HTTPS |
| `OAUTH2_PROXY_COOKIE_SAMESITE` | `lax` | Política SameSite de la cookie |
| `OAUTH2_PROXY_COOKIE_HTTPONLY` | `true` | Acceso solo vía HTTP (no JavaScript) |
| `OAUTH2_PROXY_COOKIE_PATH` | `/` | Path de la cookie |
| `OAUTH2_PROXY_REVERSE_PROXY` | `true` | Aceptar headers X-Forwarded-* |
| `OAUTH2_PROXY_SKIP_PROVIDER_BUTTON` | `true` | Redirigir directamente al login |
| `OAUTH2_PROXY_SET_XAUTHUSER` | `true` | Setear header X-Auth-Request-User |
| `OAUTH2_PROXY_SET_XAUTHREQUEST` | `true` | Setear headers X-Auth-Request-* |
| `OAUTH2_PROXY_PASS_AUTHORIZATION_HEADER` | `true` | Pasar Authorization Bearer al upstream |
| `OAUTH2_PROXY_PASS_USER_HEADERS` | `true` | Pasar X-Forwarded-User/Email/Groups |
| `OAUTH2_PROXY_WHITELIST_DOMAINS` | `.midominio.local` | Dominios permitidos para redirect |
| `OAUTH2_PROXY_TRUSTED_PROXY_IP` | `192.168.200.0/24` | IPs de reverse proxies de confianza |

### Variables adicionales útiles

| Variable | Descripción |
|---|---|
| `OAUTH2_PROXY_FORCE_HTTPS` | Redirigir a HTTPS |
| `OAUTH2_PROXY_REDIRECT_URL` | URL de callback OAuth explícita |
| `OAUTH2_PROXY_SESSION_STORE_TYPE` | Backend de sesión: `cookie` (default) o `redis` |
| `OAUTH2_PROXY_REDIS_CONNECTION_URL` | URL del servidor Redis (si usa redis como sesión) |
| `OAUTH2_PROXY_SKIP_JWT_BEARER_TOKENS` | Saltar auth si el JWT es válido |
| `OAUTH2_PROXY_SKIP_AUTH_ROUTES` | Rutas que no requieren auth (formato: `method=path_regex`) |
| `OAUTH2_PROXY_CODE_CHALLENGE_METHOD` | PKCE: `plain` o `S256` (recomendado) |
| `OAUTH2_PROXY_EXTRA_JWT_ISSUERS` | ISSs JWT extra para validar |
| `OAUTH2_PROXY_OIDC_JWKS_URL` | URL JWKS si se deshabilita OIDC discovery |
| `OAUTH2_PROXY_BACKEND_LOGOUT_URL` | URL para logout backend (soporta `{id_token}`) |
| `OAUTH2_PROXY_BASIC_AUTH_PASSWORD` | Password para HTTP Basic Auth header |
| `OAUTH2_PROXY_SET_BASIC_AUTH` | Setear HTTP Basic Auth en respuesta |
| `OAUTH2_PROXY_LOGGING_FILENAME` | Archivo de log (default: stdout) |
| `OAUTH2_PROXY_SILENCE_PING_LOGGING` | Deshabilitar logs de /ping y /ready |
| `OAUTH2_PROXY_TRUSTED_IP` | IPs que pueden bypass authentication |

## Proveedores soportados

| Provider | Flag `--provider` |
|---|---|
| Google | `google` (default) |
| GitHub | `github` |
| GitLab | `gitlab` |
| Microsoft Entra ID | `microsoftentra` |
| Keycloak OIDC | `keycloak-oidc` |
| OpenID Connect (genérico) | `oidc` |
| ADFS | `adfs` |
| Bitbucket | `bitbucket` |
| DigitalOcean | `digitalocean` |
| Facebook | `facebook` |
| Gitea/Forgejo | `gitea` |
| LinkedIn | `linkedin` |
| Nextcloud | `nextcloud` |
| Cidaas | `cidaas` |
| Cisco Duo | `ciscoduo` |
| Login.gov | `login-gov` |
| SourceHut | `sourcehut` |

## Endpoints de health check

| Endpoint | Uso |
|---|---|
| `/ping` | Health check básico (liveness) |
| `/ready` | Health check profundo (readiness) |

## Uso con docker-compose

```yaml
services:
  oauth2-proxy:
    image: osmollo/docker-oauth2-proxy:latest
    container_name: oauth2-proxy
    environment:
      OAUTH2_PROXY_PROVIDER: "oidc"
      OAUTH2_PROXY_CLIENT_ID: "<client-id>"
      OAUTH2_PROXY_CLIENT_SECRET: "<client-secret>"
      OAUTH2_PROXY_OIDC_ISSUER_URL: "<issuer-url>"
      OAUTH2_PROXY_HTTP_ADDRESS: "0.0.0.0:4180"
      OAUTH2_PROXY_UPSTREAMS: "http://backend:8080"
      OAUTH2_PROXY_COOKIE_SECRET: "<cookie-secret>"
      OAUTH2_PROXY_COOKIE_SECURE: "true"
      OAUTH2_PROXY_COOKIE_SAMESITE: "lax"
      OAUTH2_PROXY_COOKIE_HTTPONLY: "true"
      OAUTH2_PROXY_COOKIE_PATH: "/"
      OAUTH2_PROXY_EMAIL_DOMAINS: "*"
      OAUTH2_PROXY_PROXY_PREFIX: "/oauth2"
      OAUTH2_PROXY_REVERSE_PROXY: "true"
      OAUTH2_PROXY_SKIP_PROVIDER_BUTTON: "true"
      OAUTH2_PROXY_TRUSTED_PROXY_IP: "192.168.200.0/24"
    restart: unless-stopped
    networks:
      - backend
```

## Upstreams

`oauth2-proxy` soporta múltiples tipos de upstream:

| Tipo | Ejemplo | Descripción |
|---|---|---|
| HTTP/HTTPS | `http://service:8080` | Proxy a servidor HTTP |
| Unix socket | `unix:///path/to/socket` | Proxy a socket Unix |
| Archivos estáticos | `file:///var/www/static/#/static/` | Servir archivos locales |
| Respuesta estática | `static://200` | Respuesta fija (útil para auth-only) |

**Routing por path:** Las upstreams con trailing slash (`/foo/`) hacen match con cualquier path que empiece por `/foo/`. Sin trailing slash (`/foo`) solo matchea exacto.

## Licencia

[MIT](LICENSE) - Copyright (c) 2026 Oscar
