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

Mesures avec cette même recette **Basalt 0.7.0** (`Qwen4-35B-A3B-NVFP4.basalt`, `kv int8`, DFlash 2) sur carte 16 Go Blackwell :

| Machine / Banc | Préfill 32k | Reprise cache | Décodage |
|---|---|---|---|
| **RTX 5070 Ti 16 Go** (banc complet 35 tours, 262k ctx) | **3,30 s** (`173,7 tok/s`) | **0,62 s** (`184,9 tok/s`) | **151–264 tok/s** (31/35 en 364 s, 0 erreur d'outil) |
| **RTX 5070 Ti 16 Go** (4 bancs communautaires Basalt) | `8 654–11 951 tok/s` (16k/64k) | — | **272–291 tok/s** (conv.), **622–697 tok/s** (code/JSON) |

Sur une **RTX 5080 16 Go** (même architecture Blackwell, bande passante mémoire supérieure), attendez-vous à des débits au moins équivalents ou supérieurs.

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
