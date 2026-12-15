# Estado remoto

Usar backend S3 dedicado por cuenta/entorno, con bucket de nombre único, versionado habilitado, cifrado SSE-KMS, Block Public Access, política TLS y acceso limitado al rol de CI y al equipo de plataforma. Crear el bucket y la llave de cifrado en una etapa bootstrap separada: Terraform no puede usar como backend un bucket que todavía no existe en la misma inicialización.

Ejemplo de `environments/prod/backend.hcl` (no contiene secretos):

```hcl
bucket         = "deuna-prod-tfstate-ACCOUNT"
key            = "payments/prod/terraform.tfstate"
region         = "us-east-1"
encrypt        = true
kms_key_id     = "arn:aws:kms:us-east-1:ACCOUNT:key/KEY-ID"
use_lockfile   = true
```

Inicializar con `terraform init -backend-config=backend.hcl`. Mantener configuración separada por ambiente y cuenta. El rol de CI debe asumir credenciales temporales vía OIDC, disponer de lectura/escritura sobre el prefijo de estado y permisos mínimos KMS. Habilitar CloudTrail data events en el bucket, alertas sobre cambios de policy y acceso, y versioning para recuperar estado previo. Nunca editar o borrar el objeto de estado manualmente; para moverlo, usar `terraform init -migrate-state` con revisión y respaldo.

El state puede incluir valores sensibles aunque estén marcados `sensitive`; tratarlo como dato confidencial, restringir lectores, no almacenarlo en Git ni exponerlo en artefactos/logs de CI.
