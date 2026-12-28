locals {
  # repo-agent names everything repoagent-<env>*. Its deploy role must not match, or it could edit itself.
  app = "repoagent"

  # The end of most ARNs in this account and region.
  scope = "${var.region}:${var.account_id}"

  functions  = "arn:aws:lambda:${local.scope}:function:${local.app}-*"
  log_groups = "arn:aws:logs:${local.scope}:log-group:/aws/lambda/${local.app}-*"
  tables     = "arn:aws:dynamodb:${local.scope}:table/${local.app}-*"
  topics     = "arn:aws:sns:${local.scope}:${local.app}-*"
  schedules  = "arn:aws:scheduler:${local.scope}:schedule/default/${local.app}-*"
  alarms     = "arn:aws:cloudwatch:${local.scope}:alarm:${local.app}-*"
  parameters = "arn:aws:ssm:${local.scope}:parameter/${local.app}-*"
  # AWS's own ARNs, so no account ID. repo-agent's own policy names the one model it calls.
  models = "arn:aws:bedrock:${var.region}::foundation-model/openai.gpt-oss-*"
  roles  = "arn:aws:iam::${var.account_id}:role/${local.app}-*"
}
