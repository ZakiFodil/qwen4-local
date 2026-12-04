# qwen4-local

Qwen4-35B-A3B en local, servi par [llama-swap](https://github.com/mostlygeek/llama-swap)
(une seule application qui charge le modèle à la demande et le libère après 5
minutes sans usage). API compatible OpenAI sur le port 8080.

## Matériel conseillé

- GPU NVIDIA 16 Go de VRAM ou plus (testé pour une RTX 5080).
- 32 Go de RAM : le modèle pèse ~19 Go, une partie vit en RAM.
- ~25 Go de disque libre.
- Pilote NVIDIA récent (570 ou plus).

## Installer

```bash
# 1. Docker + accès GPU (une seule fois)
#    Voir docs.nvidia.com : driver NVIDIA + nvidia-container-toolkit.

# 2. Récupérer et démarrer
git clone https://github.com/ZakiFodil/qwen4-local.git
cd qwen4-local
./download-model.sh          # télécharge le modèle (~19 Go, reprenable)
docker compose up -d --build # construit l'image et démarre (quelques minutes)
```

## Utiliser

Test rapide :

```bash
curl http://localhost:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model": "qwen4", "messages": [{"role": "user", "content": "Bonjour"}]}'
```

Dans n'importe quelle application compatible OpenAI :
URL `http://localhost:8080/v1`, clé API : n'importe quoi, modèle : `qwen4`.

L'interface web de llama-swap (état du modèle, logs) : `http://localhost:8080/ui/`.

## Ajuster

Tout se règle dans `config/llama-swap.yaml`, puis :

```bash
docker compose restart llama-swap
```

- `--n-cpu-moe 20` : nombre de couches placées en RAM. Erreur CUDA au
  chargement ? monter (24, 28). Tout tient et va vite ? descendre (16, 12).
- `--ctx-size 32768` : mémoire de contexte. Monter consomme de la RAM.

## Vitesse

Non mesurée sur ce matériel précis (c'est une configuration neuve). Sur une
machine voisine (5070 Ti, 16 Go, 45 Go RAM), le même modèle fait 116 à 169
tok/s avec un moteur spécialisé ; ici, avec le moteur standard et une partie
du modèle en RAM, attendez-vous à moins. Le réglage `--n-cpu-moe` est le
levier principal.

## Arrêter

```bash
docker compose down
```

## Contenu

| Fichier | Rôle |
|---|---|
| `Dockerfile` | image épinglée : llama.cpp b12969 (CUDA 12.8) + llama-swap v279 |
| `docker-compose.yml` | le service, le GPU, le port 8080 |
| `config/llama-swap.yaml` | le modèle et ses réglages |
| `download-model.sh` | télécharge le modèle depuis Hugging Face |
| `models/` | le modèle (créé par le script, non versionné) |