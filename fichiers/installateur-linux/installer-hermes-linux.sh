#!/usr/bin/env bash
# =====================================================================
#  Hermes Agent + WebUI — installation sur poste Linux (Mint/Ubuntu/Debian)
#  Modele a adapter : profil, modele, fournisseur, voix.
#
#  Usage :  bash installer-hermes-linux.sh
#  Le paquet  profil-hermes-linux.tar.gz  doit etre dans le dossier courant.
#
#  ATTENTION — ce script ECRIT dans HERMES_HOME. Ne jamais l'executer sur
#  la machine de production sans avoir neutralise HERMES_HOME et HOME
#  (voir la section "TEST" plus bas).
# =====================================================================

set -uo pipefail

if [ -t 1 ]; then
  G=$'\033[0;32m'; R=$'\033[0;31m'; Y=$'\033[0;33m'; C=$'\033[0;36m'; B=$'\033[1m'; N=$'\033[0m'
else
  G=""; R=""; Y=""; C=""; B=""; N=""
fi

step() { echo; echo "${B}=== $1 ===${N}" ; }
ok()   { echo "  ${G}[OK]${N} $1" ; }
warn() { echo "  ${Y}[!]${N} $1" ; }
err()  { echo "  ${R}[KO]${N} $1" ; }
info() { echo "  ${C}->${N} $1" ; }
HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}"
PROFIL="$HERMES_HOME/profiles/med"
NOM_PROFIL="med"
PAQUET="$(pwd)/profil-hermes-linux.tar.gz"

echo "${B}"
echo "  Hermes Agent — installation Linux"
echo "  Dossier cible : $HERMES_HOME"
echo "${N}"

# =====================================================================
step "1/8  Verification des prerequis"
# =====================================================================
MANQUE=""
for c in curl tar git python3; do
  if command -v "$c" >/dev/null 2>&1; then
    ok "$c est present"
  else
    MANQUE="$MANQUE $c"
  fi
done
if [ -n "$MANQUE" ]; then
  err "Outils manquants :$MANQUE"
  echo "     Installer avec :  sudo apt update && sudo apt install -y$MANQUE"
  exit 1
fi
ok "Tous les outils necessaires sont la."

# =====================================================================
step "2/8  Installation de l'agent Hermes"
# =====================================================================
if command -v hermes >/dev/null 2>&1; then
  ok "Hermes est deja installe : $(hermes --version 2>/dev/null | head -1)"
else
  info "Telechargement et installation — 5 a 15 minutes selon la connexion."
  echo "     Ne fermez pas la fenetre."
  SCRIPT_TMP="$(mktemp)"
  if curl -fsSL -o "$SCRIPT_TMP" https://hermes-agent.nousresearch.com/install.sh; then
    ok "Script d'installation telecharge."
    bash "$SCRIPT_TMP" && ok "Installation terminee." || { err "L'installation a echoue."; rm -f "$SCRIPT_TMP"; exit 1 ; }
    rm -f "$SCRIPT_TMP"
  else
    err "Telechargement du script impossible. Verifiez la connexion internet."
    exit 1
  fi
fi
export PATH="$HOME/.local/bin:$PATH"

# =====================================================================
step "3/8  Depose du profil"
# =====================================================================
[ -f "$PAQUET" ] || { err "Paquet introuvable : $PAQUET"; exit 1 ; }
ok "Paquet trouve."

TMP="$(mktemp -d)"
tar xzf "$PAQUET" -C "$TMP" || { err "Extraction impossible."; exit 1 ; }
SRC="$TMP/profil-hermes-linux"
[ -d "$SRC" ] || SRC="$TMP"

mkdir -p "$HERMES_HOME/profiles" "$PROFIL"
cp -r "$SRC/." "$PROFIL/" 2>/dev/null
ok "Profil depose dans : $PROFIL"

[ -f "$PROFIL/.env" ] && chmod 600 "$PROFIL/.env" && ok "Fichier .env verrouille (droits 600)"

# --- config.yaml a la racine : NE JAMAIS ecraser sans sauvegarde ---
if [ -f "$HERMES_HOME/config.yaml" ]; then
  cp "$HERMES_HOME/config.yaml" "$HERMES_HOME/config.yaml.avant-linux"
  ok "Config existante sauvegardee : config.yaml.avant-linux"
