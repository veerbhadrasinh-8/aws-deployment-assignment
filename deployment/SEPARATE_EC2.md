# Task 2: Separate EC2 instances

Region: ap-south-1. Existing VPC: vpc-0160673344647fd6c. Both instances use subnet subnet-060f6338f1584a5e8, Amazon Linux 2023, t3.micro, Standard CPU credits, IMDSv2 and encrypted 8 GiB gp3 root disks.

- Backend: i-02327201c92a1f332, private address 172.31.36.164.
- Frontend: i-047c2f813ce21fc63, private address 172.31.41.193.
- Verified frontend URL: http://13.126.124.132 (inactive after stop; address may change).

Browser → frontend Nginx :80 → local Express :3000 → backend private IP :5000 → Gunicorn/Flask.

The backend security group accepts port 5000 only from the frontend security group. It has no public inbound rule. The backend has an automatically assigned public IP for package installation, but its application is not publicly exposed. The frontend allows public port 80. No inbound SSH is configured.

## Setup commands

The scripts separate-backend-setup.sh and separate-frontend-setup.sh contain the actual package, systemd and Nginx setup commands. They expect archives of the backend and frontend directories at /tmp/backend.tar.gz and /tmp/frontend.tar.gz respectively. During the deployment, these archives were embedded in EC2 user data instead of transferred separately. The frontend's BACKEND_URL is http://172.31.36.164:5000.

```sh
# Backend source archive, on your workstation
tar -czf backend.tar.gz -C backend .
# Frontend archive; omit installed dependencies
tar --exclude=node_modules -czf frontend.tar.gz -C frontend .
# On the corresponding instance after transferring the archive
sudo bash separate-backend-setup.sh
sudo bash separate-frontend-setup.sh
# Verify via frontend
python3 tests/check_http.py http://13.126.124.132 separate-ec2
# Stop both after evidence capture
aws ec2 stop-instances --instance-ids i-02327201c92a1f332 i-047c2f813ce21fc63 --profile aws-assignment --region ap-south-1
```

## Verification

Live Chrome checks verified the Flask message, Connected · separate-ec2 label and refresh button. HTTP 200 responses were verified for the frontend health, proxied backend health and proxied message. Evidence is in evidence/separate-ec2: application.png, backend-response.png, genuine EC2 console screenshots for both hosts, bootstrap logs, running configuration, stop request and final stopped state.

Systemd supervises each app. A one-time 25-minute safety shutdown timer was also installed on the first boot; the instances were manually stopped earlier after verification.

The disks remain attached after stopping and continue consuming credits. Do not restart both setup scripts on one machine: each script belongs on its respective instance.
