variable "account_id" {
  description = "The AWS account everything here belongs to."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be 12 digits."
  }
}

variable "region" {
  description = "AWS region."
  type        = string
  default     = "eu-west-2"
}

variable "state_bucket_name" {
  description = "S3 bucket holding every repository's Terraform state. The backend in versions.tf names it too."
  type        = string
}

variable "repo_agent_subject" {
  description = "The GitHub Actions token subject allowed to be repo-agent's deploy role: its dev environment, in GitHub's immutable form with owner and repository IDs."
  type        = string
  default     = "repo:jay-withers@288264678/repo-agent@1376310543:environment:dev"

  validation {
    condition     = can(regex("^repo:[\\w-]+@[0-9]+/[\\w.-]+@[0-9]+:environment:[\\w-]+$", var.repo_agent_subject))
    error_message = "repo_agent_subject must be one full subject with both IDs and an environment, and no wildcard."
  }
}

variable "monthly_budget_usd" {
  description = "Monthly spend, in US dollars, that sends an email. It warns; it doesn't stop anything."
  type        = number
  default     = 1
}

variable "alert_email_address" {
  description = "Where the budget emails go. Typed in when Terraform asks, or from TF_VAR_alert_email_address; never a committed tfvars, as this repository is public."
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email_address))
    error_message = "alert_email_address must be an email address."
  }
}
