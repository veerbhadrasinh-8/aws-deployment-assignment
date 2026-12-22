#!/bin/bash
set -euxo pipefail
dnf install -y python3 python3-pip nginx nodejs22 nodejs22-npm
mkdir -p /opt/aws-assignment
# Extract the supplied project archive into /opt/aws-assignment here.
tar xzf /tmp/aws-assignment.tar.gz -C /opt/aws-assignment
cd /opt/aws-assignment
python3 -m venv .venv
.venv/bin/pip install -r backend/requirements.txt
cd frontend
npm-22 install --omit=dev --ignore-scripts
cat > /etc/systemd/system/assignment-backend.service <<'EOF'
[Unit]
After=network.target
[Service]
User=nginx
WorkingDirectory=/opt/aws-assignment/backend
Environment=DEPLOYMENT_MODE=single-ec2
ExecStart=/opt/aws-assignment/.venv/bin/gunicorn --bind 127.0.0.1:5000 --workers 1 app:app
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF
cat > /etc/systemd/system/assignment-frontend.service <<'EOF'
[Unit]
After=network.target assignment-backend.service
[Service]
User=nginx
WorkingDirectory=/opt/aws-assignment/frontend
Environment=PORT=3000
Environment=BACKEND_URL=http://127.0.0.1:5000
ExecStart=/usr/bin/node-22 server.js
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF
cat > /etc/nginx/conf.d/assignment.conf <<'EOF'
server {
 listen 80;
 server_name _;
 location / {
  proxy_pass http://127.0.0.1:3000;
  proxy_set_header Host $host;
  proxy_set_header X-Real-IP $remote_addr;
 }
}
EOF
# Remove the packaged default listener to avoid competing default sites.
python3 - <<'INNER'
from pathlib import Path
p=Path('/etc/nginx/nginx.conf')
s=p.read_text();start=s.find('    server {');end=s.find('    }',start)
if start>=0:
 depth=0
 for i in range(s.index('{',start),len(s)):
  if s[i]=='{':depth+=1
  if s[i]=='}':
   depth-=1
   if depth==0:
    s=s[:start]+s[i+1:];break
p.write_text(s)
INNER
systemctl daemon-reload
systemctl enable --now assignment-backend assignment-frontend nginx
