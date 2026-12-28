mock_provider "aws" {
  # Policies are checked for valid JSON, and roles for valid ARNs, even against a mock.
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{}" }
  }

  mock_resource "aws_iam_openid_connect_provider" {
    defaults = { arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com" }
  }

  mock_resource "aws_iam_policy" {
    defaults = { arn = "arn:aws:iam::123456789012:policy/repoagent-boundary" }
  }
}

# A mock provider can't import.
override_resource {
  target = aws_s3_bucket.state
  values = { arn = "arn:aws:s3:::example-tfstate", id = "example-tfstate" }
}

variables {
  account_id          = "123456789012"
  state_bucket_name   = "example-tfstate"
  alert_email_address = "alerts@example.com"
}

run "only_one_github_environment_can_deploy" {
  assert {
    condition = alltrue([
      for c in data.aws_iam_policy_document.repo_agent_trust.statement[0].condition : c.test == "StringEquals"
    ])
    error_message = "the trust must match exactly, never by pattern"
  }

  assert {
    condition = one([
      for c in data.aws_iam_policy_document.repo_agent_trust.statement[0].condition : one(c.values)
      if endswith(c.variable, ":sub")
    ]) == "repo:jay-withers@288264678/repo-agent@1376310543:environment:dev"
    error_message = "the trusted subject is not repo-agent's dev environment"
  }
}

run "pipeline_roles_always_carry_the_boundary" {
  assert {
    condition = alltrue([
      for s in data.aws_iam_policy_document.repo_agent_deploy.statement :
      try(
        one(s.condition).test == "StringEquals"
        && one(s.condition).variable == "iam:PermissionsBoundary"
        && one(one(s.condition).values) == aws_iam_policy.repo_agent_boundary.arn,
        false,
      )
      if length(setintersection(s.actions, ["iam:CreateRole", "iam:DeleteRolePolicy", "iam:PutRolePolicy", "iam:PutRolePermissionsBoundary"])) > 0
    ])
    error_message = "a role could be created or granted permissions without the boundary"
  }

  assert {
    condition = length(setintersection(
      flatten([for s in data.aws_iam_policy_document.repo_agent_deploy.statement : tolist(s.actions) if s.effect != "Deny"]),
      ["iam:DeleteRolePermissionsBoundary", "iam:AttachRolePolicy", "iam:CreatePolicyVersion", "dynamodb:DeleteTable"],
    )) == 0
    error_message = "the deploy role has an action it must never have"
  }
}

run "deploy_role_cannot_edit_itself" {
  assert {
    condition     = !startswith(aws_iam_role.repo_agent_deploy.name, "${local.app}-")
    error_message = "the deploy role's name matches the roles it may edit"
  }

  assert {
    condition = alltrue([
      for s in data.aws_iam_policy_document.repo_agent_deploy.statement :
      tolist(s.resources) == tolist(["arn:aws:iam::123456789012:role/repoagent-*"])
      if anytrue([for a in s.actions : startswith(a, "iam:")])
    ])
    error_message = "an IAM action reaches beyond repo-agent's own roles"
  }
}

run "repo_agent_may_only_call_the_open_weight_models_in_this_region" {
  assert {
    condition = one([
      for s in data.aws_iam_policy_document.repo_agent_boundary.statement : s
      if anytrue([for a in s.actions : startswith(a, "bedrock:")])
    ]).actions == toset(["bedrock:InvokeModel"])
    error_message = "repo-agent may do more on Bedrock than call a model"
  }

  assert {
    condition = one([
      for s in data.aws_iam_policy_document.repo_agent_boundary.statement : s
      if anytrue([for a in s.actions : startswith(a, "bedrock:")])
    ]).resources == toset(["arn:aws:bedrock:eu-west-2::foundation-model/openai.gpt-oss-*"])
    error_message = "repo-agent may call a dearer model, or one in another region"
  }
}

run "state_is_limited_to_its_own_prefix" {
  assert {
    condition = alltrue([
      for s in data.aws_iam_policy_document.repo_agent_deploy.statement :
      alltrue([for r in s.resources : startswith(r, "arn:aws:s3:::example-tfstate/repo-agent/")])
      if length(setintersection(s.actions, ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"])) > 0
    ])
    error_message = "the deploy role can reach another repository's state"
  }
}

run "budget_counts_spending_that_credits_cover" {
  assert {
    condition     = aws_budgets_budget.monthly.cost_types[0].include_credit == false
    error_message = "credits would hide real spending from the budget"
  }

  assert {
    condition     = aws_budgets_budget.monthly.limit_amount == "1"
    error_message = "the budget is not $1"
  }
}

run "rejects_a_wildcard_subject" {
  command = plan

  variables {
    repo_agent_subject = "repo:jay-withers/*:environment:dev"
  }

  expect_failures = [var.repo_agent_subject]
}
