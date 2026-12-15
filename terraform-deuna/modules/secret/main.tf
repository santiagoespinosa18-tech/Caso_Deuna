resource "aws_secretsmanager_secret" "this" {

  name                    = var.name
  kms_key_id              = var.kms_key_arn
  recovery_window_in_days = 30
  tags                    = var.tags
}
resource "aws_secretsmanager_secret_version" "this" {

  secret_id = aws_secretsmanager_secret.this.id
  secret_string = jsonencode({ username = var.username, password = var.password, engine = "postgres", host = var.host, port = var.port, dbname = var.dbname, dbInstanceIdentifier = var.cluster_identifier
  })
}
data "aws_iam_policy_document" "secret" {

  statement {

    sid    = "AllowApprovedRuntimeRoles"
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = var.allowed_role_arns
    }
    actions   = ["secretsmanager:DescribeSecret", "secretsmanager:GetSecretValue"]
    resources = [aws_secretsmanager_secret.this.arn]

  }
  statement {

    sid    = "DenyInsecureTransport"
    effect = "Deny"
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    actions   = ["secretsmanager:*"]
    resources = [aws_secretsmanager_secret.this.arn]
    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }

  }
}
resource "aws_secretsmanager_secret_policy" "this" {
  secret_arn          = aws_secretsmanager_secret.this.arn
  policy              = data.aws_iam_policy_document.secret.json
  block_public_policy = true
}
resource "aws_secretsmanager_secret_rotation" "this" {

  secret_id           = aws_secretsmanager_secret.this.id
  rotation_lambda_arn = var.rotation_lambda_arn
  rotation_rules {
    automatically_after_days = var.rotation_days
  }
  depends_on = [aws_secretsmanager_secret_version.this, aws_secretsmanager_secret_policy.this]
}