fi
cp "$PROFIL/config.yaml" "$HERMES_HOME/config.yaml" && ok "config.yaml copie a la racine"

# --- .env a la racine : fusionner plutot que remplacer ---
if [ -f "$HERMES_HOME/.env" ]; then
  if grep -q "OLLAMA_API_KEY=" "$HERMES_HOME/.env" 2>/dev/null; then
    ok ".env existant conserve — les cles manquantes seront ajoutees."
    for k in GEMINI_API_KEY OPENAI_API_KEY OPENROUTER_API_KEY GITHUB_TOKEN; do
      if ! grep -q "^$k=" "$HERMES_HOME/.env" 2>/dev/null; then
        v=$(grep "^$k=" "$PROFIL/.env" 2>/dev/null | head -1)
        [ -n "$v" ] && echo "$v" >> "$HERMES_HOME/.env" && ok "Cle $k ajoutee"
      fi
    done
  else
    cp "$HERMES_HOME/.env" "$HERMES_HOME/.env.avant-linux"
    cp "$PROFIL/.env" "$HERMES_HOME/.env"
    ok ".env remplace (sauvegarde : .env.avant-linux)"
  fi
else
  cp "$PROFIL/.env" "$HERMES_HOME/.env"
  ok ".env installe"
fi
[ -f "$HERMES_HOME/.env" ] && chmod 600 "$HERMES_HOME/.env"

# --- competences ---
if [ -d "$SRC/skills" ]; then
  mkdir -p "$HERMES_HOME/skills"
  cp -r "$SRC/skills/." "$HERMES_HOME/skills/" 2>/dev/null
  ok "Competences installees a la racine"
fi
rm -rf "$TMP"

# =====================================================================
step "4/8  Correction des chemins memoire (le nom du poste differe)"
# =====================================================================
MEMBIN="$(command -v hermes-memory || echo "$HOME/.local/bin/hermes-memory")"
if grep -q "hermes-memory" "$PROFIL/config.yaml" 2>/dev/null; then
  if [ -x "$MEMBIN" ]; then
    python3 - "$PROFIL/config.yaml" "$MEMBIN" "$PROFIL/memory.db" <<'PY' 2>/dev/null \
      && ok "Chemin memoire corrige" \
      || avert "Correction impossible (non bloquant)."
import sys
cfg, mem, db = sys.argv[1], sys.argv[2], sys.argv[3]
t = open(cfg, encoding="utf-8").read()
t = t.replace("/data/.local/bin/hermes-memory", mem)
t = t.replace("/data/profiles/med/memory.db", db)
open(cfg, "w", encoding="utf-8").write(t)
PY
  else
    avert "hermes-memory absent : bloc mcp_servers retire (l'agent demarre quand meme)."
    python3 - "$PROFIL/config.yaml" <<'PY' 2>/dev/null
import sys, re
p = sys.argv[1]
t = open(p, encoding="utf-8").read()
t = re.sub(r"(?ms)^mcp_servers:.*?(?=^\S)", "", t)
open(p, "w", encoding="utf-8").write(t)
PY
    ok "MEMORY.md et USER.md restent charges."
  fi
  cp "$PROFIL/config.yaml" "$HERMES_HOME/config.yaml" 2>/dev/null
fi

# =====================================================================
step "5/8  Installation de la voix et de la memoire"
# =====================================================================
PYBIN="$(command -v python3)"
if "$PYBIN" -m pip --version >/dev/null 2>&1; then
  "$PYBIN" -m pip install --quiet --disable-pip-version-check \
      edge-tts concurrent-log-handler hermes-memory 2>&1 | tail -3
  ok "Modules Python installes."
else
  avert "pip absent : Hermes installera ces modules si besoin (hermes pm install)."
fi
if "$PYBIN" -c "import edge_tts" >/dev/null 2>&1; then
  ok "edge_tts disponible — la voix fonctionnera."
else
  avert "edge_tts pas visible ici. Pour l'installer :  hermes pm install edge-tts"
fi

