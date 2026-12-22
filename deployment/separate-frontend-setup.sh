#!/bin/bash
set -euxo pipefail
systemd-run --on-active=25m /sbin/shutdown -h now
mkdir -p /opt/assignment
dnf install -y nodejs22 nodejs22-npm nginx
tar xzf /tmp/frontend.tar.gz -C /opt/assignment
cd /opt/assignment
npm-22 ci --omit=dev --ignore-scripts
cat > /etc/systemd/system/assignment-frontend.service <<'EOF'
[Unit]
After=network.target
[Service]
User=nginx
WorkingDirectory=/opt/assignment
Environment=PORT=3000
Environment=BACKEND_URL=http://172.31.36.164:5000
ExecStart=/usr/bin/node-22 server.js
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF
cat > /etc/nginx/conf.d/assignment.conf <<'EOF'
server { listen 80; server_name _; location / { proxy_pass http://127.0.0.1:3000; proxy_set_header Host $host; } }
EOF
python3 - <<'INNER'
from pathlib import Path
p=Path('/etc/nginx/nginx.conf');s=p.read_text();start=s.find('    server {')
if start>=0:
 depth=0
 for i in range(s.index('{',start),len(s)):
  if s[i]=='{':depth+=1
  if s[i]=='}':
   depth-=1
   if depth==0:s=s[:start]+s[i+1:];break
p.write_text(s)
INNER
systemctl daemon-reload
systemctl enable --now assignment-frontend nginx
