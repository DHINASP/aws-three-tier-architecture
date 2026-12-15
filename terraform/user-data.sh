#!/bin/bash
set -euo pipefail

# Install and start Docker
dnf install -y docker
systemctl enable --now docker

# Prepare application directory
mkdir -p /opt/employee-app/templates
cd /opt/employee-app

# Restore application source files
echo '${app_py}' | base64 -d > app.py
echo '${requirements}' | base64 -d > requirements.txt
echo '${dockerfile}' | base64 -d > Dockerfile
echo '${index_html}' | base64 -d > templates/index.html

# Download RDS certificate bundle
curl -fsSL \
  https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem \
  -o /opt/employee-app/rds-ca.pem

# Secure database configuration
install -m 600 /dev/null /etc/employee-app.env

aws secretsmanager get-secret-value \
  --secret-id '${db_secret_arn}' \
  --region '${aws_region}' \
  --query SecretString \
  --output text | python3 -c '
import json
import sys
from urllib.parse import quote

secret = json.load(sys.stdin)
username = quote(secret["username"], safe="")
password = quote(secret["password"], safe="")

print("DATABASE_URL=mysql+pymysql://{}:{}@${db_host}:3306/employees?ssl_ca=/etc/rds-ca.pem&ssl_check_hostname=true".format(username, password))
' > /etc/employee-app.env

# Build Docker image
docker build -t employee-app:latest .

# Start application
docker run -d \
  --name employee-app \
  --restart unless-stopped \
  --env-file /etc/employee-app.env \
  -v /opt/employee-app/rds-ca.pem:/etc/rds-ca.pem:ro \
  -p 5000:5000 \
  employee-app:latest