#!/bin/bash
set -euxo pipefail
systemd-run --on-active=25m /sbin/shutdown -h now
mkdir -p /opt/assignment
dnf install -y python3 python3-pip
tar xzf /tmp/backend.tar.gz -C /opt/assignment
cd /opt/assignment
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
cat > /etc/systemd/system/assignment-backend.service <<'EOF'
[Unit]
After=network.target
[Service]
User=nobody
WorkingDirectory=/opt/assignment
Environment=DEPLOYMENT_MODE=separate-ec2
ExecStart=/opt/assignment/.venv/bin/gunicorn --bind 0.0.0.0:5000 --workers 1 app:app
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now assignment-backend
