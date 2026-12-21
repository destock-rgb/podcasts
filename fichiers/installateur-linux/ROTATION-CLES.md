# Rotation des clés — à faire avant l'installation de Linux

## Pourquoi ? ⚠️
Le paquet profil publié sur le site **contenait les clés API** (il était destiné à l'usage
interne, mais le site est **public**). Ces clés ont donc pu être lues par quiconque.
Un paquet **propre** est désormais publié (zéro secret ✓) et l'installeur demande la clé
**sur le poste** ✓ — mais **les anciennes clés restent dans l'historique du dépôt** ✓.
**Seule la rotation les neutralise** ✓.

## Les 5 clés concernées

| Clé | Où elle sert | Action |
|---|---|---|
| `OLLAMA_API_KEY` | le modèle cloud principal | **créer une nouvelle + révoquer l'ancienne** ✓ |
| `OPENROUTER_API_KEY` | le modèle par défaut actuel (ling) | **créer une nouvelle + révoquer l'ancienne** ✓ |
| `GITHUB_TOKEN` | le push vers le dépôt du site | **créer un nouveau token + révoquer l'ancien** ✓ |
| `OPENAI_API_KEY` | peut-être inutilisé | **vérifier, puis supprimer** ✓ |
| `GEMINI_API_KEY` | peut-être inutilisé | **vérifier, puis supprimer** ✓ |

## Comment (5 minutes)

### 1. Ollama Cloud (obligatoire)
1. https://ollama.com/settings/keys → **Create new key** ✓
2. Copiez-la ✓ (elle ne s'affiche qu'une fois ✓)
3. **Révoquez** l'ancienne ✓ (la plus longue ✓)

### 2. OpenRouter (obligatoire)
1. https://openrouter.ai/settings/keys → **Create key** ✓
2. Copiez-la ✓ · révoquez l'ancienne ✓

### 3. GitHub
1. https://github.com/settings/tokens → **Fine-grained token** ✓
2. *Resource owner* : votre compte ✓ · *Repository access* : **Only select repositories** →
   `podcasts` ✓
3. *Permissions* : **Contents → Read and write** ✓
4. Générez ✓ · copiez ✓ · révoquez l'ancien ✓
5. Donnez-moi le nouveau : je mets à jour la remote du dépôt ✓ et le `.env` du VPS ✓

### 4. OpenAI et Gemini
Si vous ne les utilisez pas ailleurs ✓ : **supprimez-les** ✓ (un autre service peut les réutiliser ✓).

## Et ensuite

- **Pour le VPS** ✓ : envoyez-moi les deux nouvelles clés (OLLAMA + OPENROUTER) ici ✓ —
  cette conversation est privée ✓✓, elle ne part sur aucun site public ✓.
- **Pour le PC Linux** ✓ : l'installeur vous **demande la clé** ✓ (elle ne transite par aucun
  fichier partagé ✓✓ ni par le dépôt ✓).
