#!/usr/bin/env bash
set -e

VERDE='\033[0;32m'
AZUL='\033[0;34m'
VERMELHO='\033[0;31m'
AMARELO='\033[1;33m'
NC='\033[0m'

echo -e "${AZUL}=== Configuração da Toolchain (C + XMake + Clangd) ===${NC}"

OS="$(uname -s)"

# 1. Verificação e Instalação de Ferramentas por SO
if [ "$OS" = "Linux" ]; then
    echo -e "${AZUL}* Verificando ambiente no Linux...${NC}"
    
    # Verifica se o GCC e o clangd já estão instalados
    MISSING_DEPS=""
    if ! command -v gcc &> /dev/null; then MISSING_DEPS="gcc $MISSING_DEPS"; fi
    if ! command -v clangd &> /dev/null; then MISSING_DEPS="clangd $MISSING_DEPS"; fi

    if [ -n "$MISSING_DEPS" ]; then
        echo -e "${AMARELO}[Aviso] Algumas ferramentas essenciais estão faltando: $MISSING_DEPS${NC}"
        echo -e "${AZUL}Para instalá-las no Linux, é necessário privilégio administrativo.${NC}"
        
        if command -v apt-get &> /dev/null; then
            echo -e "Executando: ${AMARELO}sudo apt-get update && sudo apt-get install -y build-essential clangd git curl wget${NC}"
            sudo apt-get update && sudo apt-get install -y build-essential clangd git curl wget
        elif command -v dnf &> /dev/null; then
            echo -e "Executando: ${AMARELO}sudo dnf install -y @development-tools clangd git curl wget${NC}"
            sudo dnf install -y @development-tools clangd git curl wget
        elif command -v pacman &> /dev/null; then
            echo -e "Executando: ${AMARELO}sudo pacman -Syu --noconfirm base-devel clangd git curl wget${NC}"
            sudo pacman -Syu --noconfirm base-devel clangd git curl wget
        else
            echo -e "${VERMELHO}[Erro] Não foi possível detectar o gerenciador de pacotes automaticamente.${NC}"
            echo -e "Por favor, instale manualmente: build-essential (ou gcc/make), clangd e git."
            exit 1
        fi
    else
        echo -e "${VERDE}* Compilador e Clangd já estão instalados!${NC}"
    fi

elif [ "$OS" = "Darwin" ]; then
    echo -e "${AZUL}* Configurando ambiente no macOS (100% sem sudo/root)...${NC}"
    
    # Ferramentas de linha de comando do Xcode
    if ! xcode-select -p &> /dev/null; then
        echo -e "${AZUL}* Solicitando instalação das Ferramentas de Linha de Comando do Xcode...${NC}"
        xcode-select --install || true
        echo -e "${AMARELO}Aguarde a conclusão da janela de instalação do Xcode que apareceu na sua tela e execute este script novamente.${NC}"
        exit 1
    fi

    # Homebrew local na pasta do usuário (sem sudo)
    if ! command -v brew &> /dev/null; then
        if [ ! -d "$HOME/homebrew" ]; then
            echo -e "${AZUL}* Instalando o Homebrew na sua pasta de usuário (~/homebrew)...${NC}"
            mkdir -p "$HOME/homebrew"
            curl -L https://github.com/Homebrew/brew/tarball/master | tar xz --strip 1 -C "$HOME/homebrew"
        fi
        export PATH="$HOME/homebrew/bin:$PATH"
    else
        eval "$($(command -v brew) shellenv)"
    fi

    # Clangd via Homebrew local
    if ! command -v clangd &> /dev/null; then
        echo -e "${AZUL}* Instalando LLVM (Clangd) via Homebrew...${NC}"
        brew install llvm
    else
        echo -e "${VERDE}* Clangd já está instalado!${NC}"
    fi
else
    echo -e "${VERMELHO}[Erro] Sistema operacional não suportado.${NC}"
    exit 1
fi

# 2. Instalação do XMake (totalmente local na home)
if ! command -v xmake &> /dev/null; then
    echo -e "${AZUL}* Instalando o XMake...${NC}"
    bash <(curl -fsSL https://xmake.io/shget.text)
else
    echo -e "${VERDE}* XMake já está instalado!${NC}"
fi

# 3. Configuração Permanente do PATH em todos os shells possíveis
XMAKE_PATH_LINE='export PATH="$HOME/.xmake/bin:$PATH"'
BREW_PATH_LINE='eval "$($HOME/homebrew/bin/brew shellenv)"'
LLVM_PATH_LINE='export PATH="$(brew --prefix llvm)/bin:$PATH"'

CONFIG_FILES=("$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile")

echo -e "${AZUL}* Configurando o PATH permanentemente nos arquivos de shell...${NC}"
for rc in "${CONFIG_FILES[@]}"; do
    if [ -f "$rc" ] || [[ "$rc" == *".bashrc" && "$SHELL" == *"bash"* ]] || [[ "$rc" == *".zshrc" && "$SHELL" == *"zsh"* ]]; then
        touch "$rc"
        
        if ! grep -q ".xmake/bin" "$rc"; then
            echo -e "\n# XMake PATH" >> "$rc"
            echo "$XMAKE_PATH_LINE" >> "$rc"
        fi

        if [ "$OS" = "Darwin" ]; then
            if ! grep -q "homebrew/bin/brew" "$rc"; then
                echo -e "\n# Homebrew User PATH" >> "$rc"
                echo "$BREW_PATH_LINE" >> "$rc"
            fi
            if ! grep -q "llvm/bin" "$rc"; then
                echo -e "\n# LLVM/Clangd PATH" >> "$rc"
                echo "$LLVM_PATH_LINE" >> "$rc"
            fi
        fi
        echo -e "${VERDE}  -> Atualizado: $rc${NC}"
    fi
done

echo -e "${VERDE}=== Toolchain configurada com sucesso! ===${NC}"
echo -e "Para aplicar as alterações agora mesmo, execute no seu terminal:"
echo -e "  ${AZUL}source ~/.zshrc${NC}  (ou ${AZUL}source ~/.bashrc${NC}, dependendo do seu shell)"