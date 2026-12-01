# Plat5 Official Registry

Default registry for the [Plat5 CLI](https://github.com/plat5dev/cli), indexing **integrations**, **templates**, and standalone **examples**.

First-party entries use the exact same `registry.yml` and `plat5.plugin.yml` format as third-party registries. See the [CLI registry docs](https://github.com/plat5dev/cli/blob/master/docs/reference/registry.md).

## Contents

### Integrations (hosted in this repo)
- `idp/` — Customer & operator authentication (`plat5-auth`, `auth0`, `okta`, `keycloak`, `custom-oidc`)
- `authorizer/` — Authorization engines (`plat5-rbac`, `cerbos`, `topaz`, `custom-authzen`)
- `observability/` — Telemetry pipelines (`local-lgtm`, `grafana-cloud`, `custom-otlp`)
- `ci/` — CI workflows (`github-actions`)
- `deploy/` — Deployment overlays (`env-overlays`)

### Templates & Examples (indexed from [`plat5dev/templates`](https://github.com/plat5dev/templates))
- Service templates: `go-fiber-service`, `bun-effect-service`, `node-fastify-service`
- Console templates: `solid-customer-console`, `solid-operator-console`
- Standalone examples: `tasks-saas`, `topaz-documents`, `enterprise-sso`

## Validate locally

```bash
plat5 registry validate .
```
