#!/bin/bash

# Dossiers de base
dossiers=("js" "css" "src")
dossiersSrc=("img" "fonts")

# Demander le nom du projet
echo -n "Entrez le nom du projet : "
read projectName

if [ -z "$projectName" ]; then
    echo "Nom du projet vide. Abandon."
    read -p "Appuyez sur Entrée pour quitter..."
    exit 1
fi

if [ -d "$projectName" ]; then
    echo "Le projet '$projectName' existe déjà."
    read -p "Appuyez sur Entrée pour quitter..."
    exit 1
fi

# Demander si on utilise PHP
echo -n "Voulez-vous utiliser PHP ? (o/n) : "
read usePHP

# Créer dossiers principaux
mkdir -p "$projectName"
for d in "${dossiers[@]}"; do
    mkdir -p "$projectName/$d"
done
for d in "${dossiersSrc[@]}"; do
    mkdir -p "$projectName/src/$d"
done

dbType=""
# Si PHP
if [[ "$usePHP" == "o" || "$usePHP" == "O" ]]; then
    # Demander si on veut une base
    echo -n "Voulez-vous utiliser une base de données ? (o/n) : "
    read useDB
    if [[ "$useDB" == "o" || "$useDB" == "O" ]]; then
        echo "Choisissez le type de base de données :"
        echo "1) MySQL"
        echo "2) SQLite"
        echo "3) PostgreSQL"
        echo -n "Votre choix (1/2/3) : "
        read dbChoice
        case $dbChoice in
            1) dbType="MySQL" ;;
            2) dbType="SQLite" ;;
            3) dbType="PostgreSQL" ;;
            *) dbType="Inconnu" ;;
        esac
    fi

    # Fichiers PHP
    touch "$projectName/index.php"
    touch "$projectName/css/style.css"
    touch "$projectName/js/main.js"

    # db.php si base
    if [[ "$useDB" == "o" || "$useDB" == "O" ]]; then
        touch "$projectName/db.php"
        if [[ "$dbType" == "MySQL" ]]; then
            cat <<EOF > "$projectName/db.php"
<?php
\$host = 'localhost';
\$db   = 'nom_de_la_base';
\$user = 'root';
\$pass = '';
\$charset = 'utf8mb4';
\$dsn = "mysql:host=\$host;dbname=\$db;charset=\$charset";
\$options = [ PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC ];
try { \$pdo = new PDO(\$dsn, \$user, \$pass, \$options); } catch (PDOException \$e) { echo "Erreur : " . \$e->getMessage(); }
?>
EOF
        elif [[ "$dbType" == "SQLite" ]]; then
            cat <<EOF > "$projectName/db.php"
<?php
\$pdo = new PDO('sqlite:db.sqlite3');
?>
EOF
        fi
    fi

    # index.php
    cat <<EOF > "$projectName/index.php"
<?php
\$title = "Bienvenue dans le projet $projectName";
EOF

    if [[ "$useDB" == "o" || "$useDB" == "O" ]]; then
        echo "include 'db.php';" >> "$projectName/index.php"
    fi

cat <<'EOF' >> "$projectName/index.php"
?>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <title><?php echo $title; ?></title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>
  <h1><?php echo $title; ?></h1>
<?php
if (isset($pdo)) { echo "<p>Connexion à la base réussie !</p>"; } else { echo "<p>Pas de base ou pas de connexion.</p>"; }
?>
  <script src="js/main.js"></script>
</body>
</html>
EOF

else
    # JS pur
    touch "$projectName/index.html"
    touch "$projectName/css/style.css"
    touch "$projectName/js/main.js"

    # index.html
    cat <<EOF > "$projectName/index.html"
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <title>$projectName</title>
  <link rel="stylesheet" href="css/style.css">
</head>
<body>
  <h1>Bienvenue dans le projet $projectName</h1>
  <script src="js/main.js"></script>
</body>
</html>
EOF

    # CSS
    cat <<EOF > "$projectName/css/style.css"
body { font-family: Arial, sans-serif; background:#f0f0f0; padding:20px; color:#333;}
h1 { text-align:center; color:#2c3e50;}
EOF

    # JS
    cat <<'EOF' > "$projectName/js/main.js"
document.addEventListener('DOMContentLoaded', () => { console.log("Projet JS prêt !"); });
EOF

    # Demander si on veut une base côté JS
    echo -n "Voulez-vous utiliser une base de données côté JS ? (o/n) : "
    read useDBJS
    if [[ "$useDBJS" == "o" || "$useDBJS" == "O" ]]; then
        echo "Choisissez le type de base côté JS :"
        echo "1) JSON (fichier db.json)"
        echo "2) MySQL (documentation uniquement)"
        echo -n "Votre choix (1/2) : "
        read dbChoiceJS
        case $dbChoiceJS in
            1) dbType="JSON" ;;
            2) dbType="MySQL" ;;
            *) dbType="Inconnu" ;;
        esac

        # Créer db.json
        cat <<EOF > "$projectName/db.json"
{
  "type": "$dbType",
  "name": "nom_de_la_base",
  "user": "root",
  "password": ""
}
EOF
        echo "Fichier db.json créé pour documenter la base côté JS."

        # Si JSON, ajouter exemple IndexedDB dans main.js
        if [[ "$dbType" == "JSON" ]]; then
            cat <<'EOF' >> "$projectName/js/main.js"

// Exemple IndexedDB pour simuler la base JSON
let request = indexedDB.open("monProjetDB", 1);
request.onupgradeneeded = function(event) {
    let db = event.target.result;
    let store = db.createObjectStore("users", { keyPath: "id", autoIncrement: true });
    store.createIndex("name", "name", { unique: false });
};
request.onsuccess = function(event) {
    let db = event.target.result;
    let tx = db.transaction("users", "readwrite");
    let store = tx.objectStore("users");
    store.add({ name: "Alice" });
    store.add({ name: "Bob" });
    tx.oncomplete = () => console.log("Données ajoutées à IndexedDB !");
};
EOF
        fi
    fi
fi

# .gitignore
cat <<EOF > "$projectName/.gitignore"
# Logs et fichiers temporaires
*.log
*.tmp
*.cache

# Fichiers de configuration sensibles
db.php
db.json
.env

# Node / JS
node_modules/
dist/

# IDE
.vscode/
.idea/
*.swp

# Mac / Windows
.DS_Store
Thumbs.db
EOF

echo ".gitignore créé."

# Affichage arborescence
if command -v tree &> /dev/null; then
    tree "$projectName"
else
    find "$projectName"
fi

echo "Le projet '$projectName' a été créé avec succès !"
read -p "Appuyez sur Entrée pour quitter..."
