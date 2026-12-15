# Validación previa al apply

Ejecución local/CI desde `environments/prod`:

```text
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
tflint --recursive
checkov -d . --framework terraform
gitleaks detect --source .
terraform plan -out=tfplan
```

Checkov puede sustituirse por tfsec; ambos analizan malas configuraciones IaC. Gitleaks detecta secretos accidentales. Añadir revisión de IAM Access Analyzer para policies, AWS Config/Security Hub para controles desplegados, y escaneo de imágenes ECS fuera de este repositorio. En CI, fallar ante findings críticos/altos sin excepción aprobada y versionada. Revisar el plan por cambios destructivos, exposición de red, rotación de secretos y costos; el plan guardado también es sensible y requiere acceso restringido.

En `terraform plan`, confirmar que Aurora solo tiene subnets privadas y el SG aprobado, que no aparece acceso público, y que cambios a llaves/buckets/base no ocasionan reemplazos inesperados. Ejecutar primero en entorno no productivo y comprobar la rotación end-to-end.
