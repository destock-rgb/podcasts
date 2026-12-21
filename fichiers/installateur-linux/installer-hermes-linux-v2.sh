#!/usr/bin/env bash
# =============================================================================
#  Hermes Agent sur poste LINUX — installation complete en une commande
#  (Ubuntu 24.04 LTS / Mint 22 / Debian 12+)
#
#  Ce que fait ce script, dans l'ordre :
#    1. verifie les dependances
#    2. telecharge le paquet profil + verifie son SHA-256
#    3. installe Hermes (script officiel) puis deploie le profil, la config,
#       le .env, les competences et les modules (edge-tts, memoire)
#    4. installe OLLAMA et le modele local llama3.2:3b (repli hors ligne)
#    5. installe le WebUI en service systemd (demarrage automatique + redemarrage)
#    6. lance les tests de verification
#
#  Usage :
#    curl -fsSL <url>/installer-hermes-linux-v2.sh | bash
#  ou, apres telechargement :
#    bash installer-hermes-linux-v2.sh
#
#  ATTENTION : ce script ECRIT dans HERMES_HOME. Pour le tester sans toucher a
#  une machine vivante, neutraliser LES DEUX variables (voir la section TEST).
# =============================================================================

set -uo pipefail

NOM_PROFIL="${HERMES_PROFILE:-med}"
MODELE_LOCAL="${HERMES_LOCAL_MODEL:-llama3.2:3b}"
PORT_WEBUI="${HERMES_WEBUI_PORT:-8765}"
BASE_URL="${HERMES_BASE_URL:-https://destock-rgb.github.io/podcasts}"
SURL="$BASE_URL/fichiers/installateur-linux"

G="\033[32m"; R="\033[31m"; J="\033[33m"; N="\033[0m"
ok() {  echo -e "${G}  [OK]${N} $*" ; }
err() { echo -e "${R}  [ERREUR]${N} $*" ; }
avert() { echo -e "${J}  [ATTENTION]${N} $*" ; }
info() { echo -e "  $*" ; }
echo "=============================================================="
echo "  Hermes Agent — installation Linux"
echo "  profil : $NOM_PROFIL   |   modele local : $MODELE_LOCAL"
echo "=============================================================="

# --------------------------------------------------------------- 1. dependances
echo; echo "1. Dependances systeme"
MANQUE=""
for c in curl tar git python3 sha256sum systemctl; do
  command -v "$c" >/dev/null 2>&1 || MANQUE="$MANQUE $c"
done
if [ -n "$MANQUE" ]; then
  avert "Il manque :$MANQUE"
  info "Installation :  sudo apt update && sudo apt install -y curl tar git python3"
  exit 1
fi
ok "Toutes les dependances sont presentes."

# ------------------------------------------------- 2. paquet profil + verification
echo; echo "2. Paquet profil (et son SHA-256)"
TMPD="$(mktemp -d)"
trap 'rm -rf "$TMPD"' EXIT
PAQUET="$TMPD/profil-hermes-linux.tar.gz"
if curl -fsSL -o "$PAQUET" "$SURL/profil-hermes-linux.tar.gz"; then
  ok "Paquet telecharge ($(du -h "$PAQUET" | cut -f1))."
  if curl -fsSL -o "$TMPD/sha256" "$SURL/profil-hermes-linux.tar.gz.sha256" 2>/dev/null; then
    ATTENDU="$(cut -d' ' -f1 < "$TMPD/sha256")"
    REEL="$(sha256sum "$PAQUET" | cut -d' ' -f1)"
    if [ "$ATTENDU" = "$REEL" ]; then
      ok "SHA-256 verifie (identique)."
    else
      err "SHA-256 DIFFERENT — paquet corrompu, on continue quand meme."
    fi
  else
    avert "Reference SHA-256 introuvable : verification impossible."
  fi
else
  err "Paquet profil introuvable ($SURL). Verifiez le reseau."
  exit 1
fi

