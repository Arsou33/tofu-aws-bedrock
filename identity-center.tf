# Utilisateurs IAM Identity Center
resource "aws_identitystore_user" "bedrock_users" {
  for_each = var.bedrock_users

  provider          = aws.principal
  identity_store_id = data.aws_ssoadmin_instances.identity_center.identity_store_ids[0]
  user_name         = each.key

  name {
    given_name  = each.value.given_name != null ? each.value.given_name : each.key
    family_name = each.value.family_name != null ? each.value.family_name : "Bedrock"
  }

  emails {
    value = each.value.email
  }

  display_name = "Bedrock User - ${each.key}"
}

# Groupe pour les utilisateurs
resource "aws_identitystore_group" "bedrock_group" {
  provider          = aws.principal
  identity_store_id = data.aws_ssoadmin_instances.identity_center.identity_store_ids[0]
  display_name      = var.bedrock_group_name
  description       = "Groupe d'utilisateurs Bedrock"
}

# Ajouter les utilisateurs au groupe
resource "aws_identitystore_group_membership" "bedrock_users_group" {
  for_each = aws_identitystore_user.bedrock_users

  provider          = aws.principal
  identity_store_id = data.aws_ssoadmin_instances.identity_center.identity_store_ids[0]
  group_id          = aws_identitystore_group.bedrock_group.group_id
  member_id         = each.value.user_id
}

# Permission Set pour accéder à Bedrock dans le compte target
resource "aws_ssoadmin_permission_set" "bedrock_access" {
  provider         = aws.principal
  name             = "bedrock-access"
  instance_arn     = data.aws_ssoadmin_instances.identity_center.arns[0]
  session_duration = "PT4H"
  description      = "Accès à Bedrock dans le compte target"
}

# Policy pour le Permission Set - Accès Bedrock complet
resource "aws_ssoadmin_permission_set_inline_policy" "bedrock_access" {
  provider           = aws.principal
  instance_arn       = data.aws_ssoadmin_instances.identity_center.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.bedrock_access.arn
  inline_policy      = data.aws_iam_policy_document.bedrock_access.json
}

data "aws_iam_policy_document" "bedrock_access" {
  statement {
    sid    = "BedrockFullAccess"
    effect = "Allow"
    actions = [
      "bedrock:*",
      "bedrock-runtime:*",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "AWSMarketplaceAccess"
    effect = "Allow"
    actions = [
      "aws-marketplace:Subscribe",
      "aws-marketplace:Unsubscribe",
      "aws-marketplace:ViewSubscriptions",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "SageMakerHubAccess"
    effect = "Allow"
    actions = [
      "sagemaker:ListHubContents",
    ]
    resources = ["arn:aws:sagemaker:*:*:hub/SageMakerPublicHub"]
  }
}

# Assigner le Permission Set au groupe pour le compte target
resource "aws_ssoadmin_account_assignment" "bedrock_group" {
  provider           = aws.principal
  instance_arn       = data.aws_ssoadmin_instances.identity_center.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.bedrock_access.arn
  principal_id       = aws_identitystore_group.bedrock_group.group_id
  principal_type     = "GROUP"
  target_id          = var.target_account_id
  target_type        = "AWS_ACCOUNT"
}
