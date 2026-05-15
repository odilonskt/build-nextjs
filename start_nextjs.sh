#!/bin/bash
set -euo pipefail

PROJECT_DIR="$HOME/galeria-fotos"
export NODE_ENV=production

echo "🚀 Iniciando o projeto Next.js em modo produção..."

if [ ! -d "$PROJECT_DIR" ]; then
    echo "❌ ERRO: $PROJECT_DIR não é uma pasta válida"
    exit 1
fi
cd "$PROJECT_DIR"

# 1. Detectar gerenciador
if [ -f "pnpm-lock.yaml" ]; then
    PACKAGE_MANAGER="pnpm"
    # Evita erro de scripts bloqueados (sharp, etc.)
    yes | pnpm approve-builds 2>/dev/null || true
elif [ -f "bun.lockb" ] || [ -f "bun.lock" ]; then
    PACKAGE_MANAGER="bun"
elif [ -f "yarn.lock" ]; then
    PACKAGE_MANAGER="yarn"
elif [ -f "package-lock.json" ]; then
    PACKAGE_MANAGER="npm"
else
    echo "❌ Nenhum lockfile encontrado. Saindo..."
    exit 1
fi

echo "📦 Gerenciador detectado: $PACKAGE_MANAGER"

# 2. Instalar dependências (apenas se ausentes)
if [ ! -d "node_modules" ]; then
    echo "📥 Instalando dependências (primeira execução)..."
    case $PACKAGE_MANAGER in
        pnpm)
            pnpm install --frozen-lockfile
            ;;
        bun)
            bun install
            ;;
        yarn)
            yarn install --frozen-lockfile
            ;;
        npm)
            npm ci   # npm ci usa package-lock.json e é mais rápido para CI/produção
            ;;
    esac
else
    echo "✅ node_modules já existe. Pulando instalação."
fi

# 3. Build
echo "🏗️  Executando build..."
case $PACKAGE_MANAGER in
    pnpm) pnpm run build ;;
    bun)  bun run build ;;
    yarn) yarn run build ;;
    npm)  npm run build ;;
esac

# 4. Start (servidor em produção)
echo "🌟 Iniciando servidor Next.js na porta 3000..."
case $PACKAGE_MANAGER in
    pnpm) pnpm run start ;;
    bun)  bun run start ;;
    yarn) yarn run start ;;
    npm)  npm run start ;;
esac