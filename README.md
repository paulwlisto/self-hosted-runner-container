# Self-Hosted Runner Container

A GitHub Actions self-hosted runner container image pre-loaded with common DevOps tools. Publishes to GitHub Container Registry (`ghcr.io`) on each release.

## Included Tools

- GitHub CLI (`gh`)
- Azure CLI (`az`)
- .NET SDK 8.0
- Terraform
- Packer
- Helm
- kubectl
- Python 3 + pip
- Node.js + npm
- Git, curl, wget, jq, unzip

## Usage

Run the container with the required environment variables:

```bash
docker run -d \
  -e ORGANIZATION=<your-github-org> \
  -e PAT=<your-personal-access-token> \
  -e RUNNER_NAME=my-runner \
  -e LABELS=linux,docker \
  ghcr.io/<owner>/self-hosted-runner-container:latest
```

### Environment Variables

| Variable       | Required | Description                                      |
| -------------- | -------- | ------------------------------------------------ |
| `ORGANIZATION` | Yes      | GitHub organization to register the runner under |
| `PAT`          | Yes      | Personal access token with `admin:org` scope     |
| `RUNNER_NAME`  | No       | Runner name (defaults to container hostname)     |
| `LABELS`       | No       | Comma-separated labels to apply to the runner    |

### PAT Permissions

The personal access token needs the `admin:org` scope to request runner registration tokens.

## Building Locally

```bash
docker build -t self-hosted-runner -f linux/Dockerfile .
```

To pin a specific runner version:

```bash
docker build --build-arg RUNNER_VERSION=2.321.0 -t self-hosted-runner -f linux/Dockerfile .
```

## Publishing

The image is automatically built and pushed to `ghcr.io` when a GitHub release is published. Create a release with a semver tag (e.g., `v1.0.0`) to trigger the workflow.
