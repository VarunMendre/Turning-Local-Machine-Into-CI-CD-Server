# Turning Local Machine Into a CI/CD Server 🚀

This repository demonstrates how to turn **your local machine (or any always-on server)** into a **fully working CI/CD server** using **GitHub Webhooks**, **Node.js**, **Bash scripts**, and optional **AWS infrastructure (EC2, S3, CloudFront)**.

The system automatically deploys **frontend** and **backend** applications whenever code is pushed to GitHub — without using GitHub Actions, Jenkins, or any third-party CI tools.

---

## 🔥 What This Project Solves

- No GitHub Actions minutes
- No Jenkins setup
- Full control over deployment logic
- Works with **local machine**, **EC2**, or **any Linux server**
- Real-world DevOps concepts (webhooks, signature verification, zero-downtime reloads)

---

## 🧠 High-Level Architecture

```text
GitHub Push Event
        │
        ▼
GitHub Webhook
        │
        ▼
Ngrok Public URL
        │
        ▼
Node.js Webhook Server (app.js)
        │
        ├── deploy-backend.sh  → EC2 + PM2 + Nginx
        │
        └── deploy-frontend.sh → Local Build → S3 → CloudFront
```

---

## 📦 Repositories Involved

| Repository | Purpose |
|---------|--------|
| Turning-Local-Machine-Into-CI-CD-Server | Webhook + CI logic |
| Personal-Cloud-Drive-Backend-PM2 | Backend API (PM2 + Nginx) |
| Personal-Cloud-Drive-Frontend | Frontend (S3 + CloudFront) |

---

## 🌍 Public Access (Ngrok)

Since the CI server runs locally, **Ngrok** is used to expose a public HTTPS endpoint.

You configure this public URL in:
- Backend GitHub repository webhook
- Frontend GitHub repository webhook

Example:
```text
https://abcd-1234.ngrok-free.app/github-webhook
```

---

## 🔐 Security: Webhook Signature Verification

All GitHub webhook requests are verified using **HMAC SHA-256 signatures**.

### Why?
- Prevents unauthorized requests
- Ensures only GitHub can trigger deployments

### File: `webhookSignature.js`

- Reads `X-Hub-Signature-256` header
- Recomputes hash using `GITHUB_WEBHOOK_SECRET`
- Uses `crypto.timingSafeEqual` to prevent timing attacks

If verification fails → request is rejected.

---

## ⚙️ Webhook Server (Core CI Engine)

### File: `app.js`

This Node.js server:

- Listens on port `5000`
- Accepts GitHub webhooks
- Detects which repository triggered the event
- Executes the corresponding deployment script

### Deployment Routing Logic

```js
if (repo === frontend) → deploy-frontend.sh
if (repo === backend)  → deploy-backend.sh
```

Deployment scripts are executed using Node.js `child_process.spawn()`.

---

## 🚀 Backend Deployment Flow (EC2 + PM2)

### File: `deploy-backend.sh`

#### What it does:

1. SSH into EC2 instance
2. Pull latest code from GitHub
3. Check if `package.json` changed
4. Run `npm ci` only if required
5. Reload PM2 cluster (zero downtime)
6. Reload Nginx

#### Why this is efficient:
- Avoids unnecessary dependency installs
- No service downtime
- Production-grade PM2 usage

#### PM2 Reload

```bash
pm2 reload StorageApp
```

Reload keeps existing connections alive.

---

## 🎨 Frontend Deployment Flow (S3 + CloudFront)

### File: `deploy-frontend.sh`

#### What it does:

1. Ensures deployment only from `main` branch
2. Fetches & hard-resets to latest `main`
3. Detects `package-lock.json` changes
4. Runs `npm ci` only when required
5. Builds frontend
6. Syncs build output to S3
7. Invalidates CloudFront cache

#### AWS Services Used

- **S3** – static hosting
- **CloudFront** – CDN & caching

---

## 🧪 Why Conditional `npm ci` Matters

Dependency installation is expensive.

This project installs dependencies **only if lockfiles change**, making deployments:
- Faster
- More deterministic
- CI-friendly

---

## 🖥️ Why EC2 Is Optional

- Backend can run on:
  - EC2
  - VPS
  - Bare metal
  - Another local machine

- Frontend can be deployed from:
  - Local laptop
  - CI server
  - Any Linux box with AWS CLI

---

## 🛠️ Requirements

### Local / CI Machine
- Node.js
- npm
- Bash
- Ngrok
- AWS CLI

### EC2 (Backend)
- Ubuntu
- Node.js
- PM2
- Nginx
- SSH access

---

## 🔐 Environment Variables

Create `.env` file:

```env
GITHUB_WEBHOOK_SECRET=your_secret_here
```

Must match the GitHub webhook secret.

---

## 🧠 Key DevOps Concepts Demonstrated

- GitHub Webhooks
- HMAC signature verification
- SSH-based deployment
- Zero-downtime PM2 reloads
- Conditional dependency installs
- CI without third-party tools
- Local machine as CI runner

---

## ⚠️ Important Notes

- Never commit secrets
- Do not expose Ngrok URL publicly
- Restrict AWS IAM permissions
- Use `pm2 save` + `pm2 startup` on EC2

---

## 🏆 Final Thoughts

This project shows how **real CI/CD systems work under the hood**.

No magic. No abstraction.

Just:
- Git
- Webhooks
- Bash
- Node.js
- Linux

Perfect for:
- Learning DevOps fundamentals
- Custom CI pipelines
- Understanding how GitHub Actions actually work internally

---

⭐ If you learned something from this repo, give it a star!

