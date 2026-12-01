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
