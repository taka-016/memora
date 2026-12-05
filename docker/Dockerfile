# Flutter + Android開発環境
FROM ubuntu:24.04

USER root

ARG DEBIAN_FRONTEND=noninteractive
ARG TZ
ENV TZ="$TZ"

ARG FLUTTER_VERSION=3.50.1
ARG ANDROID_SDK_TOOLS_VERSION=16111833
ARG ANDROID_PLATFORM_VERSION=37.0
ARG ANDROID_BUILD_TOOLS_VERSION=37.0.0
ARG ANDROID_NDK_VERSION=28.2.13676358

ENV FLUTTER_HOME=/opt/flutter
ENV JAVA_HOME=/opt/java
ENV ANDROID_HOME=/opt/android-sdk-linux
ENV ANDROID_SDK_ROOT=/opt/android-sdk-linux
ENV PATH="${JAVA_HOME}/bin:${FLUTTER_HOME}/bin:${ANDROID_HOME}/cmdline-tools/latest/bin:${ANDROID_HOME}/platform-tools:${ANDROID_HOME}/emulator:/root/.pub-cache/bin:/root/.codex/packages/standalone/current:${PATH}"

# 基本パッケージのインストール
RUN apt-get update && apt-get install -y --no-install-recommends \
  tzdata \
  git \
  curl \
  nano \
  tree \
  tmux \
  build-essential \
  ripgrep \
  jq \
  fd-find \
  xclip \
  openssh-server \
  openssh-client \
  procps \
  python3-yaml \
  gnupg \
  ca-certificates \
  unzip \
  xz-utils && \
  apt-get clean && rm -rf /var/lib/apt/lists/*

# Java 25 LTSをチェックサム付きで導入
RUN curl -fsSL 'https://github.com/adoptium/temurin25-binaries/releases/download/jdk-25.0.5.1%2B2/OpenJDK25U-jdk_x64_linux_hotspot_25.0.5.1_2.tar.gz' \
    -o /tmp/java.tar.gz && \
  echo '760f91b22c3efc9bd1b64ff950598231be82928cc807e30691a0e7a2995a62c0  /tmp/java.tar.gz' | sha256sum -c - && \
  mkdir -p "$JAVA_HOME" && \
  tar -xzf /tmp/java.tar.gz -C "$JAVA_HOME" --strip-components=1 && \
  rm /tmp/java.tar.gz

# ホストのDockerを操作するCLIとGitHub・Google Cloud CLIを導入
RUN install -m 0755 -d /etc/apt/keyrings && \
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc && \
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /etc/apt/keyrings/githubcli.gpg && \
  curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg | \
    gpg --dearmor -o /etc/apt/keyrings/google-cloud.gpg && \
  chmod a+r /etc/apt/keyrings/docker.asc /etc/apt/keyrings/githubcli.gpg /etc/apt/keyrings/google-cloud.gpg && \
  printf 'deb [arch=%s signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu noble stable\n' "$(dpkg --print-architecture)" \
    > /etc/apt/sources.list.d/docker.list && \
  printf 'deb [arch=%s signed-by=/etc/apt/keyrings/githubcli.gpg] https://cli.github.com/packages stable main\n' "$(dpkg --print-architecture)" \
    > /etc/apt/sources.list.d/github-cli.list && \
  printf 'deb [signed-by=/etc/apt/keyrings/google-cloud.gpg] https://packages.cloud.google.com/apt cloud-sdk main\n' \
    > /etc/apt/sources.list.d/google-cloud-sdk.list && \
  apt-get update && apt-get install -y --no-install-recommends \
    docker-ce-cli docker-buildx-plugin docker-compose-plugin gh google-cloud-cli && \
  apt-get clean && rm -rf /var/lib/apt/lists/*

# Flutter SDKのインストール
RUN curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
  -o /tmp/flutter.tar.xz && \
  tar -xf /tmp/flutter.tar.xz -C /opt && \
  rm -f /tmp/flutter.tar.xz && \
  git config --system --add safe.directory "$FLUTTER_HOME" && \
  flutter config --no-analytics

# Android SDKのインストール
RUN mkdir -p "$ANDROID_HOME/cmdline-tools" && \
  curl -fsSL "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_SDK_TOOLS_VERSION}_latest.zip" \
  -o /tmp/android-commandline-tools.zip && \
  unzip -q /tmp/android-commandline-tools.zip -d /tmp/android-commandline-tools && \
  mv /tmp/android-commandline-tools/cmdline-tools "$ANDROID_HOME/cmdline-tools/latest" && \
  rm -rf /tmp/android-commandline-tools /tmp/android-commandline-tools.zip

RUN yes | sdkmanager --licenses >/dev/null && \
  sdkmanager \
  "platforms;android-$ANDROID_PLATFORM_VERSION" \
  "build-tools;$ANDROID_BUILD_TOOLS_VERSION" \
  "platform-tools" \
  "cmake;3.22.1" \
  "ndk;$ANDROID_NDK_VERSION"

# sshdの鍵認証設定
RUN mkdir -p /etc/ssh/sshd_config.d && \
  cat <<'EOF' >/etc/ssh/sshd_config.d/01-key-auth.conf
PasswordAuthentication no
KbdInteractiveAuthentication no
ChallengeResponseAuthentication no
PubkeyAuthentication yes
EOF

# bashの履歴を永続化
RUN mkdir -p /commandhistory && \
  touch /commandhistory/.bash_history && \
  echo "export HISTFILE=/commandhistory/.bash_history" >> /etc/bash.bashrc && \
  echo "export PROMPT_COMMAND='history -a'" >> /etc/bash.bashrc

# fdfind→fd
RUN ln -s $(which fdfind) /usr/local/bin/fd

# Neovimのインストール
RUN curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz \
 && tar xzf nvim-linux-x86_64.tar.gz \
 && mv nvim-linux-x86_64 /opt/nvim \
 && ln -s /opt/nvim/bin/nvim /usr/local/bin/nvim
RUN echo 'alias vim=nvim' >> /root/.bashrc
RUN mkdir -p /root/.config/nvim
RUN printf '%s\n' \
"set number" \
"set relativenumber" \
"set tabstop=2" \
"set shiftwidth=2" \
"set expandtab" \
"set smartindent" \
"set clipboard=unnamedplus" \
"set ignorecase" \
"set smartcase" \
"set incsearch" \
"set hlsearch" \
"set mouse=a" \
"syntax on" \
> /root/.config/nvim/init.vim

# Node.jsとnpmのインストール
RUN curl -fsSL https://deb.nodesource.com/setup_24.x | bash - && \
  apt-get update && \
  apt-get install -y nodejs && \
  apt-get clean && rm -rf /var/lib/apt/lists/* && \
  npm install -g npm@11

# Firebase CLIとFirestore Emulator本体のインストール
RUN npm install -g firebase-tools && \
  firebase setup:emulators:firestore

# FlutterFire CLIのインストール
RUN dart pub global activate flutterfire_cli

# SSH接続でも起動時の環境変数を利用
RUN printf '%s\n' 'if [ "${BASH_ENV:-}" = /run/memora/environment.sh ] && [ -r /run/memora/environment.sh ]; then . /run/memora/environment.sh; fi' \
    > /etc/profile.d/memora.sh && \
  printf 'export PATH="%s:$PATH"\n' \
    "$JAVA_HOME/bin:$FLUTTER_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:/root/.pub-cache/bin:/root/.codex/packages/standalone/current" \
    >> /etc/profile.d/memora.sh && \
  sed -i '1i if [ "${BASH_ENV:-}" = /run/memora/environment.sh ] && [ -r /run/memora/environment.sh ]; then . /run/memora/environment.sh; fi' /root/.bashrc && \
  rm -f /etc/ssh/ssh_host_* && \
  mkdir -p /workspaces/memora && \
  git config --system --add safe.directory /workspaces/memora

# タスクランナーのインストール
ARG JUST_VERSION=1.59.0
RUN curl -fsSL https://just.systems/install.sh -o /tmp/install-just.sh && \
  bash /tmp/install-just.sh --tag "$JUST_VERSION" --to /usr/local/bin && \
  rm /tmp/install-just.sh

# OpenCode CLIをチェックサム付きで導入
RUN curl -fsSL https://github.com/anomalyco/opencode/releases/download/v2.4.4/opencode-linux-x64-baseline.tar.gz \
    -o /tmp/opencode.tar.gz && \
  echo 'c70a43cb2fbbf9724aaba2c7fa47124f5af434f382083fab01508e08ed51c93c  /tmp/opencode.tar.gz' | sha256sum -c - && \
  tar -xzf /tmp/opencode.tar.gz -C /usr/local/bin opencode && \
  rm /tmp/opencode.tar.gz && \
  opencode --version

# Pi CLIのインストール
ARG PI_VERSION=1.8.0
RUN npm install -g --ignore-scripts "@earendil-works/pi-coding-agent@${PI_VERSION}" && \
  pi --version && \
  pi_examples="$(npm root -g)/@earendil-works/pi-coding-agent/examples/extensions/subagent" && \
  install -D -m 644 "$pi_examples/index.ts" /usr/local/share/memora/pi/extensions/subagent/index.ts && \
  install -D -m 644 "$pi_examples/agents.ts" /usr/local/share/memora/pi/extensions/subagent/agents.ts

COPY pi_agents/ /usr/local/share/memora/pi/agents/
COPY setup_pi_subagents.sh /usr/local/bin/setup-pi-subagents
COPY start.sh /usr/local/bin/start-dev
COPY --chmod=755 codex_alt.sh /usr/local/bin/codex-alt
WORKDIR /workspaces/memora
ENTRYPOINT ["bash", "/usr/local/bin/start-dev"]
CMD ["/usr/sbin/sshd", "-D", "-e"]
