#!/bin/bash
# =============================================================================
# Script de inicialização (User data) para uma instância EC2 com Amazon Linux 2023.
#
# Cole este arquivo inteiro em "Advanced details > User data" ao criar a instância.
# Na primeira inicialização ele:
#   1. cria 1 GB de swap (máquinas pequenas têm pouca memória para o build);
#   2. instala Docker, Docker Compose e Git;
#   3. baixa o projeto do GitHub;
#   4. gera o .env com uma senha aleatória para o banco;
#   5. faz o build da imagem e sobe a API + PostgreSQL com Docker Compose.
#
# Log de tudo: /var/log/nat-ia-setup.log
# =============================================================================
set -euxo pipefail
exec > >(tee -a /var/log/nat-ia-setup.log) 2>&1

REPO_URL="https://github.com/josecardosodev/nat-ia-triagem.git"
BRANCH="main"
APP_DIR="/opt/nat-ia-triagem"

# 1. Swap de 1 GB
if [ ! -f /swapfile ]; then
  dd if=/dev/zero of=/swapfile bs=1M count=1024
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile swap swap defaults 0 0' >> /etc/fstab
fi

# 2. Docker, Git e o plugin Docker Compose
dnf install -y docker git
systemctl enable --now docker

mkdir -p /usr/local/lib/docker/cli-plugins
curl -fsSL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$(uname -m)" \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
usermod -aG docker ec2-user   # permite usar "docker" sem sudo ao entrar por SSH

# 3. Código do projeto
if [ ! -d "$APP_DIR" ]; then
  git clone --depth 1 --branch "$BRANCH" "$REPO_URL" "$APP_DIR"
fi
cd "$APP_DIR"

# 4. Arquivo .env (fica só na máquina, nunca no Git)
if [ ! -f .env ]; then
  cat > .env <<EOF
# Opcional: cole aqui sua chave da Anthropic para a classificação por IA funcionar.
ANTHROPIC_API_KEY=
DB_NAME=chamados
DB_USER=postgres
DB_PASSWORD=$(openssl rand -hex 16)
EOF
  chmod 600 .env
fi

# 5. Build da imagem e subida dos containers
docker build -t nat-ia-triagem:latest .
docker compose up -d

echo "NAT-IA no ar: http://<IP-publico>:8000/docs"
