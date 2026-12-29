# `rearm-docker-action`

## About

GitHub Action to build a Docker image, push it to the registry, and submit the release metadata to [ReARM](https://github.com/relizaio/rearm).

## Usage

```yaml
steps:
- uses: relizaio/rearm-docker-action@1.6.0
  with:
    rearm_api_id: <api-id-obtained-from-rearmhub>
    rearm_api_key: <api-key-obtained-from-rearmhub>
    registry_username: <image-registry-username>
    registry_password: <image-registry-password>
    registry_host: <image-registry-host>
    image_namespace: <registry-namespace>
    image_name: <image-name>
```

## Inputs
The action supports the following inputs:

- `rearm_api_id`: The component API ID obtained from Rearm (leave empty with `rearm_auth: github-oidc`).
- `rearm_api_key`: The component API Key obtained from Rearm (leave empty with `rearm_auth: github-oidc`).
- `rearm_auth`: Credential mode, optional: `key` (API ID and key), or `github-oidc` (the job's GitHub identity token; needs `id-token: write` and a ReARM trust rule). Empty picks the mode from the credentials present.
- `rearm_org`: ReARM organization UUID, optional; only for `github-oidc` when several organizations trust the same repository.
- `registry_username`: Username for the image registry.
- `registry_password`: Password for the image registry.
- `registry_host`: Image registry host.
- `image_namespace`: Namespace of the image on registry.
- `image_name`: Name of the image.
- `path`: Path relative to the root of the repo (default is '.').
- `dockerfile_name`: Name of the dockerfile (default is 'Dockerfile').
- `rearm_component_id`: component UUID if an org-wide key is used.
- `push_latest_tag`: Whether to push image with 'latest' tag also, optional, default: `true`
- `platform_architectures`: A comma-separated list of platform architectures, optional, default: `'linux/amd64'`; supported platforms: `'linux/amd64 linux/arm64 linux/s390x linux/arm/v7 linux/arm/v6'`
- `enable_registry_cache`: Use a buildx registry cache (`type=registry`) for Docker layers, optional, default: `false`. The cache is stored as a separate tag in your registry, has no size limit or expiry, and is shared across branches. Cache export errors do not fail the build.
- `registry_cache_ref`: Image reference to store the cache under, optional, default: `<image_namespace>/<image_name>:buildcache`. Must be on a registry the action is logged in to (i.e. `registry_host` or Docker Hub).
- `registry_cache_mode`: `max` (cache all intermediate layers, including multi-stage builds) or `min` (only layers of the final image), optional, default: `max`.
- `rearm_api_url`: ReARM API URL, optional, default: `https://demo.rearmhq.com`.
- `ci_metadata`: Metadata for CI run, (Optional - default is GitHub).
- `enable_sbom`: Generates SBOM and stores it along with the artifact, optional, default: `false`.
- `source_code_sbom_type`: Generates SBOM based on source code analysis, possible values: `npm`, `other`, `none`, optional, default: `none`.
- `enable_public_cosign_sigstore`: Sign deliverables and SBOMs using public sigstore via cosign, optional, default: `false`.
- `enable_codeql`: Enable CodeQL analysis, optional, default: `false`.
- `codeql_language`: Language to analyze with CodeQL, optional, default: `none`.
- `successful_build_lifecycle`: Status on build success to be set on ReARM (DRAFT or ASSEMBLED), optional, default: `ASSEMBLED`.
- `enable_securesbom`: Enable SecureSBOM by ShiftLeftCyber signing of SBOMs, optional, default: `false`.
- `securesbom_pub_key_id`: Public key ID to sign with SecureSBOM by ShiftLeftCyber, optional, default: empty.
- `securesbom_host`: SecureSBOM (by ShiftLeftCyber) host, optional, default: empty.
- `securesbom_api_key`: SecureSBOM (by ShiftLeftCyber) API key, optional, default: empty.
- `sync_custom_properties`: Send this repository's GitHub custom property values to ReARM after the release initialization, optional, default: `false`; see [Repository custom properties](https://github.com/relizaio/rearm-actions/tree/main/initialize#repository-custom-properties) in the initialize README.
- `custom_properties_include`: Globs of the custom property names to send, one per line or comma-separated, optional, default: every property; see [Repository custom properties](https://github.com/relizaio/rearm-actions/tree/main/initialize#repository-custom-properties) in the initialize README.
- `sync_custom_properties_refs`: Further refs (globs on the full ref name, for example `refs/tags/v*`) on which the sync runs too, optional, default: empty; see [Repository custom properties](https://github.com/relizaio/rearm-actions/tree/main/initialize#repository-custom-properties) in the initialize README.
- `sync_custom_properties_fatal`: Fail the job when the sync fails, optional, default: `false` (a failure is a warning); see [Repository custom properties](https://github.com/relizaio/rearm-actions/tree/main/initialize#repository-custom-properties) in the initialize README.

### Federated (keyless) authentication

Instead of an API key, the action can authenticate to ReARM with the identity token GitHub issues to the job (`rearm_auth: github-oidc`). Grant the job `id-token: write`, create a trust rule for this repository in the ReARM organization, and leave `rearm_api_id` and `rearm_api_key` out:

```yaml
permissions:
  contents: read
  id-token: write
steps:
- uses: relizaio/rearm-docker-action@<ref>
  with:
    rearm_auth: github-oidc
    rearm_api_url: https://your.rearm.instance
    registry_username: <image-registry-username>
    registry_password: <image-registry-password>
    registry_host: <image-registry-host>
    image_namespace: <registry-namespace>
    image_name: <image-name>
```

Set `rearm_org` only when several ReARM organizations trust the same repository. The ReARM Mirror takes the same settings through `rearm_mirror_auth` and `rearm_mirror_org`, and needs its own trust rule on the mirror instance.