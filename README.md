# Script de Inicialização de Projeto Next.js em Produção

Este script Bash automatiza o processo de inicialização de um projeto Next.js em ambiente de produção.

Ele foi pensado especialmente para servidores Linux/VPS, facilitando deploys manuais e automatizados.

O script realiza:

- Verificação da pasta do projeto
- Detecção automática do gerenciador de pacotes
- Instalação das dependências
- Build da aplicação
- Inicialização do servidor Next.js

---

# Código Completo

```bash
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

# 2. Instalar dependências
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
            npm ci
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

# 4. Start
echo "🌟 Iniciando servidor Next.js na porta 3000..."

case $PACKAGE_MANAGER in
    pnpm) pnpm run start ;;
    bun)  bun run start ;;
    yarn) yarn run start ;;
    npm)  npm run start ;;
esac
```

---

# Explicação do Script

## 1. Shebang

```bash
#!/bin/bash
```

Define que o script será executado utilizando o Bash.

---

## 2. Modo Seguro do Bash

```bash
set -euo pipefail
```

Ativa proteções importantes:

| Opção | Função |
|---|---|
| `-e` | Encerra o script se algum comando falhar |
| `-u` | Gera erro ao usar variáveis não definidas |
| `pipefail` | Detecta falhas em comandos encadeados |

Isso evita erros silenciosos em produção.

---

## 3. Diretório do Projeto

```bash
PROJECT_DIR="$HOME/galeria-fotos"
```

Define onde a aplicação está localizada.

---

## 4. Ambiente de Produção

```bash
export NODE_ENV=production
```

Ativa o modo produção do Next.js.

Benefícios:

- melhor performance
- menor consumo de memória
- cache otimizado
- compressão
- desativa recursos de desenvolvimento

---

## 5. Verificação da Pasta

```bash
if [ ! -d "$PROJECT_DIR" ]
```

Verifica se o diretório do projeto existe.

Caso não exista:

```bash
exit 1
```

o script é encerrado automaticamente.

---

## 6. Detecção Automática do Gerenciador de Pacotes

O script detecta automaticamente qual gerenciador está sendo usado:

| Lockfile | Gerenciador |
|---|---|
| `pnpm-lock.yaml` | PNPM |
| `yarn.lock` | Yarn |
| `package-lock.json` | NPM |
| `bun.lockb` | Bun |

Isso torna o script reutilizável em diferentes projetos.

---

## 7. Aprovação Automática de Builds no PNPM

```bash
yes | pnpm approve-builds
```

Alguns pacotes nativos como:

- sharp
- bcrypt
- prisma

precisam de aprovação para executar scripts pós-instalação.

Esse comando automatiza esse processo.

---

## 8. Instalação das Dependências

```bash
if [ ! -d "node_modules" ]
```

Evita reinstalar dependências desnecessariamente.

Benefícios:

- menos consumo de CPU
- menos tráfego de rede
- mais velocidade
- menor uso de disco

Muito importante em VPS pequenas.

---

## 9. Build Automatizado

```bash
npm run build
```

Executa automaticamente a compilação do projeto.

Isso garante:

- páginas otimizadas
- geração da pasta `.next`
- verificação de erros
- melhor performance

---

## 10. Inicialização do Servidor

```bash
npm run start
```

Inicia o servidor Next.js em produção.

Por padrão:

```txt
http://localhost:3000
```

---

# Principais Vantagens

## 1. Automatização do Deploy

Sem o script:

```bash
cd projeto
npm install
npm run build
npm run start
```

Com o script:

```bash
./start.sh
```

Tudo é feito automaticamente.

---

## 2. Evita Erros Humanos

O script:

- valida diretórios
- interrompe em caso de erro
- detecta ambiente incorreto
- reduz falhas manuais

Isso evita deploys quebrados.

---

## 3. Melhor Organização

Toda a inicialização fica centralizada em um único arquivo:

```bash
start.sh
```

Facilitando:

- manutenção
- suporte
- documentação
- automação

---

## 4. Compatível com Diferentes Gerenciadores

Funciona com:

- PNPM
- NPM
- Yarn
- Bun

Sem necessidade de alterar o código.

---

## 5. Melhor Performance na VPS

O script evita:

- reinstalações desnecessárias
- builds manuais repetitivos
- erros operacionais

Isso reduz:

- consumo de CPU
- uso de memória
- tráfego de rede

---

## 6. Compatível com PM2

Pode ser integrado facilmente com :contentReference[oaicite:0]{index=0}.

Exemplo:

```bash
pm2 start start.sh --name galeria-fotos
```

Benefícios:

- restart automático
- logs
- monitoramento
- alta disponibilidade
- aplicação continua online após reiniciar a VPS

---

# Vantagens Específicas em VPS

## Deploy Simplificado

Fluxo comum em uma VPS Linux:

```bash
ssh usuario@ip
git pull
./start.sh
```

A aplicação sobe automaticamente.

---

## Padronização

Se houver vários projetos:

```txt
/api
/painel-admin
/site
/landing-page
```

todos podem utilizar o mesmo padrão de deploy.

---

## Melhor para Deploy Manual

Muito útil para servidores:

- EC2
- Hostinger VPS
- Contabo
- DigitalOcean
- Vultr
- Oracle Cloud

---

## Facilita Integração com CI/CD

Pode ser utilizado futuramente em:

- GitHub Actions
- GitLab CI
- Jenkins
- Bitbucket Pipelines

Exemplo:

```bash
ssh servidor "./start.sh"
```

---

# Benefícios Técnicos

| Recurso | Benefício |
|---|---|
| `set -euo pipefail` | Segurança |
| `NODE_ENV=production` | Performance |
| Auto detect package manager | Flexibilidade |
| Build automático | Confiabilidade |
| Verificação de pasta | Evita erros |
| Instalação condicional | Performance |
| Compatível com PM2 | Alta disponibilidade |

---

# Cenário Real em Produção

Fluxo comum:

```txt
1. Acessa VPS via SSH
2. Faz git pull
3. Executa ./start.sh
4. Aplicação sobe automaticamente
```

Isso reduz muito o trabalho operacional.

---

# Resultado Final

Esse script transforma o processo de deploy em algo:

- mais profissional
- mais seguro
- mais rápido
- reutilizável
- padronizado
- escalável

Especialmente importante para aplicações Next.js rodando em ambientes Linux e VPS em produção.