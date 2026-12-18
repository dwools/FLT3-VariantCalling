#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

# 5.1. Build each SV caller Docker image.
echo "== Building cutesv 2.1.4 =="
docker build --platform linux/amd64 --progress=plain --tag sv-callers:cutesv-2.1.4 ./sv-callers-docker-recipes/cutesv
echo "== Building debreak 1.3 =="
docker build --platform linux/amd64 --progress=plain --tag sv-callers:debreak-1.3 ./sv-callers-docker-recipes/debreak
echo "== Building delly 2.7.0 =="
docker build --platform linux/amd64 --progress=plain --tag sv-callers:delly-2.7.0 ./sv-callers-docker-recipes/delly
echo "== Building dysgu 1.9.0 =="
docker build --platform linux/amd64 --progress=plain --tag sv-callers:dysgu-1.9.0 ./sv-callers-docker-recipes/dysgu
echo "== Building nanomonsv 0.9.0 =="
docker build --platform linux/amd64 --progress=plain --tag sv-callers:nanomonsv-0.9.0 ./sv-callers-docker-recipes/nanomonsv
echo "== Building nanovar 1.8.3 =="
docker build --platform linux/amd64 --progress=plain --tag sv-callers:nanovar-1.8.3 ./sv-callers-docker-recipes/nanovar
echo "== Building savana 1.3.8 =="
docker build --platform linux/amd64 --progress=plain --tag sv-callers:savana-1.3.8 ./sv-callers-docker-recipes/savana
echo "== Building severus 1.7 =="
docker build --platform linux/amd64 --progress=plain --tag sv-callers:severus-1.7 ./sv-callers-docker-recipes/severus
echo "== Building sniffles2 2.8.1 =="
docker build --platform linux/amd64 --progress=plain --tag sv-callers:sniffles2-2.8.1 ./sv-callers-docker-recipes/sniffles2
echo "== Building svim 2.0.0 =="
docker build --platform linux/amd64 --progress=plain --tag sv-callers:svim-2.0.0 ./sv-callers-docker-recipes/svim
