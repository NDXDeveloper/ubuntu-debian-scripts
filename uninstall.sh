 #!/bin/bash

# Script de désinstallation des scripts personnels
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
BASHRC_BACKUP="$HOME/.bashrc.backup.$(date +%Y%m%d_%H%M%S)"

print_message $RED "🗑️  DÉSINSTALLATION DES SCRIPTS PERSONNELS"
echo

# Demander confirmation
print_message $YELLOW "⚠️  Cette action va :"
echo "  • Supprimer les scripts de $SCRIPTS_DIR"
echo "  • Retirer la configuration du PATH dans .bashrc"
echo "  • Créer une sauvegarde de .bashrc"
echo
read -p "Voulez-vous continuer ? (o/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[OoYy]$ ]]; then
    print_message $BLUE "ℹ️  Désinstallation annulée"
    exit 0
fi

echo

# 1. Liste des scripts à supprimer
if [ -d "$SCRIPTS_DIR" ]; then
    print_message $BLUE "📋 Scripts trouvés dans $SCRIPTS_DIR :"
    script_count=$(ls -1 "$SCRIPTS_DIR"/*.sh 2>/dev/null | wc -l)

    if [ $script_count -gt 0 ]; then
        ls -1 "$SCRIPTS_DIR"/*.sh 2>/dev/null | while read -r script; do
            echo "  • $(basename "$script")"
        done
        echo

        # Confirmation pour supprimer les scripts
        read -p "Supprimer ces $script_count script(s) ? (o/N) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[OoYy]$ ]]; then
            print_message $YELLOW "🗑️  Suppression des scripts..."
            rm -f "$SCRIPTS_DIR"/*.sh
            print_message $GREEN "✓ Scripts supprimés"
        else
            print_message $BLUE "ℹ️  Scripts conservés"
        fi
    else
        print_message $YELLOW "⚠️  Aucun script .sh trouvé dans $SCRIPTS_DIR"
    fi

    # 2. Supprimer le dossier s'il est vide
    if [ -z "$(ls -A "$SCRIPTS_DIR" 2>/dev/null)" ]; then
        print_message $YELLOW "📁 Le dossier $SCRIPTS_DIR est vide"
        read -p "Supprimer le dossier ? (o/N) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[OoYy]$ ]]; then
            rmdir "$SCRIPTS_DIR"
            print_message $GREEN "✓ Dossier supprimé"
        fi
    else
        print_message $BLUE "ℹ️  Le dossier $SCRIPTS_DIR contient d'autres fichiers et sera conservé"
    fi
else
    print_message $YELLOW "⚠️  Le dossier $SCRIPTS_DIR n'existe pas"
fi

echo

# 3. Retirer la configuration du PATH dans .bashrc
if [ -f "$BASHRC" ]; then
    if grep -q "# scripts perso" "$BASHRC" 2>/dev/null; then
        print_message $YELLOW "⚙️  Nettoyage de .bashrc..."

        # Créer une sauvegarde
        cp "$BASHRC" "$BASHRC_BACKUP"
        print_message $GREEN "✓ Sauvegarde créée: $BASHRC_BACKUP"

        # Retirer la configuration (supprime les lignes entre "# scripts perso" et la ligne vide suivante)
        sed -i '/# scripts perso/,/^$/d' "$BASHRC"
        print_message $GREEN "✓ Configuration retirée de .bashrc"
    else
        print_message $BLUE "ℹ️  Aucune configuration trouvée dans .bashrc"
    fi
else
    print_message $YELLOW "⚠️  Fichier .bashrc non trouvé"
fi

echo

# Résumé
print_message $GREEN "✅ Désinstallation terminée !"
echo
print_message $BLUE "📋 Résumé:"
echo "  • Scripts supprimés de: $SCRIPTS_DIR"
echo "  • Configuration retirée de: $BASHRC"
if [ -f "$BASHRC_BACKUP" ]; then
    echo "  • Sauvegarde: $BASHRC_BACKUP"
fi
echo

print_message $YELLOW "💡 Pour appliquer les changements :"
echo "   1. Fermer et rouvrir ce terminal"
echo "   2. Ou exécuter : exec bash"
echo

# Proposer de recharger
read -p "Recharger la configuration maintenant ? (o/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[OoYy]$ ]]; then
    print_message $GREEN "🔄 Rechargement du shell..."
    exec bash
fi
