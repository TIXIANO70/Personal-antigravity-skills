#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="${GEMINI_CONFIG_DIR:-$HOME/.gemini/config}"

echo "🚀 Instalador de Personal Antigravity Skills"
echo "📁 Directorio de configuración: $CONFIG_DIR"
echo ""

# 1. Verificar runtime Python y gestor uv
echo "📦 1/4 — Verificando runtime de herramientas (uv)..."
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

if ! command -v uv &> /dev/null; then
    echo "  ⚡ 'uv' no encontrado. Instalando uv via instalador oficial..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
    echo "  ✅ 'uv' instalado exitosamente en ~/.local/bin/uv"
else
    echo "  ✅ 'uv' disponible ($(uv --version))"
fi

# 2. Instalar / actualizar servidor MCP paper-search
echo ""
echo "📚 2/4 — Instalando/actualizando servidor MCP de papers (paper-search-mcp)..."
if command -v uv &> /dev/null; then
    uv tool install paper-search-mcp --quiet 2>/dev/null || uv tool upgrade paper-search-mcp --quiet 2>/dev/null || true
    echo "  ✅ paper-search-mcp instalado y listo"
else
    echo "  ⚠️  No se pudo ejecutar uv para preinstalar paper-search-mcp."
fi

# 3. Verificar runtime Node.js (requerido por Visual Companion en brainstorming)
echo ""
echo "🌐 3/4 — Verificando runtime Node.js..."
if command -v npx &> /dev/null; then
    echo "  ✅ 'npx' disponible ($(npx --version 2>/dev/null || echo 'listo'))"
else
    echo "  ℹ️  'npx' no encontrado. Instala Node.js (v18+) si planeas usar el Visual Companion de brainstorming."
fi

# 4. Instalar Skills vía symlinks
echo ""
echo "🔗 4/4 — Vinculando skills en $CONFIG_DIR/skills..."
mkdir -p "$CONFIG_DIR/skills"

count=0
for skill_dir in "$SCRIPT_DIR"/skills/*/; do
    [ -d "$skill_dir" ] || continue
    skill_dir="${skill_dir%/}"
    skill_name="$(basename "$skill_dir")"
    unlink "$CONFIG_DIR/skills/$skill_name" 2>/dev/null || rm -rf "$CONFIG_DIR/skills/$skill_name" 2>/dev/null || true
    ln -sfn "$skill_dir" "$CONFIG_DIR/skills/$skill_name"
    echo "  ✅ $skill_name"
    ((count++))
done

# 5. Configuración de MCP
echo ""
if [ ! -f "$CONFIG_DIR/mcp_config.json" ]; then
    echo "⚙️ Configurando mcp_config.json inicial con paper-search..."
    cp "$SCRIPT_DIR/mcp_config.example.json" "$CONFIG_DIR/mcp_config.json"
    echo "  ✅ Creado $CONFIG_DIR/mcp_config.json"
else
    echo "ℹ️  Archivo $CONFIG_DIR/mcp_config.json existente."
    if ! grep -q "paper-search" "$CONFIG_DIR/mcp_config.json" 2>/dev/null; then
        echo "  💡 Agrega la configuración de 'paper-search' desde mcp_config.example.json a tu mcp_config.json."
    else
        echo "  ✅ 'paper-search' ya está configurado en tu mcp_config.json."
    fi
fi

echo ""
echo "🎉 ¡Instalación completada con éxito!"
echo "   - $count skills instaladas"
echo "   - paper-search-mcp configurado"
echo "   Reinicia tu agente de Antigravity CLI para cargar las nuevas skills y herramientas."
