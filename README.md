# AWS Deployment Assignment

**Veerbhadrasinh Jadeja**

Flask JSON backend and Express frontend deployed and tested in three configurations in AWS Mumbai (ap-south-1). Open **AWS_Deployment_Documentation.docx** for the complete illustrated submission.

GitHub: https://github.com/veerbhadrasinh-8/aws-deployment-assignment

| Task | Verified deployment URL | Final operating state |
| --- | --- | --- |
| Single EC2 | http://3.108.221.170 | Instance stopped |
| Separate EC2 | http://13.126.124.132 | Both instances stopped |
| Docker, ECR, ECS and VPC | http://13.206.185.187:3000 | Service desired count zero; task stopped |

URLs were verified before shutdown. They are intentionally inactive to conserve credits, as required by the assignment. Public addresses may change after restart. Source, screenshots, HTTP results, deployment definitions and AWS command outputs are included.

## Run locally

Requires Python 3.10+ and Node.js 20+.

Terminal 1, from this folder:

```sh
python3 -m venv .venv
.venv/bin/pip install -r backend/requirements.txt
.venv/bin/python backend/app.py
```

Terminal 2:

```sh
cd frontend
npm ci
npm start
```

Open http://127.0.0.1:3000. Expected: **Hello from Flask!**, **Connected · local**.

```sh
python3 tests/check_http.py http://127.0.0.1:3000 local
```

For local Docker use, stop the preceding local servers, then run:

```sh
docker compose up --build -d
python3 tests/check_http.py http://127.0.0.1:3000 docker-local
docker compose down
```

## Source and deployment files

- backend/: Flask app, Python requirements and Dockerfile.
- frontend/: Express server, page, styles, JavaScript, npm lockfile and Dockerfile.
- compose.yaml: local Docker integration.
- deployment/: commands and explanations for all three AWS configurations, EC2 setup scripts and exact ECS task definition.
- tests/: repeatable HTTP checks.
- evidence/: actual screenshots, HTTP verification, AWS responses, build logs and final stopped-state records.

The browser calls Express on the same origin. Express proxies allowed API routes to Flask, so no browser CORS configuration is required. BACKEND_URL selects the local, separate-host or container backend.

Backend environment: PORT (local development only, default 5000), DEPLOYMENT_MODE (default local). Gunicorn binding is set explicitly in service definitions and Dockerfile.
Frontend environment: PORT (default 3000), HOST (default 127.0.0.1; container sets 0.0.0.0), BACKEND_URL (default http://127.0.0.1:5000).

## Cost and access

The project stayed on the Free Plan. Credits may update after a delay; the final API check reported USD 100 remaining. Three stopped 8 GiB EBS disks, ECR images and retained logs may continue consuming credits. No Paid Plan upgrade, load balancer, NAT gateway, Elastic IP or paid AMI was used. All application compute was stopped after screenshots.

Dependencies are reconstructed using requirements.txt and package-lock.json; node_modules and virtual environments are intentionally excluded. No AWS credentials, registry login tokens or private SSH keys are submitted.

These are short-lived HTTP demonstrations without user accounts or sensitive data. Production use would require HTTPS, a stable endpoint and additional operational controls. Full deployment details are in the Word document and deployment/ guides.
