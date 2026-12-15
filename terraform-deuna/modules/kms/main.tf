data "aws_caller_identity" "current" {
}
data "aws_partition" "current" {
}

data "aws_iam_policy_document" "key" {

  statement {

    sid    = "EnableAccountIAMDelegation"
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = ["arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
    actions   = ["kms:*"]
    resources = ["*"]

  }
  statement {

    sid    = "KeyAdministrators"
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = var.admin_role_arns
    }
    actions   = ["kms:Describe*", "kms:Create*", "kms:Enable*", "kms:Disable*", "kms:List*", "kms:Put*", "kms:Update*", "kms:Revoke*", "kms:Delete*", "kms:TagResource", "kms:UntagResource", "kms:Get*", "kms:ScheduleKeyDeletion", "kms:CancelKeyDeletion"]
    resources = ["*"]

  }
  statement {

    sid    = "AllowAWSServiceGrants"
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = var.admin_role_arns
    }
    actions   = ["kms:CreateGrant", "kms:ListGrants", "kms:RevokeGrant"]
    resources = ["*"]
    condition {
      test     = "Bool"
      variable = "kms:GrantIsForAWSResource"
      values   = ["true"]
    }

  }
}

resource "aws_kms_key" "this" {

  description              = "${var.name} at-rest encryption"
  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  enable_key_rotation      = true
  deletion_window_in_days  = 30
  policy                   = data.aws_iam_policy_document.key.json
  tags                     = var.tags
}
resource "aws_kms_alias" "this" {
  name          = "alias/${var.name}"
  target_key_id = aws_kms_key.this.key_id
}
