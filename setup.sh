#!/bin/bash
set -e  # Exit on any error

echo "=== Updating system ==="
sudo apt-get update && sudo apt-get upgrade -y

echo "=== Installing packages ==="
sudo apt install -y net-tools nginx sqlite3

echo "=== Configuring firewall ==="
sudo ufw allow 'Nginx HTTP'
sudo ufw status

echo "=== Setting up web root ==="
sudo mkdir -p /var/www/html
sudo chown -R "$USER:$USER" /var/www/html

cat << 'EOF' > /var/www/html/index.html
<html>
  <head>
    <title>This is our test website</title>
  </head>
  <body>
    <p>Hello, holu!</p>
  </body>
</html>
EOF

echo "=== Writing Nginx site config ==="
sudo tee /etc/nginx/sites-available/default > /dev/null << 'EOF'
server {
    listen 80;
    server_name _;
    root /var/www/html;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
EOF

echo "=== Enabling site ==="
sudo ln -sf /etc/nginx/sites-available/default /etc/nginx/sites-enabled/

echo "=== Fixing server_names_hash_bucket_size ==="
# Only uncomment if it's still commented out, and set a proper value
sudo sed -i 's/^#\s*server_names_hash_bucket_size.*/server_names_hash_bucket_size 64;/' /etc/nginx/nginx.conf

echo "=== Testing Nginx config ==="
sudo nginx -t

echo "=== Reloading Nginx ==="
sudo systemctl reload nginx

echo "=== Checking Nginx status ==="
systemctl status nginx --no-pager

echo "=== Installing Node.js (for nginxparser) ==="
if ! command -v node &> /dev/null; then
    curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
    sudo apt install -y nodejs
fi

echo "=== Setting up log parser project ==="
mkdir -p ~/query-nginx-logs
cd ~/query-nginx-logs && npm install nginxparser better-sqlite3

echo "=== Done! ==="
