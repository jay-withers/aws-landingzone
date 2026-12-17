# terraform

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | 6.74.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.74.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_budgets_budget.monthly](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/resources/budgets_budget) | resource |
| [aws_iam_openid_connect_provider.github](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/resources/iam_openid_connect_provider) | resource |
| [aws_iam_policy.repo_agent_boundary](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/resources/iam_policy) | resource |
| [aws_iam_role.repo_agent_deploy](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.repo_agent_deploy](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/resources/iam_role_policy) | resource |
| [aws_s3_bucket.state](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_lifecycle_configuration.state](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/resources/s3_bucket_lifecycle_configuration) | resource |
| [aws_s3_bucket_policy.state](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.state](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_s3_bucket_versioning.state](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/resources/s3_bucket_versioning) | resource |
| [aws_iam_policy_document.repo_agent_boundary](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.repo_agent_deploy](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.repo_agent_trust](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.state_bucket](https://registry.terraform.io/providers/hashicorp/aws/6.74.0/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_account_id"></a> [account\_id](#input\_account\_id) | The AWS account everything here belongs to. | `string` | n/a | yes |
| <a name="input_alert_email_address"></a> [alert\_email\_address](#input\_alert\_email\_address) | Where the budget emails go. Typed in when Terraform asks, or from TF\_VAR\_alert\_email\_address; never a committed tfvars, as this repository is public. | `string` | n/a | yes |
| <a name="input_monthly_budget_usd"></a> [monthly\_budget\_usd](#input\_monthly\_budget\_usd) | Monthly spend, in US dollars, that sends an email. It warns; it doesn't stop anything. | `number` | `1` | no |
| <a name="input_region"></a> [region](#input\_region) | AWS region. | `string` | `"eu-west-2"` | no |
| <a name="input_repo_agent_subject"></a> [repo\_agent\_subject](#input\_repo\_agent\_subject) | The GitHub Actions token subject allowed to be repo-agent's deploy role: its dev environment, in GitHub's immutable form with owner and repository IDs. | `string` | `"repo:jay-withers@288264678/repo-agent@1376310543:environment:dev"` | no |
| <a name="input_state_bucket_name"></a> [state\_bucket\_name](#input\_state\_bucket\_name) | S3 bucket holding every repository's Terraform state. The backend in versions.tf names it too. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_repo_agent_deploy_role_arn"></a> [repo\_agent\_deploy\_role\_arn](#output\_repo\_agent\_deploy\_role\_arn) | AWS\_ROLE\_ARN for repo-agent's GitHub environment, set through github-repos. |
| <a name="output_state_bucket"></a> [state\_bucket](#output\_state\_bucket) | Bucket holding every repository's Terraform state. |
<!-- END_TF_DOCS -->
