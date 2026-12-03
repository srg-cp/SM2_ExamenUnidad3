# SM2_ExamenUnidad3 — Entre Huellas (app móvil Flutter)

- **Autor:** 2022073503 - Colque Ponce, Sergio
- **Curso:** SI-988 Soluciones Móviles II — Examen práctico Unidad III
- **Tipo de examen:** 4 — Seguridad del repositorio y del pipeline
- **Stack:** Flutter 3.35.3 / Dart 3.9.2, Supabase

## Workflows creados

| Archivo | Disparadores | Jobs |
|---|---|---|
| `.github/workflows/security.yml` | push y pull_request a `main`, lunes 08:00 Perú (`0 13 * * 1` UTC), manual (`workflow_dispatch`) | `secretos` (gitleaks + SARIF), `dependencias` (trivy + SARIF), `workflows` (zizmor), `compilar` (pruebas + APK con secrets) |

Además: `.github/dependabot.yml` revisa cada lunes `pub` y `github-actions`.

## Lista de cambios

1. Se dejó en el repositorio solo la app móvil (sin `build`, `.dart_tool`, `.gradle` ni carpetas ajenas al examen).
2. `security.yml` con `permissions: contents: read` global; `security-events: write` solo en los jobs que suben SARIF.
3. Acciones de terceros fijadas al SHA completo con la versión en comentario; gitleaks y trivy se descargan con checksum SHA-256 verificado.
4. `timeout-minutes` en cada job y `concurrency` en el workflow.
5. La URL de Supabase, la clave publicable y la URL del mapa (con su `key`) se leen con `String.fromEnvironment` y llegan por `--dart-define` desde GitHub Secrets (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `MAP_TILE_URL`). En local se usa `config/supabase.local.json`, ignorado por git.
6. Las pruebas que simulaban la sesión de Supabase tenían un JWT falso escrito como texto (gitleaks lo detecta como secreto). Ahora se genera en tiempo de ejecución en `test/support/fake_access_token.dart`, con el mismo valor.
7. Se quitó la prueba que comparaba `assets/branding/only-black.svg` con `../../logo/only-black.svg`, un archivo del repositorio original que no forma parte de este repositorio.
8. `.gitignore` excluye `*.local.json`, `.env`, `key.properties`, `local.properties`, `*.jks` y `*.keystore`.

## Valores sacados del código

| Valor | Dónde está | De dónde se lee |
|---|---|---|
| `SUPABASE_URL` | `lib/core/config/app_config.dart` (`String.fromEnvironment`) | Secret `SUPABASE_URL` en CI / `config/supabase.local.json` en local |
| `SUPABASE_PUBLISHABLE_KEY` | `lib/core/config/app_config.dart` | Secret `SUPABASE_PUBLISHABLE_KEY` / archivo local |
| `MAP_TILE_URL` (incluye `key`) | `lib/core/config/map_config.dart` | Secret `MAP_TILE_URL` / archivo local |

Ejecución local:

```powershell
flutter run --dart-define-from-file=config/supabase.local.json
```

## Revisión de dependencias

Resultado de trivy (HIGH/CRITICAL): ver la ejecución del job `dependencias` y la pestaña Security.

## Archivos del proyecto afectados

- `.github/workflows/security.yml` (nuevo)
- `.github/dependabot.yml` (nuevo)
- `.gitignore`
- `README.md`
- `test/support/fake_access_token.dart` (nuevo) y las 8 pruebas `test/supabase_*_test.dart` que lo usan
- `test/explore_case_preview_test.dart`
- `config/supabase.local.json` (local, no versionado)