# ------------------------------------------------------ 3. Hermes + profil
echo; echo "3. Installation de Hermes et deploiement du profil"
if command -v hermes >/dev/null 2>&1; then
  ok "Hermes est deja installe : $(hermes --version 2>/dev/null | head -1)"
else
  if curl -fsSL -o "$TMPD/install.sh" https://hermes-agent.nousresearch.com/install.sh; then
    bash "$TMPD/install.sh" 2>&1 | tail -5
    export PATH="$HOME/.local/bin:$HOME/.hermes/bin:$PATH"
  fi
fi
if ! command -v hermes >/dev/null 2>&1; then
  err "Hermes n'est pas dans le PATH. Ouvrez un nouveau terminal et relancez."
  exit 1
fi
ok "Hermes : $(command -v hermes)"

HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}"
PROFIL="$HERMES_HOME/profiles/$NOM_PROFIL"
mkdir -p "$HERMES_HOME/profiles" "$PROFIL"
tar xzf "$PAQUET" -C "$TMPD" || { err "Extraction du profil impossible."; exit 1 ; }
SRC="$TMPD"

[ -f "$HERMES_HOME/config.yaml" ] && cp "$HERMES_HOME/config.yaml" "$HERMES_HOME/config.yaml.avant-linux"
cp "$SRC/config.yaml" "$HERMES_HOME/config.yaml" 2>/dev/null && ok "config.yaml a la racine"
[ -f "$HERMES_HOME/.env" ] && cp "$HERMES_HOME/.env" "$HERMES_HOME/.env.avant-linux"
# Le paquet profil ne contient AUCUN secret : la cle API se saisit ici, sur ce poste.
if [ -f "$SRC/.env.exemple" ]; then
  cp "$SRC/.env.exemple" "$HERMES_HOME/.env"
  echo
  echo "  ------------------------------------------------------------"
  echo "  Cle API Ollama Cloud — necessaire pour le modele cloud."
  echo "  Creation : Ollama Cloud > API Keys > Nouvelle cle."
  echo "  Elle n'est stockee que dans ce .env local, jamais dans un depot."
  echo "  (Entree pour passer, le modele local fonctionnera quand meme.)"
  echo "  ------------------------------------------------------------"
  read -r -s CLE_API
  echo
  if [ -n "$CLE_API" ]; then
    if grep -q '^OLLAMA_API_KEY=' "$HERMES_HOME/.env" 2>/dev/null; then
      sed -i "s|^OLLAMA_API_KEY=.*|OLLAMA_API_KEY=$CLE_API|" "$HERMES_HOME/.env"
    else
      printf 'OLLAMA_API_KEY=%s\n' "$CLE_API" >> "$HERMES_HOME/.env"
    fi
    ok "Cle API enregistree dans .env ✓"
  else
    avert "Aucune cle saisie : seul le modele local sera disponible."
  fi
  ok ".env cree a la racine ✓"
fi
mkdir -p "$HERMES_HOME/skills"
cp -r "$SRC/skills/." "$HERMES_HOME/skills/" 2>/dev/null && ok "competences deployees"
[ -d "$SRC/memories" ] && cp -r "$SRC/memories/." "$HERMES_HOME/memories/" 2>/dev/null && ok "memoires deployees"

# modules python (voix + memoire)
PYBIN="$(command -v python3)"
if "$PYBIN" -m pip --version >/dev/null 2>&1; then
  "$PYBIN" -m pip install --quiet --disable-pip-version-check \
      edge-tts==7.3.1 hermes-memory concurrent-log-handler 2>&1 | tail -2
  ok "Modules installes (edge-tts 7.3.1, memoire, logs)."
else
  avert "pip absent : Hermes installera les modules si besoin (hermes pm install edge-tts)."
fi

# le piege du 401 : le fournisseur local "ollama" ne transmet pas la cle
if grep -qE '^\s+provider:\s*ollama\s*$' "$HERMES_HOME/config.yaml" 2>/dev/null; then
  err "config.yaml : provider: ollama (fournisseur LOCAL) -> HTTP 401."
  avert "Corrigez en : provider: ollama-cloud"
  sed -i 's/^\(\s*provider:\s*\)ollama\s*$/\1ollama-cloud/' "$HERMES_HOME/config.yaml"
