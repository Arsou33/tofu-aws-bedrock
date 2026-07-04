variable "target_account_id" {
  description = "ID du compte AWS cible (ex: bnpp-explo)"
  type        = string
  validation {
    condition     = can(regex("^\\d{12}$", var.target_account_id))
    error_message = "L'ID du compte doit être composé de 12 chiffres."
  }
}

variable "bedrock_users" {
  description = "Utilisateurs dans IAM Identity Center"
  type = map(object({
    email       = string
    given_name  = optional(string)
    family_name = optional(string)
  }))
  default = {}
  validation {
    condition = alltrue([
      for user in var.bedrock_users : can(regex("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", user.email))
    ])
    error_message = "Les emails doivent être au format valide (user@domain.com)."
  }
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
  validation {
    condition = alltrue([
      for name in keys(var.service_accounts) : can(regex("^[a-zA-Z0-9_-]+$", name))
    ])
    error_message = "Les noms doivent contenir uniquement des caractères alphanumériques, tirets et underscores."
  }
}

variable "tags" {
  description = "Tags communs pour toutes les ressources"
  type        = map(string)
  default = {
    ManagedBy = "terraform"
  }
}
