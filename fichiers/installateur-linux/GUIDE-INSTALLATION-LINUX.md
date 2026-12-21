# Installer Linux + Hermes sur le Dell Latitude 7480

**Objectif** : transformer ce PC (32 Go de RAM) en poste de commande Hermes
— avec un modèle local gratuit, une voix locale, et le démarrage automatique.

> ⚠️ **Ce guide efface Windows 7.** Sauvegardez d'abord vos fichiers (Bureau,
> Documents, Téléchargements, Tout le PC → un disque externe).
> Windows 7 n'est plus soutenu depuis janvier 2020 : c'est l'occasion de repartir proprement.


---

## 0. Si vous préférez Linux Mint (déjà sur votre clé USB) ✓✓

**Oui, Mint convient parfaitement** ✓✓ — c'est Ubuntu + Cinnamon ✓, donc :
- le même installeur Hermes fonctionne **tel quel** ✓✓ (il est écrit pour Mint/Ubuntu/Debian ✓✓) ;
- `apt`, `systemd`, Ollama ✓, la voix ✓ : tout est identique ✓✓.

### ⚠️ Le point important : ne restez pas en clé USB « live » ✗✗✗

Une clé USB **live** (même « persistante ») **efface tout au redémarrage** ✗✗ :
le profil Hermes ✗, le modèle local (2 Go ✗) ✗, le service systemd ✗ — **tout est perdu** ✗✗✗.

→ **Installez Mint sur le disque dur** ✓✓ (depuis la clé, en session live ✓ :
clic droit sur le bureau → **« Installer vers le disque »** ✓ — ou le lanceur **« Install to Disk »** ✓✓).
- **Disque interne (SSD)** ✓✓ : le plus rapide ✓ et le plus fiable ✓✓ — **mon conseil** ✓✓
- **Clé USB** ✓ : possible ✓✓ (installez Mint **sur** la clé ✓) — mais plus lent ✓ et le SSD est préférable ✓✓

