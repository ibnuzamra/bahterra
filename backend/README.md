# Backend Configuration

File `.hcl` di folder ini dipakai saat `terraform init -backend-config=...`.

Contoh:

```bash
terraform init -backend-config=../../backend/dev.hcl
```

Pastikan bucket S3 dan DynamoDB lock table sudah ada sebelum init.
