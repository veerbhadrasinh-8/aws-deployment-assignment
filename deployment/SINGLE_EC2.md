# Task 1: Flask and Express on one EC2 instance

Deployed and verified on 22 December 2026 in ap-south-1.

Instance: `i-0900160fd7cf43ece`, t3.micro, Amazon Linux 2023. Root volume: `vol-02a80045153a24bb3`, encrypted 8 GiB gp3. CPU credit mode: Standard. IMDSv2 required.

Verified URL during deployment: **http://3.108.221.170**. The instance was stopped after evidence capture; this URL is inactive and the automatically assigned IP may change after restart.

## Architecture

Browser → Nginx port 80 → Express at 127.0.0.1:3000 → Gunicorn/Flask at 127.0.0.1:5000.

Both application processes run as the unprivileged nginx user under systemd with restart-on-failure. Only HTTP remains open in the security group. Temporary SSH access restricted to the operator IP was removed after verification. There is no login, private user data, or TLS on this short-lived assignment demo.

## Setup

The source was embedded as a compressed archive in EC2 user data and extracted into `/opt/aws-assignment`. The bootstrap installed Python, Node.js 22 and Nginx; installed application dependencies; wrote two systemd units and an Nginx proxy configuration; and enabled all three services. See `single-ec2-setup.sh` for the installation commands. That reusable script expects the source archive at `/tmp/aws-assignment.tar.gz`.

The bootstrap generated the server-side npm lockfile during installation to fit EC2's user-data size limit. The source submission includes the locally generated package-lock.json. Future deployments should transfer that lockfile with the archive and use npm ci.

## Verification and screenshots

Actual HTTP responses are recorded in `../evidence/single-ec2/http-verification.txt`. HTTP 200 was confirmed for `/`, `/health`, `/api/health`, and `/api/message`. The latter returned:

```json
{"deployment":"single-ec2","message":"Hello from Flask!"}
```

Chrome verified the live rendered response, deployment label and refresh button. Screenshots:

- `../evidence/single-ec2/application.png`: rendered application with the successful Flask response.
- `../evidence/single-ec2/backend-response.png`: actual API response in Chrome.
- `../evidence/single-ec2/ec2-console.jpg`: genuine EC2 console screenshot during first boot.
- `../evidence/single-ec2/bootstrap-output.txt`: AWS console installation logs, with embedded source archive data omitted.

The HTTP verification transcript labels equivalent curl commands; the responses were collected using Python urllib, not a terminal screenshot.

## Stop and cost control

```sh
aws ec2 stop-instances --instance-ids i-0900160fd7cf43ece --profile aws-assignment --region ap-south-1
aws ec2 describe-instances --instance-ids i-0900160fd7cf43ece --profile aws-assignment --region ap-south-1
aws freetier get-account-plan-state --profile aws-assignment --region ap-south-1
```

See stop-request.json, instance-state.json and plan-after-deployment.json in the evidence directory. Billing/credit reporting may lag actual usage. Stopping eliminates running compute usage but retains the EBS disk, which can continue consuming credits. No Paid Plan upgrade was performed. No NAT gateway, load balancer, Elastic IP or paid AMI was created.

All three deployment tasks are complete. See AWS_Deployment_Documentation.docx and README.md for the final submission.
