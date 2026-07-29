$ErrorActionPreference = "Stop"

Write-Host "=== Configuração da Toolchain (C + XMake + Clangd) ===" -ForegroundColor Cyan

# 1. Verificação do Winget
if (!(Get-Command "winget" -ErrorAction SilentlyContinue)) {
    Write-Host "[Erro] O 'winget' não foi encontrado. Por favor, atualize o 'Instalador de Aplicativo' (App Installer) pela Microsoft Store." -ForegroundColor Red
    exit 1
}

# 2. Instalação das Ferramentas via Winget
Write-Host "* Verificando e instalando ferramentas essenciais (MinGW, XMake e LLVM)..." -ForegroundColor Cyan

if (!(Get-Command "gcc" -ErrorAction SilentlyContinue)) {
    Write-Host "* Instalando GCC (MinGW)..." -ForegroundColor Cyan
    winget install --id=BrechtSanders.WinLibs.UCRT --silent --accept-package-agreements --accept-source-agreements
} else {
    Write-Host "* GCC já está instalado!" -ForegroundColor Green
}

if (!(Get-Command "xmake" -ErrorAction SilentlyContinue)) {
    Write-Host "* Instalando XMake..." -ForegroundColor Cyan
    winget install --id=xmake.xmake --silent --accept-package-agreements --accept-source-agreements
} else {
    Write-Host "* XMake já está instalado!" -ForegroundColor Green
}

if (!(Get-Command "clangd" -ErrorAction SilentlyContinue)) {
    Write-Host "* Instalando LLVM (Clangd)..." -ForegroundColor Cyan
    winget install --id=LLVM.LLVM --silent --accept-package-agreements --accept-source-agreements
} else {
    Write-Host "* Clangd já está instalado!" -ForegroundColor Green
}

# 3. Configuração Permanente do PATH no Windows (Escopo de Usuário)
Write-Host "* Configurando variáveis de ambiente (PATH) de forma permanente..." -ForegroundColor Cyan

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")

$PathsToAdd = @(
    "C:\mingw64\bin",
    "$env:ProgramFiles\xmake",
    "$env:ProgramFiles\LLVM\bin"
)

foreach ($p in $PathsToAdd) {
    if (Test-Path $p) {
        if ($UserPath -notlike "*$p*") {
            $UserPath += ";$p"
            Write-Host "  -> Adicionado ao PATH: $p" -ForegroundColor Green
        }
    }
}

# Salva permanentemente no registro do usuário
[Environment]::SetEnvironmentVariable("Path", $UserPath, "User")

# Aplica as variáveis na sessão atual do PowerShell imediatamente
$env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")

Write-Host "=== Toolchain configurada com sucesso! ===" -ForegroundColor Green
Write-Host "Por favor, feche e abra o seu terminal (PowerShell ou VS Code) para garantir que tudo funcione perfeitamente." -ForegroundColor Cyan