output "state_bucket" {
  description = "Bucket holding every repository's Terraform state."
  value       = aws_s3_bucket.state.id
}

output "repo_agent_deploy_role_arn" {
  description = "AWS_ROLE_ARN for repo-agent's GitHub environment, set through github-repos."
  value       = aws_iam_role.repo_agent_deploy.arn
}