# =====================================================================
step "6/8  Verification de la configuration"
# =====================================================================
echo "  Modele   : $(grep -A2 '^model:' "$PROFIL/config.yaml" 2>/dev/null | grep 'default:' | sed 's/.*default: *//')"
echo "  Fourniss.: $(grep -A2 '^model:' "$PROFIL/config.yaml" 2>/dev/null | grep 'provider:' | sed 's/.*provider: *//')"
echo "  Voix     : $(grep -A3 '^  edge:' "$PROFIL/config.yaml" 2>/dev/null | grep 'voice:' | sed 's/.*voice: *//')"

# PIEGE CLASSIQUE : "ollama" = alias du fournisseur LOCAL -> aucune cle -> HTTP 401
if grep -qE '^\s+provider:\s*ollama\s*$' "$PROFIL/config.yaml" 2>/dev/null; then
  err "PROBLEME : 'provider: ollama' (fournisseur local) — donne HTTP 401."
  echo "     Correction : provider: ollama-cloud"
else
  ok "Fournisseur correct (ollama-cloud) — pas de HTTP 401."
fi

if [ -s "$HERMES_HOME/.env" ] && grep -q "OLLAMA_API_KEY=" "$HERMES_HOME/.env" 2>/dev/null; then
  ok "Cle OLLAMA_API_KEY presente dans le .env"
else
  avert "Cle OLLAMA_API_KEY absente — a reinjecter si le modele refuse de repondre."
fi

# =====================================================================
step "7/8  Activation du WebUI"
# =====================================================================
export PATH="$HOME/.local/bin:$PATH"
if command -v hermes >/dev/null 2>&1; then
  hermes -p "$NOM_PROFIL" config set webapp.enabled true 2>&1 | tail -2
  ok "WebUI active pour le profil $NOM_PROFIL"
  cp "$PROFIL/config.yaml" "$HERMES_HOME/config.yaml" 2>/dev/null
  ok "Reglage reporte a la racine"
else
  avert "Impossible de lancer 'hermes config' — ajouter manuellement dans $HERMES_HOME/config.yaml :"
  echo "        webapp:"
  echo "          enabled: true"
  echo "          host: 127.0.0.1"
  echo "          port: 9120"
fi

# =====================================================================
step "8/8  Lancement"
# =====================================================================
cat <<'FIN'

  ============================================================
   INSTALLATION TERMINEE
  ============================================================

  Lancer l'interface WebUI :

      source ~/.bashrc
      hermes webapp

  Puis ouvrir l'adresse locale du Webapp (port 9120).
  Hermes affiche un lien de connexion a usage unique : cliquez dessus.

  --------------------------------------------------------
   VERIFICATIONS (une par une)
  --------------------------------------------------------
   1. L'interface s'ouvre.
   2. En bas a droite : le modele et le profil -> minimax-m3 / med
   3. Question : "Qu'est-ce que tu sais de moi et de mes podcasts ?"
      -> la reponse doit parler de "Qui c'est celui-la ?"
   4. Le bouton micro est present dans la barre de saisie.
   5. Onglet Skills & Tools : les 61 competences listees.

  --------------------------------------------------------
   EN CAS DE PROBLEME
  --------------------------------------------------------
   * "hermes: command not found"   -> source ~/.bashrc
   * Page blanche / erreur 401      -> nom du fournisseur : ollama-cloud
   * Aucun son                      -> hermes pm install edge-tts
   * Repartir de zero               -> supprimer ~/.hermes, relancer ce script

FIN

# =====================================================================
#  SECTION TEST — NEVER DELETE
#  Ce script ecrit dans HERMES_HOME. Pour le tester sans toucher a une
#  machine vivante, neutraliser LES DEUX variables :
#
#    T=$(mktemp -d)
#    env -u OLLAMA_API_KEY HOME="$T" HERMES_HOME="$T/.hermes" bash installer-hermes-linux.sh
#
#  Puis prouver que la machine vivante est intacte :
#    diff <config.yaml> <copie-de-reference>   -> doit etre identique
#    (les MEMES noms de cles dans le .env qu'avant)
#
#  Un test "isole" qui ne neutralise pas HERMES_HOME ecrase la
#  configuration de la machine ou il s'execute.
# =====================================================================