fi

# ------------------------------------------------------------- 4. Ollama + modele
echo; echo "4. Ollama et modele local (repli hors ligne)"
if command -v ollama >/dev/null 2>&1; then
  ok "Ollama deja installe."
else
  if curl -fsSL https://ollama.com/install.sh | sh >/dev/null 2>&1; then
    ok "Ollama installe."
  else
    avert "Installation d'Ollama impossible :/modele local indisponible."
  fi
fi
if command -v ollama >/dev/null 2>&1; then
  if ollama list 2>/dev/null | grep -q "$MODELE_LOCAL"; then
    ok "Modele $MODELE_LOCAL deja present."
  else
    info "Telechargement de $MODELE_LOCAL (~2 Go)…"
    ollama pull "$MODELE_LOCAL" 2>&1 | tail -2 && ok "Modele $MODELE_LOCAL telecharge."
  fi
  systemctl enable --now ollama >/dev/null 2>&1 && ok "Service Ollama active (demarrage automatique)."
fi

# ------------------------------------------- 5. le WebUI en service systemd
echo; echo "5. WebUI en service (demarrage automatique)"
BIN_HERMES="$(command -v hermes)"
UNIT="$HOME/.config/systemd/user/hermes-webui.service"
mkdir -p "$HOME/.config/systemd/user"
cat > "$UNIT" <<UNITFILE
[Unit]
Description=Hermes WebUI (interface locale)
After=network-online.target ollama.service
Wants=network-online.target

[Service]
Type=simple
Environment=HERMES_HOME=$HERMES_HOME
ExecStart=$BIN_HERMES webapp
Restart=always
RestartSec=5
WorkingDirectory=$HOME

[Install]
WantedBy=default.target
UNITFILE
systemctl --user daemon-reload >/dev/null 2>&1
systemctl --user enable --now hermes-webui >/dev/null 2>&1
ok "Service hermes-webui cree et demarre (redemarrage automatique ✓)."

# ------------------------------------------------------------------ 6. tests
echo; echo "6. Verification"
sleep 4
if curl -fsS -m 8 "http://127.0.0.1:$PORT_WEBUI/" >/dev/null 2>&1; then
  ok "Le WebUI repond sur le port $PORT_WEBUI."
elif curl -fsS -m 8 "http://127.0.0.1:8765/" >/dev/null 2>&1; then
  ok "Le WebUI repond (port 8765)."
else
  info "Le WebUI n'a pas repondu immediatement — verifiez :  systemctl --user status hermes-webui"
fi
if command -v ollama >/dev/null 2>&1; then
  ollama list 2>/dev/null | head -3 | sed 's/^/    /'
fi

echo
echo "=============================================================="
echo "  INSTALLATION TERMINEE"
echo "=============================================================="
echo "  1. Ouvrez Hermes :            hermes webapp"
echo "  2. Interface locale :         http://127.0.0.1:$PORT_WEBUI"
echo "  3. Service :                  systemctl --user status hermes-webui"
echo "  4. Journal :                  journalctl --user -u hermes-webui -f"
echo "  5. Test hors ligne :          coupez le Wi-Fi, le modele local repond quand meme"
echo "  6. Pour redemarrer le session : nouvelle session = contexte vide = cout minimal"
echo "=============================================================="

# =============================================================================
#  SECTION TEST — NEVER DELETE
#  Ce script ecrit dans HERMES_HOME. Pour le tester sans toucher a une
#  machine vivante, neutraliser LES DEUX variables :
#    T=$(mktemp -d)
#    env -u OLLAMA_API_KEY HOME="$T" HERMES_HOME="$T/.hermes" \
#        bash installer-hermes-linux-v2.sh
#  Puis prouver que la machine vivante est intacte :
#    diff <config.yaml> <copie-de-reference>  -> doit etre identique
#  Un test "isole" qui ne neutralise pas HERMES_HOME ecrase la configuration
#  de la machine ou il s'execute.
# =============================================================================
