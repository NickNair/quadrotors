FROM nvidia/cuda:12.6.3-devel-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    ACADOS_SOURCE_DIR=/opt/acados \
    LD_LIBRARY_PATH=/opt/acados/lib

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3.10 python3-pip python3.10-dev python3-tk \
    build-essential cmake git wget curl \
    libgmp-dev \
    libgl1 libglu1-mesa libxrandr2 libxinerama1 libxcursor1 libxi6 \
    libx11-6 libxext6 libxrender1 \
    ffmpeg \
    && rm -rf /var/lib/apt/lists/*

RUN update-alternatives --install /usr/bin/python python /usr/bin/python3.10 1 && \
    python -m pip install --upgrade pip

# GPU-enabled torch, installed before the repo's deps so pip resolves against it
# instead of pulling a CPU-only wheel from PyPI.
RUN pip install --no-cache-dir torch torchvision torchaudio \
    --index-url https://download.pytorch.org/whl/cu126

# acados: build from source, install python interface, fetch the tera renderer binary.
RUN git clone --recursive https://github.com/acados/acados.git /opt/acados && \
    mkdir -p /opt/acados/build && cd /opt/acados/build && \
    cmake -DACADOS_WITH_QPOASES=ON -DACADOS_WITH_OSQP=ON -DBUILD_SHARED_LIBS=ON .. && \
    make install -j$(nproc) && \
    pip install --no-cache-dir -e /opt/acados/interfaces/acados_template && \
    mkdir -p /opt/acados/bin && \
    wget -q -O /opt/acados/bin/t_renderer \
    https://github.com/acados/tera_renderer/releases/download/v0.2.0/t_renderer-v0.2.0-linux-amd64 && \
    chmod +x /opt/acados/bin/t_renderer

WORKDIR /workspace/safe-control-gym
COPY safe-control-gym/ /workspace/safe-control-gym/
RUN pip install --no-cache-dir -e .

CMD ["/bin/bash"]
