# Gitea on AWS: progress

## Stages
- [x] 1. Plan, cost, pre-checks
- [x] 2. Generic app on kind
- [ ] 3. Terraform on AWS
- [ ] 4. CI with OIDC
- [ ] 5. Deploy and verify
- [ ] 6. Alerting
- [ ] 7. Security
- [ ] 8. Test, destroy, verify clean
- [ ] 9. Runbook and post

## Decisions
- Repo: gitea-platform (public, no secrets/IPs/IDs in git)
- Cloud: AWS first; Azure and GCP later with the same layout
- Region: ap-south-1 (to be confirmed)
- Est. cost while running: ~$0.30-0.35/hr; destroy after each session
- AWS free plan ends Dec 3 2026: write Terraform first, then one apply/verify/destroy block
- Local (kind) stand-ins: Postgres pod for RDS, MinIO for S3, plain Secret for Secrets Manager

## Stage 2 notes (kind)
- Postgres pod = RDS stand-in; SeaweedFS = S3 stand-in (minio/minio image not pullable from Docker Hub)
- SeaweedFS needs enableServiceLinks: false (Service named s3 injects S3_PORT env var that breaks its flags)
- Gitea chart 12.7.0, bundled postgres/valkey off; verified: tables in Postgres, avatars in S3 bucket
- TODO before AWS: set ROOT_URL/DOMAIN (default is git.example.com); real cache/session/queue choices
- Chart PVC has helm.sh/resource-policy keep: delete PVC by hand before terraform destroy

## Azure plan (pre-checks passed, Dec 2026)
- Subscription: Azure subscription 1 (Enabled), 0 resource groups, 6 providers Registered
- Region: canadacentral
- AKS: 2 x Standard_D2s_v3 (DSv3 quota 10, 0 used), Kubernetes 1.36 (default in region)
- NOT usable: Bsv2 family and Dv5/DDSv5/DADSv5 families (quota 0)
- PostgreSQL Flexible Server: Burstable Standard_B1ms, not offer-restricted
- Build order: tfstate bootstrap -> VNet -> AKS (OIDC + workload identity) -> PostgreSQL (private) -> Storage/Blob -> Key Vault + managed identity -> ingress/DNS/TLS (needs domain)
- Gitea storage on Azure: Blob is not S3-compatible, check Gitea docs for the Azure Blob storage type

## Azure stage 3 progress
- [x] tfstate bootstrap (rg-tfstate, versioned container, Storage Blob Data Contributor for my user)
- [x] Backend + provider + rg-gitea applied
- [x] VNet and subnets
- [x] AKS
- [x] PostgreSQL Flexible Server (private)
- [x] Storage + Key Vault
- [x] Managed identity + Gitea deploy
- [ ] Ingress / DNS / TLS (needs domain)
- Lesson: state account owner still needs a data role (403 AuthorizationPermissionMismatch on init)

## Azure session 1 (Dec 2026): applied, tested, destroyed
- Applied 22 resources total (rg, VNet, 2 subnets, AKS, private PostgreSQL B1ms, Blob, Key Vault, ESO identity). Apply took ~7.5 min, destroy verified clean.
- AKS 1.36, 2x D2s_v3 (~$0.188/hr each). Session ran ~1.5h, est. under $1.
- Verified: ESO synced Key Vault secrets (lengths 24/88/24), Gitea on managed Postgres (116 tables), avatars in Blob, repo push + clone via port-forward.
- NOT tested: attachment upload to Blob, pod restart persistence, public URL/TLS (needs domain), monitoring, alerting, CI with OIDC.
- Lessons: Bsv2/Dv5 quota 0 on new subs; state-account owner needs a data role (403 on init);
  Gitea azureblob needs the account key (not passwordless like S3 + IRSA);
  ESO chart download timed out (helm pull first, IPv6 sysctl);
  automatic_upgrade_channel "none" is invalid (omit it);
  base values must not hold storage settings (null override renders <nil>), so storage lives in overlays;
  kubectl context switches to aks-gitea after get-credentials, so check before every command.
- Rebuild: terraform apply, get-credentials, helm pull + install ESO, render-aks.sh, apply external-secrets.yaml, install Gitea (about 45 min).
- Next: AWS retry (SCP check), buy domain, remaining tests, ingress + TLS, monitoring, email + ServiceNow.

## Azure session 1 (Dec 2026): applied, tested, destroyed
- Applied 22 resources total (rg, VNet, 2 subnets, AKS, private PostgreSQL B1ms, Blob, Key Vault, ESO identity). Apply took ~7.5 min, destroy verified clean.
- AKS 1.36, 2x D2s_v3 (~$0.188/hr each). Session ran ~1.5h, est. under $1.
- Verified: ESO synced Key Vault secrets (lengths 24/88/24), Gitea on managed Postgres (116 tables), avatars in Blob, repo push + clone via port-forward.
- NOT tested: attachment upload to Blob, pod restart persistence, public URL/TLS (needs domain), monitoring, alerting, CI with OIDC.
- Lessons: Bsv2/Dv5 quota 0 on new subs; state-account owner needs a data role (403 on init);
  Gitea azureblob needs the account key (not passwordless like S3 + IRSA);
  ESO chart download timed out (helm pull first, IPv6 sysctl);
  automatic_upgrade_channel "none" is invalid (omit it);
  base values must not hold storage settings (null override renders <nil>), so storage lives in overlays;
  kubectl context switches to aks-gitea after get-credentials, so check before every command.
- Rebuild: terraform apply, get-credentials, helm pull + install ESO, render-aks.sh, apply external-secrets.yaml, install Gitea (about 45 min).
- Next: AWS retry (SCP check), buy domain, remaining tests, ingress + TLS, monitoring, email + ServiceNow.
