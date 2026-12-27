variable "region" {
  type    = string
  default = "us-east-1"
}

variable "account_id" {
  type = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "Supply the 12-digit AWS account ID."
  }
}

variable "bucket_name" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "Use a unique 3–63 character bucket name without dots."
  }
}

variable "publisher_principal_arn" {
  description = "Existing IAM user or role used locally to assume the publisher role."
  type        = string
  validation {
    condition     = can(regex("^arn:aws:iam::[0-9]{12}:(user|role)/[a-zA-Z0-9+=,.@_/-]+$", var.publisher_principal_arn))
    error_message = "Specify one IAM user or role ARN, without wildcards."
  }
}

variable "create_github_provider" {
  description = "Enable only if the target account has no GitHub OIDC provider."
  type        = bool
  default     = false
}

variable "allow_reviewed_prs" {
  description = "Enable only after protecting the nix-cache-read GitHub environment with required reviewers."
  type        = bool
  default     = false
}
