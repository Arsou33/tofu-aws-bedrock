# Comptes de service (IAM Users) dans le compte target
resource "aws_iam_user" "service_accounts" {
  for_each = var.service_accounts

  provider = aws.target
  name     = each.key

  tags = merge(
    var.tags,
    {
      Description = each.value.description
    }
  )
}

# Access Keys pour les service accounts
resource "aws_iam_access_key" "service_accounts" {
  for_each = aws_iam_user.service_accounts

  provider = aws.target
  user     = each.value.name

  depends_on = [aws_iam_user_policy.bedrock_access]
}

# Policy Bedrock - Accès complet pour les service accounts
resource "aws_iam_user_policy" "bedrock_access" {
  for_each = aws_iam_user.service_accounts

  provider = aws.target
  name     = "${each.key}-bedrock"
  user     = each.value.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "BedrockFullAccess"
        Effect = "Allow"
        Action = [
          "bedrock:*",
          "bedrock-runtime:*"
        ]
        Resource = "*"
      },
      {
        Sid    = "AWSMarketplaceAccess"
        Effect = "Allow"
        Action = [
          "aws-marketplace:Subscribe",
          "aws-marketplace:Unsubscribe",
          "aws-marketplace:ViewSubscriptions"
        ]
        Resource = "*"
      }
    ]
  })
}
