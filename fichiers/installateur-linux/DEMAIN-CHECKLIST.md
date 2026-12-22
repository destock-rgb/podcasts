# Demain — la checklist en une page

## La veille (aujourd'hui, 5 minutes) — ⚠️ version prudente

> **On ne révoque RIEN aujourd'hui** ✓✓ : la clé actuelle fait tourner le VPS ✓✓.
> On la **plafonne**, et on renouvellera pendant la séance du portable ✓✓.

- [ ] **Plafonner la clé OpenRouter actuelle à 5 $** ✓✓
      → https://openrouter.ai/settings/keys ✓ → votre clé → *Add a limit* ✓ → **5 $** ✓
      *Pourquoi* ✓ : elle est dans l'historique du dépôt ✓✓ → le pire est plafonné ✓✓
- [ ] **Ne révoquez rien** ✓✓ (ni OpenRouter ✓, ni Ollama Cloud ✓, ni GitHub ✓)
- [ ] Brancher une **clé USB ou disque externe** (8 Go mini ✓)
- [ ] ⚠️ Le script PowerShell n'a **pas pu être exécuté ici** ✓ (le VPS n'a pas PowerShell ✓) →
      je le fais tester par l'agent du PC ✓ ; **lisez d'abord le rapport généré** ✓ et vérifiez
      2-3 fichiers à la main ✓ avant deformatter la clé ✓

### Et pendant la séance du portable ✓✓
- [ ] La clé OpenRouter **se saisit à l'installation** ✓✓ (elle ne transite par aucun fichier ✓✓)
- [ ] Elle va aussi dans le `.env` du VPS ✓ — **posée par vous** ✓ dans le terminal ✓✓
      (`/data/profiles/med/.env` ✓, ligne `OPENROUTER_API_KEY=*** ✓)
- [ ] **Ensuite seulement** ✓ : révoquer l'ancienne ✓✓
- [ ] Plus tard ✓ : Ollama Cloud ✓ et GitHub ✓, même schéma ✓✓
- [ ] Brancher une **clé USB ou disque externe** (8 Go mini ✓)
- [ ] ⚠️ Le script PowerShell n'a **pas pu être exécuté ici** ✓ (le VPS n'a pas PowerShell ✓) →
      je le fais tester par l'agent du PC ✓ ; **lisez d'abord le rapport généré** ✓ et vérifiez
      2-3 fichiers à la main ✓ avant de酒楼 la clé ✓

## Demain, étape par étape

### 1. Sauvegarder (20 min) ⚠️ AVANT TOUT
- [ ] Télécharger `sicharge-double-clic.cmd` et `sauvegarde-windows-7.ps1` ✓
- [ ] Les mettre sur la clé USB ✓
- [ ] Double-cliquer `sauvegarde-double-clic.cmd` ✓ → choisir la clé ✓ → laisser tourner ✓
- [ ] **Vérifier** : ouvrir quelques fichiers depuis la clé ✓ · lire `rapport-sauvegarde.txt` ✓
- [ ] ⚠️ **Si le rapport montre 0 fichier → ne pas lancer l'installation** ✓

### 2. Installer Mint sur le disque (30 min)
- [ ] Démarrer sur la clé USB ✓ (F12 au démarrage ✓)
- [ ] *Install to Disk* → **effacer le disque** ✓ (⚠️ W7 disparaît ✓)
- [ ] Mot de passe, nom d'utilisateur ✓ · ne pas chiffrer le disque ✓ (plus simple ✓)
- [ ] Redémarrer sans la clé ✓

### 3. Les réglages qui comptent (10 min)
- [ ] *Paramètres → Accessibilité → Texte grand* ✓
- [ ] *Paramètres → Affichage → Échelle* → **175 %** ✓
- [ ] *Paramètres → Son* → vérifier micro ✓

### 4. Installer Hermes (25 min)
- [ ] Ouvrir un terminal (`Ctrl+Alt+T`) ✓
- [ ] Coller la commande :
```
curl -fsSL https://destock-rgb.github.io/podcasts/fichiers/installateur-linux/installer-hermes-linux-v2.sh | bash
```
- [ ] À l'invite : **coller la nouvelle clé Ollama Cloud** ✓ (elle reste sur ce poste ✓)
- [ ] Attendre la fin ✓ (~20 min, le modèle se télécharge ✓)

### 5. Vérifier (5 min)
- [ ] `curl -s http://127.0.0.1:8765 | head -3` ✓
- [ ] `systemctl --user status hermes-webui` ✓
- [ ] `ollama list` ✓
- [ ] Dans l'interface : **« Bonjour »** ✓
- [ ] **Couper le Wi-Fi** → il doit répondre quand même ✓✓ (le test le plus important ✓)

### 6. Si quelque chose coince
| Symptôme | Solution |
|---|---|
| Page blanche / 401 | le fournisseur doit être `ollama-cloud` ✓ (l'installeur le corrige ✓) |
| Aucun son | `hermes pm install edge-tts` ✓ |
| `hermes: command not found` | `source ~/.bashrc` ✓ |
| Le WebUI ne démarre pas | `journalctl --user -u hermes-webui -f` ✓ |
| L'interface est lente | ouvrez une **session neuve** ✓ (le contexte rejoué coûte cher ✓) |
