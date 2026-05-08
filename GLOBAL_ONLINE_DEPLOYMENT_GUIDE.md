# Global Online Deployment Guide (One Server for All Outlets)

This guide explains how to deploy Inventory on one central online server and access it globally by domain.

## Target Architecture

- One cloud server hosts backend API.
- One PostgreSQL instance (or managed DB) serves all outlets.
- All client apps connect to domain URL (not localhost).
- Optional: separate staging server for testing.

Example:
- API domain: `https://api.yourdomain.com`
- App clients use this as `baseUrl`.

## 1) Domain and DNS Setup

1. Buy/use a domain.
2. Create DNS record:
- `A` record for `api.yourdomain.com` -> server public IP
3. Wait for DNS propagation.

## 2) Server Provisioning

Recommended baseline:
- Ubuntu LTS or Windows Server
- 4+ vCPU, 8+ GB RAM (scale by outlet count/traffic)
- SSD storage with backup policy

Install:
- Node.js LTS
- PostgreSQL
- Reverse proxy (Nginx/Caddy/IIS)
- Process manager (PM2 or service manager)

## 3) Backend Deployment

1. Upload backend package (`pms_backend` runtime files).
2. Ensure required files exist:
- `server.exe` (or node runtime start path)
- `license.key`
- `config.enc`
- `sysConfig.enc`
- `client.json` (if cloud sync flow depends on it)
3. Start backend on internal port (example `3000`).
4. Verify health:
- `GET /health`

## 4) Reverse Proxy + SSL

Configure proxy:
- Public `443` -> internal `127.0.0.1:3000`

Enable TLS certificate:
- Let’s Encrypt or trusted CA certificate.

Result:
- Public endpoint becomes `https://api.yourdomain.com`

## 5) App Client Configuration

Update all client/server config files from localhost to domain:

- `server_config.json` `baseUrl`:
  - from `http://127.0.0.1:3000`
  - to `https://api.yourdomain.com`

If multiple places store base URL, update all consistently.

## 6) Multi-Outlet (One Server) Strategy

Use outlet code and role-based data separation.

Key requirements:
- every transaction tied to outlet identity
- strict auth and permission checks per user/outlet
- no cross-outlet data leakage
- regular validation of `client.json` / sync mappings

## 7) Security Checklist (Mandatory)

- HTTPS only (disable plain HTTP for external access).
- Strong JWT secret and credential rotation.
- Firewall:
  - open only `80/443` publicly
  - keep DB port private
- Rate limiting enabled.
- Restrict CORS to trusted origins where possible.
- Protect config/status files from public access.
- Enable server monitoring and login audit trails.

## 8) Backup and Disaster Recovery

Implement both:
- DB backups (daily + retention policy)
- File/config backups (`client.json`, `sync_status.json`, `backup_status.json`, encrypted configs)

Also:
- test restore procedure periodically
- monitor last sync status for each outlet

## 9) Performance and Scaling

For growth:
- tune PostgreSQL
- enable app logs and metrics
- add caching where needed
- consider moving DB to managed service
- use load balancer + multiple app instances for high traffic

## 10) Go-Live Checklist

1. Domain resolves to correct server IP.
2. SSL certificate valid.
3. `/health` returns success.
4. Login works from external network.
5. Purchase/receiving/issue flows work end-to-end.
6. Purchase Request and Damage approvals work as expected.
7. Backup/sync jobs run and update status.
8. At least one recovery drill tested.

## 11) Rollback Plan

Keep:
- previous backend build
- DB backup snapshot before go-live
- previous config files

If deployment fails:
1. stop new deployment
2. restore previous service build
3. restore DB snapshot if schema/data impacted
4. verify health/login/sync before reopening users
