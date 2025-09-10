#!/bin/bash

# définir les noms de dossiers et fichiers
nomsDossiers=("js" "css" "src")
nomsDossiersSrc=("img" "fonts")
nomsFichiers=("index.html" "style.css" "main.js")

# Demander à l'utilisateur le nom du projet
echo -n "Entrez le nom du projet : "
read projectName

# Vérifier si un nom a été entré
if [ -z "$projectName" ]; then
    echo "Nom du projet vide. Abandon."
    read -p "Appuyez sur Entrée pour quitter..."
    exit 1
fi

# Vérifier si le projet existe déjà
if [ -d "$projectName" ]; then
    echo "Le projet '$projectName' existe déjà."
    read -p "Appuyez sur Entrée pour quitter..."
    exit 1
fi

# Créer le répertoire principal et les sous-dossiers
echo "Création du projet '$projectName'..."
mkdir -p "$projectName"
for dossier in "${nomsDossiers[@]}"; do
    mkdir -p "$projectName/$dossier"
done
for dossier in "${nomsDossiersSrc[@]}"; do
    mkdir -p "$projectName/src/$dossier"
done

# Créer les fichiers
touch "$projectName/${nomsFichiers[0]}"
touch "$projectName/${nomsDossiers[1]}/${nomsFichiers[1]}"
touch "$projectName/${nomsDossiers[0]}/${nomsFichiers[2]}"

# Écrire le contenu de index.html
cat <<EOF > "$projectName/${nomsFichiers[0]}"
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>$projectName</title>
  <link rel="stylesheet" href="${nomsDossiers[1]}/${nomsFichiers[1]}">
</head>
<body>
  <h1>Bienvenue dans le projet $projectName !</h1>
  <script src="${nomsDossiers[0]}/${nomsFichiers[2]}"></script>
</body>
</html>
EOF

# Écrire du contenu de base dans style.css
cat <<EOF > "$projectName/${nomsDossiers[1]}/${nomsFichiers[1]}"
/* Style de base pour $projectName */
body {
    font-family: Arial, sans-serif;
    background-color: #f0f0f0;
    color: #333;
    margin: 0;
    padding: 20px;
}

h1 {
    color: #2c3e50;
    text-align: center;
}
EOF

# Écrire du contenu de base dans main.js
cat <<EOF > "$projectName/${nomsDossiers[0]}/${nomsFichiers[2]}"
// Script de base pour $projectName
document.addEventListener('DOMContentLoaded', () => {
    console.log("Projet $projectName prêt !");
});
EOF

# Afficher l'arborescence si tree est disponible
if command -v tree &> /dev/null; then
    tree "$projectName"
else
    echo "Liste des fichiers :"
    find "$projectName"
fi

echo "Le projet '$projectName' a été créé avec succès !"
read -p "Appuyez sur Entrée pour quitter..."

