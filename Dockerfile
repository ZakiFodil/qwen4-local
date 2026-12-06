# Image : llama-swap v279 + Basalt 0.7.0 (CUDA 13, Blackwell sm_120).
FROM nvidia/cuda:13.0.0-runtime-ubuntu24.04

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates wget python3 python3-pip \
 && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/basalt && cd /tmp \
 && wget -q https://github.com/jesdga95/basalt/releases/download/v0.7.0/basalt-v0.7.0-linux-x64.tar.gz \
 && tar xzf basalt-v0.7.0-linux-x64.tar.gz --strip-components=1 -C /opt/basalt \
 && rm -f basalt-v0.7.0-linux-x64.tar.gz \
 && pip3 install --no-cache-dir --break-system-packages -r /opt/basalt/requirements.txt

RUN cd /tmp \
 && wget -q https://github.com/mostlygeek/llama-swap/releases/download/v279/llama-swap_279_linux_amd64.tar.gz \
 && tar xzf llama-swap_279_linux_amd64.tar.gz \
 && install -m 0755 llama-swap /usr/local/bin/llama-swap \
 && rm -f llama-swap*

EXPOSE 8080
ENTRYPOINT ["llama-swap"]
CMD ["-config", "/config/llama-swap.yaml", "-watch-config", "-listen", ":8080"]
