# Image : llama-swap + llama.cpp (CUDA 12.8), tout épinglé.
# llama.cpp b12969 : premier build avec support Qwen 4.
# llama-swap v279  : gestion des modèles à la demande (charge/décharge).
FROM ubuntu:24.04

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates wget \
 && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/llama && cd /opt/llama \
 && wget -q https://github.com/ggml-org/llama.cpp/releases/download/b12969/llama-b12969-bin-ubuntu-cuda-12.8-x64.tar.gz \
 && wget -q https://github.com/ggml-org/llama.cpp/releases/download/b12969/cudart-llama-b12969-bin-ubuntu-cuda-12.8-x64.tar.gz \
 && tar xzf llama-b12969-bin-ubuntu-cuda-12.8-x64.tar.gz \
 && tar xzf cudart-llama-b12969-bin-ubuntu-cuda-12.8-x64.tar.gz \
 && rm -f *.tar.gz \
 && ln -s /opt/llama/llama-b12969/llama-server /usr/local/bin/llama-server

RUN cd /tmp \
 && wget -q https://github.com/mostlygeek/llama-swap/releases/download/v279/llama-swap_279_linux_amd64.tar.gz \
 && tar xzf llama-swap_279_linux_amd64.tar.gz \
 && install -m 0755 llama-swap /usr/local/bin/llama-swap \
 && rm -f llama-swap*

ENV LD_LIBRARY_PATH=/opt/llama/llama-b12969:/opt/llama/cudart-llama-b12969-bin-ubuntu-cuda-12.8-x64

EXPOSE 8080
ENTRYPOINT ["llama-swap"]
CMD ["-config", "/config/llama-swap.yaml", "-watch-config", "-listen", ":8080"]