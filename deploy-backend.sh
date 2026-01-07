ssh storageapp-backend 'bash' << EOF 
          #!/bin/bash
          set -e

          cd /home/ubuntu/Personal-Cloud-Drive-Backend-PM2

          echo "Pulling latest backend code..."
          git pull origin main

          cd server

          echo "Checking if package.json changed..."

          if git diff --name-only HEAD~1 HEAD | grep -q "package.json"; then
            echo "package.json changed → running npm install"
            npm ci
          else
            echo "package.json not changed → skipping npm install"
          fi

          echo "Restarting backend..."
          /usr/local/nodejs/bin/pm2 reload StorageApp   

          sudo systemctl reload nginx
          echo "Backend deployed successfully ✅"
EOF