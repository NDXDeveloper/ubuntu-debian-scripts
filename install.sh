#!/bin/bash

# Script d'installation des scripts personnels
# Auteur: NDXDev
# Date: $(date +"%Y-%m-%d")

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Fonction pour afficher les messages
print_message() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# Variables
SCRIPTS_DIR="$HOME/scripts"
BASHRC="$HOME/.bashrc"
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

print_message $BLUE "🚀 Installation des scripts personnels"
echo

# 1. Créer le dossier ~/scripts s'il n'existe pas
if [ ! -d "$SCRIPTS_DIR" ]; then
    print_message $YELLOW "📁 Création du dossier $SCRIPTS_DIR..."
    mkdir -p "$SCRIPTS_DIR"
    print_message $GREEN "✓ Dossier créé"
else
    print_message $GREEN "✓ Le dossier $SCRIPTS_DIR existe déjà"
fi

# 2. Copier tous les fichiers .sh
print_message $YELLOW "📦 Copie des fichiers .sh..."
count=0
for script in "$SOURCE_DIR"/**/*.sh "$SOURCE_DIR"/*.sh; do
    if [ -f "$script" ] && [ "$(basename "$script")" != "install.sh" ]; then
        filename=$(basename "$script")
        cp "$script" "$SCRIPTS_DIR/$filename"
        print_message $BLUE "  → $filename copié"
        ((count++))
    fi
done

if [ $count -eq 0 ]; then
    print_message $RED "✗ Aucun fichier .sh trouvé"
    exit 1
else
    print_message $GREEN "✓ $count fichier(s) copié(s)"
fi

# 3. Rendre tous les scripts exécutables
print_message $YELLOW "🔧 Configuration des permissions..."
chmod +x "$SCRIPTS_DIR"/*.sh
print_message $GREEN "✓ Scripts rendus exécutables"

# 4. Ajouter au PATH dans .bashrc
print_message $YELLOW "⚙️  Configuration du PATH dans .bashrc..."

# Vérifier si la configuration existe déjà
if grep -q "# scripts perso" "$BASHRC" 2>/dev/null; then
    print_message $GREEN "✓ Configuration déjà présente dans .bashrc"
else
    # Ajouter la configuration
    cat >> "$BASHRC" << 'EOF'

# scripts perso
if [[ ":$PATH:" != *":$HOME/scripts:"* ]]; then
    export PATH="$HOME/scripts:$PATH"
fi
EOF
    print_message $GREEN "✓ Configuration ajoutée à .bashrc"
fi

# 5. Recharger .bashrc
print_message $YELLOW "🔄 Rechargement de la configuration..."
# Note: source ne fonctionne que dans le shell actuel, on informe l'utilisateur
print_message $BLUE "ℹ️  Pour appliquer les changements dans ce terminal, exécutez:"
print_message $YELLOW "    source ~/.bashrc"
echo

# Résumé
print_message $GREEN "✅ Installation terminée !"
echo
print_message $BLUE "📋 Résumé:"
echo "  • Dossier: $SCRIPTS_DIR"
echo "  • Nombre de scripts: $count"
echo "  • PATH configuré dans: $BASHRC"
echo
print_message $YELLOW "💡 Scripts disponibles:"
ls -1 "$SCRIPTS_DIR"/*.sh 2>/dev/null | while read -r script; do
    echo "  • $(basename "$script" .sh)"
done
echo
print_message $BLUE "🎯 Pour utiliser vos scripts, tapez simplement leur nom (sans .sh)"
print_message $BLUE "   Exemple: check-updates"


