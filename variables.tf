variable "aws_region" {
  description = "AWS region for the runner instance"
  type        = string
  default     = "eu-central-1"
}

variable "github_repo" {
  description = "GitHub repository in owner/repo format"
  type        = string
}

variable "github_pat" {
  description = "Fine-grained PAT with Administration:Read+Write scope on the target repo"
  type        = string
  sensitive   = true
}

variable "instance_type" {
  description = "EC2 instance type for the runner"
  type        = string
  default     = "t3.large"
}

variable "volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 200
}
