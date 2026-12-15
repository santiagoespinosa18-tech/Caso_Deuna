module "kms" {

  source          = "../../modules/kms"
  name            = "deuna-prod-data"
  admin_role_arns = var.kms_admin_role_arns
  tags            = var.tags
}

module "bucket" {

  source                     = "../../modules/s3"
  bucket_name                = var.data_bucket_name
  kms_key_arn                = module.kms.key_arn
  noncurrent_expiration_days = var.s3_noncurrent_expiration_days
  glacier_transition_days    = var.s3_glacier_transition_days
  tags                       = var.tags
}

module "aurora" {

  source                  = "../../modules/aurora"
  name                    = "deuna-prod-aurora"
  vpc_id                  = var.vpc_id
  private_subnet_ids      = var.private_subnet_ids
  app_security_group_ids  = var.app_security_group_ids
  kms_key_arn             = module.kms.key_arn
  database_name           = var.database_name
  master_username         = "pgadmin"
  master_password         = random_password.pgadmin.result
  instance_class          = var.instance_class
  backup_retention_period = var.backup_retention_period
  deletion_protection     = var.deletion_protection
  tags                    = var.tags
}

resource "random_password" "pgadmin" {

  length           = 32
  special          = true
  override_special = "!#$%&*-_=+?"
}

module "secret" {

  source              = "../../modules/secret"
  name                = "/deuna/prod/aurora/pgadmin"
  kms_key_arn         = module.kms.key_arn
  username            = "pgadmin"
  password            = random_password.pgadmin.result
  host                = module.aurora.cluster_endpoint
  port                = 5432
  dbname              = var.database_name
  cluster_identifier  = module.aurora.cluster_identifier
  rotation_lambda_arn = var.rotation_lambda_arn
  rotation_days       = var.secret_rotation_days
  allowed_role_arns   = var.secret_reader_role_arns
  tags                = var.tags
}
