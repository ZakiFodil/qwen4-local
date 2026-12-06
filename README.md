# qwen4-local

Qwen4-35B-A3B en local sous [Basalt 0.7.0](https://github.com/jesdga95/basalt) (experts NVFP4, couches denses 8 bits, module de devinette DFlash 2 intégré), servi par [llama-swap](https://github.com/mostlygeek/llama-swap) (charge le modèle à la demande et le libère après 5 minutes sans usage). API compatible OpenAI sur le port 8080.

## Matériel conseillé

- GPU NVIDIA Blackwell **16 Go** ou plus (RTX 5070 Ti / 5080 / 5090 — architecture `sm_120` obligatoire pour Basalt).
- **32 Go de RAM** minimum (les experts qui dépassent des 16 Go restent en RAM, la table n-gram de 11 Go est lue depuis le SSD).
- **~40 Go de disque libre** (modèle 34,4 Go + image Docker).
- Pilote NVIDIA compatible **CUDA 13** (570+ / 580+).

## Installer

```bash
# 1. Docker + accès GPU (une seule fois)
#    Voir docs.nvidia.com : driver NVIDIA + nvidia-container-toolkit.

# 2. Récupérer et démarrer
git clone https://github.com/ZakiFodil/qwen4-local.git
cd qwen4-local
./download-model.sh          # télécharge Qwen4-35B-A3B-NVFP4.basalt (~34,4 Go, reprenable)
docker compose up -d --build # construit l'image et démarre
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

- `--max-context 131072` : contexte 128k adapté à 32 Go de RAM. Passer à `262144` avec 48+ Go de RAM.
- `--ple-io ram` : garde la table n-gram (~11 Go) en RAM au lieu du SSD si vous avez 48+ Go de RAM.

## Vitesse

Non mesurée sur RTX 5080 précisément. Sur une **RTX 5070 Ti 16 Go** (même architecture Blackwell) avec cette même recette Basalt 0.7.0 :
- Lecture 32k tokens + réponse : **3,30 s** (`173,7 tok/s`), reprise de conversation : **0,62 s** (`184,9 tok/s`).
- Décodage en conditions réelles : **151 à 264 tok/s** (jusqu'à 600+ tok/s sur JSON/code structuré).

## Arrêter

```bash
docker compose down
```

## Contenu

| Fichier | Rôle |
|---|---|
| `Dockerfile` | image épinglée : Basalt 0.7.0 (CUDA 13) + llama-swap v279 |
| `docker-compose.yml` | le service, le GPU, le port 8080 |
| `config/llama-swap.yaml` | le modèle et ses réglages |
| `download-model.sh` | télécharge `Qwen4-35B-A3B-NVFP4.basalt` depuis Hugging Face |
| `models/` | le modèle (créé par le script, non versionné) |
