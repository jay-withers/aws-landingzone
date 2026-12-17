# The most any role repo-agent's pipeline creates can ever do.
resource "aws_iam_policy" "repo_agent_boundary" {
  name        = "${local.app}-boundary"
  description = "Permissions boundary for the roles repo-agent's Terraform creates"
  policy      = data.aws_iam_policy_document.repo_agent_boundary.json
}

resource "aws_iam_role" "repo_agent_deploy" {
  name                 = "repo-agent-deploy"
  description          = "GitHub Actions in repo-agent's dev environment: Terraform and releases"
  assume_role_policy   = data.aws_iam_policy_document.repo_agent_trust.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy" "repo_agent_deploy" {
  name   = "deploy"
  role   = aws_iam_role.repo_agent_deploy.id
  policy = data.aws_iam_policy_document.repo_agent_deploy.json
}
