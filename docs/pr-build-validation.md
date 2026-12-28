# PR Build Validation

`pr-build-validation.yml` builds the three images Konflux builds from pull
requests and checks that each shipped binary starts far enough to print its
help output.

## Coverage

| Image | Dockerfile |
| --- | --- |
| `odh-llm-d-coordinator` | `Dockerfile.konflux.coordinator` |
| `odh-llm-d-router-disagg-sidecar` | `Dockerfile.konflux.sidecar` |
| `odh-llm-d-router-endpoint-picker` | `Dockerfile.konflux.epp` |

Each job:

1. Builds the image for `linux/amd64`, the platform resolved from the shared
   Konflux pipeline.
2. Checks that the image user is `65532:65532`.
3. Runs the image entrypoint with `--help` and requires a successful,
   non-empty response.

## Local validation

Run one image locally with:

```bash
scripts/validate-build.sh coordinator Dockerfile.konflux.coordinator
scripts/validate-build.sh disagg-sidecar Dockerfile.konflux.sidecar
scripts/validate-build.sh endpoint-picker Dockerfile.konflux.epp
```

The script requires Docker with Buildx.

## Not covered

- Multi-architecture builds beyond `linux/amd64`.
- Chart deployment and operator reconciliation.
- Runtime behavior beyond successful flag parsing.

The repository's existing `ci-pr-checks.yaml` workflow already covers ordinary
development images, Helm chart validation, unit tests, and Router E2E tests.
