FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ARG IDF_VERSION=v6.0.1
ARG IDF_TARGETS=all
ARG PICO_VERSION=2.2.0

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      build-essential gdb git curl wget ca-certificates \
      cmake ninja-build ccache pkg-config \
      python3 python3-pip python3-venv python3-serial \
      flex bison gperf libffi-dev libssl-dev dfu-util \
      libusb-1.0-0 libusb-1.0-0-dev \
      screen usbutils xz-utils bzip2 zip unzip ripgrep \
 && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 -b "${PICO_VERSION}" https://github.com/raspberrypi/pico-sdk.git /tmp/pico-sdk \
 && git clone --depth 1 -b "${PICO_VERSION}" https://github.com/raspberrypi/picotool.git /tmp/picotool \
 && cmake -S /tmp/picotool -B /tmp/picotool/build -G Ninja \
      -DCMAKE_BUILD_TYPE=Release -DPICO_SDK_PATH=/tmp/pico-sdk \
 && cmake --build /tmp/picotool/build \
 && cmake --install /tmp/picotool/build \
 && rm -rf /tmp/pico-sdk /tmp/picotool

RUN git clone --depth 1 --recursive --shallow-submodules -b "${IDF_VERSION}" \
      https://github.com/espressif/esp-idf.git /opt/esp/idf \
 && git config --system --add safe.directory '*' \
 && IDF_TOOLS_PATH=/opt/esp /opt/esp/idf/install.sh "${IDF_TARGETS}" \
 && rm -rf /opt/esp/dist /root/.cache \
 && chmod -R a+rwX /opt/esp

RUN echo "alias get_idf='export IDF_TOOLS_PATH=/opt/esp; . /opt/esp/idf/export.sh'" \
      | tee -a /etc/bash.bashrc /etc/zsh/zshrc > /dev/null

RUN install -d -o vscode -g vscode \
      /home/vscode/.claude /home/vscode/.gemini /home/vscode/.espressif \
      /home/vscode/.cache /home/vscode/.cache/ccache

USER vscode
ENV PATH="/home/vscode/.local/bin:${PATH}"

RUN curl -fsSL https://claude.ai/install.sh -o /tmp/claude.sh \
 && bash /tmp/claude.sh \
 && rm /tmp/claude.sh

RUN curl -fsSL https://antigravity.google/cli/install.sh -o /tmp/agy.sh \
 && bash /tmp/agy.sh \
 && rm /tmp/agy.sh
