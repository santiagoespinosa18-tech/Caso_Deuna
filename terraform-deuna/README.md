# Deuna! — plataforma de datos financiera en AWS

Repositorio de referencia Terraform para una llave KMS, bucket S3, Aurora PostgreSQL y credencial `pgadmin`. El diseño asume una VPC existente con subnets privadas en al menos dos AZ y una Lambda de rotación compatible con Secrets Manager ya desplegada dentro de esa VPC.

## Estructura

```text
terraform-deuna/
├── environments/prod/       # composición, variables y outputs del entorno
├── modules/kms/             # llave, policy y alias
├── modules/s3/              # bucket privado, cifrado, versionado y lifecycle
├── modules/aurora/          # Aurora PostgreSQL, subnet group y SG
├── modules/secret/          # Secrets Manager y rotación automática
└── docs/                    # operación, estado y validación
```

La composición por entorno mantiene configuración separada; los módulos encapsulan recursos reutilizables sin ocultar decisiones críticas. No se incluyen valores sensibles ni credenciales en el repositorio.

## Uso

1. Aprovisionar primero el backend siguiendo [`docs/state.md`](docs/state.md).
2. Copiar `environments/prod/terraform.tfvars.example` como `terraform.tfvars` y completar los IDs de VPC/subnets, CIDRs de clientes y ARN de la Lambda de rotación.
3. Desde `environments/prod`: `terraform init`, `terraform fmt -check -recursive`, `terraform validate`, `terraform plan` y revisión del plan antes de `terraform apply`.
4. Aplicar desde CI con credenciales federadas OIDC y rol IAM de despliegue limitado al entorno.

La Lambda de rotación debe implementar el contrato estándar de Secrets Manager para PostgreSQL, tener conectividad a Aurora y permisos mínimos para leer/actualizar el secreto y cambiar la contraseña. `rotation_lambda_arn` es un prerrequisito explícito: no se despliega una Lambda ficticia que deje una rotación configurada pero inoperante. Ejecutar una rotación de prueba en un entorno no productivo antes del primer apply productivo.

## Decisiones clave

- KMS simétrica, rotación anual de material habilitada y policy acotada a cuenta/roles indicados. La policy preserva administración break-glass y habilita los servicios AWS requeridos mediante grants.
- S3 bloquea todo acceso público, requiere TLS, cifra con SSE-KMS y exige la llave configurada para escrituras. Versionado, transición a Glacier y expiración no actual se parametrizan; validar retención regulatoria antes de fijarla.
- Aurora no tiene endpoint público; únicamente el SG de aplicación puede alcanzar PostgreSQL por 5432. Backups automáticos, Performance Insights y Enhanced Monitoring habilitados. La ventana de backup y retención son parámetros.
- Credencial inicial aleatoria, marcada sensible por Terraform y guardada como JSON en Secrets Manager con CMK. La rotación se configura automáticamente.
- Activar deletion protection en producción y retención de snapshots en eliminación. El estado remoto debe cifrarse y bloquear escrituras concurrentes.

## Validaciones antes de apply

Ver [`docs/validation.md`](docs/validation.md). Como mínimo: `terraform fmt`, `init -backend=false`, `validate`, `tflint`, Checkov o tfsec, y revisión de `terraform plan`. En CI, bloquear hallazgos críticos/altos y detectar secretos; no imprimir archivos tfvars o planes con datos sensibles en logs abiertos.
