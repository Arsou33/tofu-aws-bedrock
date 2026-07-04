# Data sources du compte principal (Identity Center)
data "aws_ssoadmin_instances" "identity_center" {
  provider = aws.principal
}

data "aws_caller_identity" "principal" {
  provider = aws.principal
}

# Data source du compte target
data "aws_caller_identity" "target" {
  provider = aws.target
}
