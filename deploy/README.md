# Deploying manifests.ragentic.io

The registry runs on the homelab k3s cluster in namespace `manifests`. Its
image contains the reviewed Git catalog at one full commit SHA. The app imports
plain indexes and objects into Postgres on boot and serves them through the site
and HTTP API. Deployment remains under the operator's control.

## Pipeline

A PR runs `.github/workflows/ci.yml`: formatting, warning-free compile,
`mix catalog.build --check`, `mix catalog.validate`, and tests. The same
reviewed commit contains catalog source, indexes, and objects. There is no
signing job, key-fetch stage, expiration refresh, or generated follow-up
commit. `catalog.build` is deterministic and needs no key or network access.

Successful CI on `main` starts `.github/workflows/deploy.yml`. Its build job
creates `ghcr.io/ragentic-io/ragentic-manifests:main-<sha12>` with
`MANIFESTS_CATALOG_COMMIT` set to the full checked-out commit. The deploy job
runs only when the repository variable `AUTO_DEPLOY` is `true`, or when an
operator dispatches it with `deploy=true`. The deploy runner mirrors the image
to Harbor, pins the Kubernetes Deployment to its digest, waits for readiness,
and checks the public index and a published application. A failed rollout is
undone by `scripts/deploy.sh`.

To build a ref without deploying:

```sh
gh workflow run deploy.yml -f ref=main
```

To intentionally deploy reviewed `main`:

```sh
gh workflow run deploy.yml -f ref=main -f deploy=true
```

Do not deploy an unreviewed ref. The tag names the Git commit; Kubernetes uses
the image digest. `:latest` is not used.

## Operator runbook

### Prepare a reviewed commit

From a branch based on current `main`, edit source under `catalog/apps/` or
`catalog/items/`, then regenerate and check all committed assets:

```sh
mix catalog.build
mix catalog.build --check
mix catalog.validate
mix precommit
```

Review the source and generated diff in one PR. Draft applications stay in
`browse-index.json` and retain preview-only semantics until a separate review
promotes them. After the PR is merged, check CI for that commit before any
manual deploy. `AUTO_DEPLOY` controls whether passing CI rolls it out.

### Verify the served commit

Compare the site with the same local reviewed checkout:

```sh
for file in index.json browse-index.json items-index.json; do
  curl --fail --silent --show-error "https://manifests.ragentic.io/v1/$file" \
    | cmp - "catalog/$file"
done
curl --fail --silent --show-error \
  'https://manifests.ragentic.io/api/v1/manifests/stripe-openapi?version=latest' \
  >/dev/null
```

The index and bundle digests describe exact file bytes including their terminal
newlines. In GraphX, open `/catalog/registries` and inspect the source status,
then browse the changed entry and compare its version. Draft entries may be
previewed but do not offer a connection flow.

## Manual image build

The normal workflow builds and checks the image. For an operator-controlled
manual build from the reviewed commit:

```sh
C=$(git rev-parse HEAD)
T=$(git rev-parse --short HEAD)-$(date +%Y%m%d%H%M)
docker build --build-arg CATALOG_COMMIT="$C" \
  -t "harbor.home/library/ragentic-manifests:$T" .
```

The operator decides whether to push and roll the resulting image. Never
substitute a different catalog SHA for the checkout being built.

## History and runners

The image carries the current catalog. `Manifests.Catalog.import_git/4` imports
one commit from a local checkout; `Manifests.Catalog.backfill/3` replays catalog
commits to retain older versions in the registry database. Both use the same
plain JSON digest checks.

Before upgrading an existing registry, back up its database. The migration keeps historical signing metadata and makes those fields optional for Git imports. After importing new rows, a downgrade to a release that requires signing metadata needs the pre-upgrade backup. To import an older catalog in the new format, rebuild its sources and commit the generated JSON at a new revision.

`manifests-ci` runs CI and image builds. `manifests-deploy` runs the deployment
job with permission to patch `deploy/manifests` and read pod status in namespace
`manifests`. The runner configuration lives in `deploy/k8s/ci-runners.yaml`.
