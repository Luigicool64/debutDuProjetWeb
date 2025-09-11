#!/bin/bash

# -------------------------------
# Initialisation
# -------------------------------
dossiers=("src/img" "src/fonts")
projectName=""
dbType=""

# Demander le nom du projet
read -p "Entrez le nom du projet : " projectName
if [ -z "$projectName" ]; then
    echo "Nom du projet vide. Abandon."
    exit 1
fi
if [ -d "$projectName" ]; then
    echo "Le projet '$projectName' existe déjà."
    exit 1
fi

# Créer le dossier du projet et se placer dedans
mkdir -p "$projectName"
cd "$projectName" || exit 1

# -------------------------------
# Demande JS / PHP
# -------------------------------
read -p "Voulez-vous utiliser JavaScript (sans framework) ? (o/n) : " useJS
read -p "Voulez-vous utiliser PHP ? (o/n) : " usePHP

# -------------------------------
# Création des dossiers de base
# -------------------------------
for d in "${dossiers[@]}"; do
    mkdir -p "$d"
done

# -------------------------------
# Fonction pour JS et CSS communs
# -------------------------------
createCommonAssets() {
    mkdir -p js css
    # CSS de base
    cat <<EOF > css/style.css
body { font-family: Arial, sans-serif; background:#f0f0f0; padding:20px; color:#333;}
h1 { text-align:center; color:#2c3e50;}
EOF
    # JS de base avec console log personnalisé
    cat <<EOF > js/main.js
document.addEventListener('DOMContentLoaded', () => { console.log("$1 prêt !"); });
EOF
}

# -------------------------------
# JS pur
# -------------------------------
if [[ "$useJS" =~ [oO] && ! "$usePHP" =~ [oO] ]]; then
    createCommonAssets "Projet JS"
    # index.html
    cat <<EOF > index.html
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

    # Base JS optionnelle
    read -p "Voulez-vous utiliser une base de données côté JS ? (o/n) : " useDBJS
    if [[ "$useDBJS" =~ [oO] ]]; then
        echo "Choisissez le type de base côté JS :"
        echo "1) JSON (fichier db.json)"
        echo "2) MySQL (documentation uniquement)"
        read -p "Votre choix (1/2) : " dbChoiceJS
        case $dbChoiceJS in
            1) dbType="JSON" ;;
            2) dbType="MySQL" ;;
            *) dbType="Inconnu" ;;
        esac

        cat <<EOF > db.json
{
  "type": "$dbType",
  "name": "nom_de_la_base",
  "user": "root",
  "password": ""
}
EOF

        if [[ "$dbType" == "JSON" ]]; then
            cat <<'EOF' >> js/main.js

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

# -------------------------------
# PHP
# -------------------------------
if [[ "$usePHP" =~ [oO] ]]; then
    createCommonAssets "Projet PHP"

    # Base de données optionnelle
    read -p "Voulez-vous utiliser une base de données ? (o/n) : " useDB
    if [[ "$useDB" =~ [oO] ]]; then
        echo "Choisissez le type de base de données :"
        echo "1) MySQL"
        echo "2) SQLite"
        echo "3) PostgreSQL"
        read -p "Votre choix (1/2/3) : " dbChoice
        case $dbChoice in
            1) dbType="MySQL" ;;
            2) dbType="SQLite" ;;
            3) dbType="PostgreSQL" ;;
            *) dbType="Inconnu" ;;
        esac

        touch db.php
        if [[ "$dbType" == "MySQL" ]]; then
            cat <<EOF > db.php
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
            echo -e "<?php\n\$pdo = new PDO('sqlite:db.sqlite3');\n?>" > db.php
        elif [[ "$dbType" == "PostgreSQL" ]]; then
            cat <<EOF > db.php
<?php
\$host = 'localhost';
\$db   = 'nom_de_la_base';
\$user = 'postgres';
\$pass = '';
\$dsn = "pgsql:host=\$host;dbname=\$db";
try { \$pdo = new PDO(\$dsn, \$user, \$pass); } catch (PDOException \$e) { echo "Erreur : " . \$e->getMessage(); }
?>
EOF
        fi
    fi

    # index.php
    cat <<EOF > index.php
<?php
\$title = "Bienvenue dans le projet $projectName";
EOF
    [[ "$useDB" =~ [oO] ]] && echo "include 'db.php';" >> index.php
    cat <<'EOF' >> index.php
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

# -------------------------------
# .gitignore
# -------------------------------
cat <<EOF > .gitignore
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

# -------------------------------
# Git init + commit initial
# -------------------------------
git init
git add .
git commit -m "add: debut du projet $projectName"
echo "Commit initial effectué : add: debut du projet $projectName"

# -------------------------------
# Affichage arborescence
# -------------------------------
if command -v tree &> /dev/null; then
    tree .
else
    find .
fi

echo "Le projet '$projectName' a été créé avec succès !"
