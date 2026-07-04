output "principal_account_id" {
  description = "ID du compte principal (Identity Center)"
  value       = data.aws_caller_identity.principal.account_id
}

output "target_account_id" {
  description = "ID du compte target"
  value       = data.aws_caller_identity.target.account_id
}

output "bedrock_users" {
  description = "Utilisateurs créés dans IAM Identity Center"
  value       = [for user in aws_identitystore_user.bedrock_users : user.user_name]
}

output "bedrock_group_id" {
  description = "ID du groupe Bedrock dans Identity Center"
  value       = aws_identitystore_group.bedrock_group.group_id
}

output "service_accounts" {
  description = "Comptes de service créés"
  value       = [for user in aws_iam_user.service_accounts : user.name]
}

output "service_account_access_keys" {
  description = "IDs des Access Keys des service accounts"
  value = {
    for name, key in aws_iam_access_key.service_accounts : name => {
      access_key_id = key.id
      # Ne PAS retourner la clé secrète ! À récupérer une seule fois lors de la création
    }
  }
}