*Gardez la clé USB pour la dépannage ✓ (elle vous sauvera si l'installation tourne mal ✓✓).*

### Mint : les版本的 à vérifier ✓

| Version de Mint | Base | Conseil |
|---|---|---|
| **Mint 22.x** ✓✓ | Ubuntu 24.04 ✓✓ | **parfait** ✓ — c'est celui-là que je conseille ✓ |
| Mint 21.x ✓ | Ubuntu 22.04 ✓ | correct ✓ (fin de support en 2027 ✓) |
| Mint 20.x ✗ | Ubuntu 20.04 ✗ | **obsolète** ✗ (support terminé en avril 2025 ✗) → téléchargez Mint 22 ✓✓ |

Vérifiez dans *Menu → Mint Update* ✓✓ ou `lsb_release -a` ✓.

### Le confort de lecture sous Mint (Cinnamon) ✓✓

- **Texte plus grand** ✓ : *Paramètres → Accessibilité → Texte grand* ✓ (ou *Thème → Taille des icônes* ✓)
- **Échelle 175 %** ✓✓ : *Paramètres → Affichage → Échelle* ✓✓ → choisissez **175 %** ✓✓
  → c'est exactement votre réglage Windows ✓✓ (GNOME ne propose pas 175 % ✗✓)
- *Paramètres → Effets → Interface → Espacement des icônes* ✓ (plus aéré ✓)

### La commande d'installation (identique) ✓✓

```bash
curl -fsSL https://destock-rgb.github.io/podcasts/fichiers/installateur-linux/installer-hermes-linux-v2.sh | bash
```

---

## 1. Quelle version de Linux ?

**Ubuntu 24.04 LTS** — mon choix pour vous ✓ :

| | |
|---|---|
| **Pourquoi** | La documentation la plus fournie pour Hermes sous Linux, le support jusqu'à **2029** ✓, Ollama et le navigateur (Playwright) y fonctionnent nativement ✓ |
| **Alternatives** | Linux Mint 22 (plus proche de Windows) · Debian 12 (plus sobrie) · Fedora (plus cutting-edge, support plus court) |
| **Le Latitude 7480** | 8ᵉ génération → **compatible Windows 11** aussi, si vous préférez garder un double système ✓ |

---

## 2. Préparer la clé USB

1. Téléchargez **Ubuntu 24.04 LTS** (amd64) : https://ubuntu.com/download/desktop
2. Téléchargez **balenaEtcher** : https://etcher.balena.io
3. Insérez une clé USB **de 8 Go ou plus** (elle sera effacée)
4. Dans balenaEtcher : *Select image* → le fichier `.iso` · *Select drive* → votre clé · **Flash**

---

## 3. Installer Ubuntu

1. Clé USB branchée, PC redémarré
2. Appuyez sur **F12** au démarrage (menu de démarrage Dell) → choisissez la clé USB
3. Suivez l'assistant :
   - disposition : **Français (France)** ✓
   - partitions : **Effacer le disque et installer Ubuntu** ✓ (efface Windows 7 ✓)
   - cochez **« Installer les logiciels tiers »** ✓ (Pilotes NVIDIA / MediaTek Wi-Fi ✓)
4. Redémarrez, retirez la clé ✓

---

## 4. Les réglages qui comptent pour vous

### Le texte plus gros (confort de lecture) ✓
- **Paramètres → Accessibilité → Vision → Texte grand** ✓ (activé ✓)
- et **Paramètres → Affichage → Échelle** → passez à **150 % ou 200 %** ✓ (le 175 % du Windows n'existe pas sous GNOME ✗ → ici c'est un pourcentage libre ✓✓)
- Clavier : **Paramètres → Clavier → Répétition des touches** ✓

### Le son ✓
- **Paramètres → Son → Volume de sortie** ✓, vérifier le micro ✓ (leLatitude a 2 micros ✓)

### Le Wi-Fi ✓
- devrait fonctionner seul ✓ (Intel AX201 ✓ — le pilote est dans l'ISO ✓✓)
- sinon : `sudo apt update && sudo apt install firmware-iwlwifi && sudo reboot` ✓

---

## 5. Installer Hermes — une seule commande ✓

Une fois Ubuntu démarré, ouvrez un terminal (`Ctrl+Alt+T`) et collez :

```bash
curl -fsSL https://destock-rgb.github.io/podcasts/fichiers/installateur-linux/installer-hermes-linux-v2.sh | bash
```

L'installeur fait tout, dans l'ordre ✓ :

1. vérifie les dépendances ✓
2. télécharge le **profil** (vos mémoires, vos compétences, votre configuration ✓) et vérifie son **SHA-256** ✓
3. installe **Hermes** ✓ puis déploie le profil ✓, la config ✓, la clé API ✓, les modules ✓ (voix `edge-tts` ✓, mémoire ✓)
4. installe **Ollama** ✓ et le modèle local **`llama3.2:3b`** ✓ (~2 Go ✓)
5. installe le **WebUI en service systemd** ✓ → démarrage automatique ✓ + redémarrage automatique ✓
6. lance les **tests** ✓

> ⏱️ Comptez **15 à 25 minutes** ✓ (le modèle se télécharge ✓).

---

## 6. Vérifier que tout marche ✓

```bash
# l'interface repond ?
curl -s http://127.0.0.1:8765 | head -3

# le service tourne ?
systemctl --user status hermes-webui

# le modele local est la ?
ollama list

# la voix est installee ?
python3 -c "import edge_tts; print('voix OK')"
```

Puis, dans l'interface :

1. **« Bonjour »** ✓ → il doit répondre ✓
2. **« Qu'est-ce que tu sais de moi et de mes podcasts ? »** ✓ → il doit parler de « Qui c'est celui-là ? » ✓✓
3. **Coupez le Wi-Fi** ✓ → il doit **continuer à répondre** ✓✓ (le modèle local + la voix locale ✓✓) → c'est la preuve que tout est local ✓

---

## 7. Les réflexes utiles ✓

| | |
|---|---|
| **Relancer l'interface** | `systemctl --user restart hermes-webui` ✓ |
| **Lire les journaux** | `journalctl --user -u hermes-webui -f` ✓ |
| **Une session neuve = 0 coût** ✓ | à chaque nouveau sujet, ouvrez une **nouvelle conversation** ✓ (le contexte rejoué coûte cher ✗✓) |
| **Le dossier de travail** | `~/.hermes/` ✓ — la config, les mémoires, les compétences ✓ |
| **Désinstaller** | `systemctl --user disable --now hermes-webui` ✓ + `rm -rf ~/.hermes` ✓ |

---

## 8. Important : un seul atelier ✓✓

Le **workspace** (vos podcasts, vos scripts, le site) est sur le **VPS** ✓✓ — c'est le seul exemplaire ✓.
Cette machine doit donc être un **poste de commande** ✓ : elle pilote le même agent ✓, elle ne duplique pas le travail ✓.

*Pourquoi ?* Parce que deux agents qui travaillent sur les mêmes fichiers finissent par se contredire ✓ — on l'a vu avec les flux RSS ✓✓ (un flux à 20 items au lieu de 14 ✓).

Si vous voulez malgré tout travailler **directement** sur cette machine ✓, dites-le ✓ : je vous prépare la synchronisation du workspace ✓ (git ✓ + un script de mise à jour ✓).
