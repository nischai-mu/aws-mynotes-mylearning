#!/bin/bash -ex

# Update this with your S3 images bucket
IMAGES_BUCKET=UPDATE_WITH_IMAGES_BUCKET_NAME
AWS_REGION=us-east-1

# Update OS
yum -y update

# Install required packages
yum -y install unzip stress

# Install NVM and Node.js as ec2-user
sudo -u ec2-user bash <<'EOF'
export HOME=/home/ec2-user
export NVM_DIR="$HOME/.nvm"

curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.0/install.sh | bash

source "$NVM_DIR/nvm.sh"

nvm install 20
nvm alias default 20
nvm use 20
EOF

# Download application
mkdir -p /var/app
cd /tmp

wget https://aws-tc-largeobjects.s3-us-west-2.amazonaws.com/ILT-TF-100-TECESS-5/app/app.zip

unzip -o app.zip -d /var/app

# Give ownership to ec2-user
chown -R ec2-user:ec2-user /var/app

# Install application dependencies
sudo -u ec2-user bash <<'EOF'
export HOME=/home/ec2-user
export NVM_DIR="$HOME/.nvm"

source "$NVM_DIR/nvm.sh"

cd /var/app
npm install
EOF

# Create systemd service
cat > /etc/systemd/system/app.service <<EOF
[Unit]
Description=Node.js Employee Directory App
After=network.target

[Service]
Type=simple
User=ec2-user
WorkingDirectory=/var/app

Environment=HOME=/home/ec2-user
Environment=NVM_DIR=/home/ec2-user/.nvm
Environment=PHOTOS_BUCKET=$IMAGES_BUCKET
Environment=AWS_REGION=$AWS_REGION
Environment=AWS_DEFAULT_REGION=$AWS_REGION
Environment=PORT=3000
Environment=SHOW_ADMIN_TOOLS=1

ExecStart=/bin/bash -c 'source /home/ec2-user/.nvm/nvm.sh && cd /var/app && npm start'

Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# Enable and start service
systemctl daemon-reload
systemctl enable app.service
systemctl start app.service

# Show service status
systemctl status app.service --no-pager


#command to debug failed user data
sudo cat /var/log/cloud-init-output.log
