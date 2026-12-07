#!/usr/bin/env bash
set -e   # stops immedieatly if any step fails

cd /home/crdcapps/MTB
COMPOSE="docker compose -f docker-compose.yml"

# 1. checks if there are any modifications in the server
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  echo "ERROR: There are uncommitted changes in the server. check 'git status'."
  exit 1
fi

# 2. Latest code
git pull --ff-only origin master
echo "Deploying: $(git log -1 --oneline)"

# 3. Build (code marina parts matrame rebuild avthayi, migathavi cache nunchi vasthayi)
$COMPOSE build mtb_api mtb_frontend

# 4. Restart: backend first, tarvatha frontend
$COMPOSE up -d --no-deps mtb_api
$COMPOSE up -d --no-deps mtb_frontend

# 5. Company nginx reload (container IPs marithe 502 rakunda)
docker exec nginx nginx -t && docker exec nginx nginx -s reload

# 6. Status + health check
$COMPOSE ps
sleep 3
docker exec mtb_api node -e "fetch('http://127.0.0.1:3001/api/health').then(r=>r.text()).then(t=>console.log('HEALTH:', t))"