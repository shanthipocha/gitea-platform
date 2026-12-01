# Gitea on AWS: progress

## Stages
- [x] 1. Plan, cost, pre-checks
- [ ] 2. Generic app on kind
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
