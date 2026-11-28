# Plat5 Official Registry

Default plugin registry for the [Plat5 CLI](https://github.com/plat5dev/cli).

First-party plugins use the exact same `registry.yml` and `plat5.plugin.yml` format as third-party registries. See the [CLI registry docs](https://github.com/plat5dev/cli/blob/master/docs/reference/registry.md).

## Contents

- `preset/` — Hierarchy and RBAC baselines (`minimal`, `saas`, `enterprise`, `public`)
- `idp/` — Customer & operator authentication (`plat5-auth`, `auth0`, `okta`, `keycloak`, `custom-oidc`)
- `authorizer/` — Authorization engines (`plat5-rbac`, `cerbos`, `topaz`, `custom-authzen`)
- `observability/` — Telemetry pipelines (`local-lgtm`, `grafana-cloud`, `custom-otlp`)
- `ci/` — CI workflows (`github-actions`)
- `deploy/` — Deployment overlays (`env-overlays`)
- `recipe/` — Pre-selected starter stacks (`quickstart`, `b2b-saas`, `enterprise-sso`)
- External templates indexed from [`plat5dev/templates`](https://github.com/plat5dev/templates) (`go-fiber-service`, `bun-effect-service`, `node-fastify-service`, `go-fiber-tasks-api`, `bun-effect-tasks-api`, `node-fastify-tasks-api`, `go-topaz-documents-api`, `solid-customer-console`, `solid-operator-console`)

## Validate locally

```bash
plat5 registry validate .
```
