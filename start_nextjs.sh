#!/bin/bash
set -euo pipefail

PROJECT_DIR="$HOME/galeria-fotos"

echo "Iniciando o projeto Next.js..."

if [ ! -d "$PROJECT_DIR" ]; then
    echo "ERRO: $PROJECT_DIR não é uma pasta válida"
    exit 1
fi

cd "$PROJECT_DIR"



# Detecta o gerenciador de pacotes
if [ -f "pnpm-lock.yaml" ]; then
    echo "Executando projeto com pnpm"
    pnpm install   # Garante que as dependências estão instaladas e builds aprovados
    pnpm run build
    pnpm run start
elif [ -f "bun.lockb" ] || [ -f "bun.lock" ]; then
    echo "Executando projeto com bun"
    bun install
    bun run build
    bun run start
elif [ -f "yarn.lock" ]; then
    echo "Executando projeto com yarn"
    yarn install
    yarn run build
    yarn run start
elif [ -f "package-lock.json" ]; then
    echo "Executando projeto com npm"
    npm install
    npm run build
    npm run start
else
    echo "Nenhum gerenciador de pacotes reconhecido. Saindo..."
    exit 1
fi
