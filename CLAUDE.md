# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo does

Terraform for the AWS account's foundations: the state bucket, GitHub Actions'
OIDC trust, each repository's deploy role and the budget. One root module,
`terraform/`, with its values in `terraform/environments/dev.tfvars` (the only
environment). The README has the first apply.

## Commands

```bash
make install   # mise tools and pre-commit hooks
make test      # terraform test, mocked provider, no AWS sign-in
make validate
make lint      # every pre-commit hook
make plan      # needs aws login
```

## Rules

- **Applied by hand only**, by a person signed in with `aws login`. Never add a
  workflow that applies this, or an identity that can.
- **No access keys, ever.** People use `aws login`, GitHub uses OIDC.
- **A deploy role trusts one full GitHub subject**, with owner and repository
  IDs and an environment, matched with `StringEquals`.
- **A deploy role can create roles only with its boundary on them**, and its own
  name must not match the prefix it can edit (`repo-agent-deploy` against
  `repoagent-*`), or it could rewrite itself.
- **repo-agent relies on these names**: `repoagent-*` resources,
  `repoagent-boundary`, `/repoagent-*` parameters, the `repo-agent/` state
  prefix. A new AWS service or runtime action there needs a change here applied
  first.
- **The deploy role can't delete repo-agent's table** (an explicit deny), nor
  delete state, only its lock file.
- **The state bucket is created by `make state-bucket` and imported.** Its name
  is in the backend, the Makefile and the tfvars. It has `prevent_destroy`.
- The AWS provider is pinned exactly while the HashiCorp freeze lasts
  (factory's `docs/delivery.md`). <!-- docs-check: ignore -->
- The budget's email address is never committed: this repository is public.

## Layout

`scripts/check-tf-standards.sh` (verbatim from template-repo-terraform-root)
requires `locals`, `variable`, `output` and `data` blocks in matching files, or
a topic variant such as `data.repo-agent.tf`, and `terraform`/`provider` in
`versions.tf`. The lock file carries hashes for linux_amd64, linux_arm64 and
darwin_arm64. `terraform/README.md` is generated.

Tests mock the provider. A mock can't import, so the bucket is overridden, and
policies are asserted on the `aws_iam_policy_document` inputs, not its JSON.

## Commit messages

Conventional Commits, enforced by commitlint. `no-commit-to-branch` blocks
direct commits to `main`.

## Repo settings

Managed by jay-withers/github-repos (`var.repos["aws-landingzone"]`), not here.

## Decisions not to re-litigate

- **No customer-managed KMS keys**: $1 a month each, and AWS's own keys encrypt everything here.
- **No CloudTrail trail, GuardDuty or Config**: they cost money for one weekly job. CloudTrail's free 90-day event history is on by default.
- **No drift check**: it would need a pipeline identity that can read the whole account.
