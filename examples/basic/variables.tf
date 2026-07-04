variable "aws_region" {
  description = "Région AWS"
  type        = string
  default     = "eu-west-1"
}

variable "target_account_id" {
  description = "ID du compte AWS cible"
  type        = string
}

variable "bedrock_users" {
  description = "Utilisateurs dans IAM Identity Center"
  type = map(object({
    email       = string
    given_name  = optional(string)
    family_name = optional(string)
  }))
  default = {}
}

variable "bedrock_group_name" {
  description = "Nom du groupe dans IAM Identity Center"
  type        = string
  default     = "bedrock-users"
}

variable "service_accounts" {
  description = "Comptes de service (IAM Users) pour les applications"
  type = map(object({
    description = string
  }))
  default = {}
}
