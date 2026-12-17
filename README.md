# aws-landingzone

Terraform for the AWS foundations the jay-withers repositories deploy onto, the
counterpart of
[azure-landingzone](https://github.com/jay-withers/azure-landingzone) and
[gcp-landingzone](https://github.com/jay-withers/gcp-landingzone). One account,
one region (`eu-west-2`, London).

| What | Why |
| --- | --- |
| S3 bucket `jaywithers-tfstate` | Every AWS repository's Terraform state, one prefix each, versioned. Holds this repository's own state too |
| GitHub OIDC provider | GitHub Actions signs in with short-lived tokens, so there are no access keys |
| Role `repo-agent-deploy` | What [repo-agent](https://github.com/jay-withers/repo-agent)'s `dev` environment deploys as |
| Policy `repoagent-boundary` | The most any role repo-agent's pipeline creates can do |
| Budget `monthly` | Emails when spending passes $1 in a month, or is forecast to. It stops nothing |

Everything here costs nothing or a fraction of a cent a month.

**It is applied by hand only.** No pipeline can reach it, so no pipeline can
widen its own access.

## First apply

Once per account, signed in as an administrator, not root:

1. As **root**, in the console's Account page, turn on **IAM user and role
   access to Billing information**. Without it AWS refuses the budget, even to
   an administrator.
2. Set up the tools once per machine with
   [jay-withers/toolchain](https://github.com/jay-withers/toolchain), then
   `mise trust && make install`. The AWS CLI has to be installed as well.
3. Sign in, and check it's the right account and not root:

   ```bash
   aws login --remote --region eu-west-2
   aws sts get-caller-identity
   ```

4. Create the state bucket and apply. Terraform asks for the budget's email
   address, which is never committed:

   ```bash
   make state-bucket
   make apply
   ```

   The plan should import one bucket and destroy nothing.

5. Give the `repo_agent_deploy_role_arn` output to
   [github-repos](https://github.com/jay-withers/github-repos), which sets it on
   repo-agent's `dev` environment.

If Terraform says it has no credentials although `aws sts get-caller-identity`
works, hand it the same short-lived ones:

```bash
eval "$(aws configure export-credentials --format env)"
```

Later changes need a sign-in, `make apply` and the same email address. The plan
hides it, so a typo would quietly redirect the budget's emails: if a plan
changes the budget and you didn't, stop.

## Adding a repository

Copy `terraform/main.repo-agent.tf` and `terraform/data.repo-agent.tf`: a role
trusting one GitHub environment, a boundary, its own state prefix, and only the
services it uses. The subject needs GitHub's immutable IDs:

```bash
gh api repos/jay-withers/<repo>/actions/oidc/customization/sub
```

## Commands

`make` lists them. `make test` and `make lint` need no AWS sign-in; `make plan`
and `make apply` do.

## CI

- **ci-pre-commit**: every hook, Terraform's included. Check: `pre-commit / Pre-commit`.
- **ci-terraform**: init, validate and `terraform test` with a mocked provider. Check: `terraform / Terraform`.
- **ci-codeql**: CodeQL over the workflows.
- **cd-tag**: a semver tag and release on every merge to `main`.

There is no plan in CI: the only identity that could run one is an
administrator.
