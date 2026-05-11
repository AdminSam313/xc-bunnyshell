#!/bin/bash
set -e

VPS_HOST="86.107.168.186"
VPS_USER="root"
VPS_PORT=22
XC_PORT=10443
BINARY_NAME="xc_86.107.168.186_10443"
REMOTE_PATH="/usr/local/bin/${BINARY_NAME}"

echo "[*] Setting up SSH key..."
mkdir -p ~/.ssh
echo "${SSH_PRIVATE_KEY}" > ~/.ssh/deploy_key
chmod 600 ~/.ssh/deploy_key
ssh-keyscan -H "${VPS_HOST}" >> ~/.ssh/known_hosts 2>/dev/null

SSH_OPTS="-i ~/.ssh/deploy_key -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"

echo "[*] Copying xc binary to VPS..."
scp ${SSH_OPTS} "/${BINARY_NAME}" "${VPS_USER}@${VPS_HOST}:${REMOTE_PATH}"

echo "[*] Setting permissions and launching xc in server mode..."
ssh ${SSH_OPTS} "${VPS_USER}@${VPS_HOST}" bash << REMOTE
chmod +x ${REMOTE_PATH}

# Kill any existing xc listener on this port
pkill -f "${BINARY_NAME}" 2>/dev/null || true
fuser -k ${XC_PORT}/tcp 2>/dev/null || true

# Start xc in server/listener mode, detached
nohup ${REMOTE_PATH} -l -p ${XC_PORT} > /var/log/xc_server.log 2>&1 &
echo "[*] xc started with PID \$!"
sleep 1
ss -tlnp | grep ${XC_PORT} && echo "[+] Listening on ${XC_PORT}" || echo "[!] Port not open yet"
REMOTE

echo "[+] Deploy complete. xc listening on ${VPS_HOST}:${XC_PORT}"
echo "    Connect with: ${BINARY_NAME} ${VPS_HOST} ${XC_PORT}"
