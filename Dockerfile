# ---- Podstawa ----
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV WINEARCH=win64
ENV WINEPREFIX=/home/steam/.wine

# ---- Aktualizacja i podstawowe narzędzia ----
RUN apt-get update && apt-get install -y --no-install-recommends \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    software-properties-common \
    wget \
    iputils-ping \
    unzip \
    xvfb \
    winbind \
    sudo \
    locales \
    && rm -rf /var/lib/apt/lists/*

# ---- Ustawienia lokalizacji (opcjonalnie, aby Wine działał poprawnie) ----
RUN locale-gen en_US.UTF-8
ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

# ---- Konfiguracja repo WineHQ ----
RUN dpkg --add-architecture i386 && \
    wget -O - https://dl.winehq.org/wine-builds/winehq.key | apt-key add - && \
    add-apt-repository 'deb https://dl.winehq.org/wine-builds/ubuntu/ jammy main' && \
    apt-get update

# ---- Instalacja Wine ----
RUN apt-get install -y --install-recommends \
    winehq-stable \
    wine32 \
    wine64 \
    && rm -rf /var/lib/apt/lists/*

# ---- Tworzenie użytkownika steam ----
RUN useradd -m steam && echo "steam ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers
USER steam
WORKDIR /home/steam

# ---- Tworzenie katalogu Wine ----
RUN wineboot --init

# ---- Kopiowanie plików serwera (opcjonalnie) ----
# COPY enshrouded_server.exe /home/steam/enshrouded_server.exe

# ---- Punkt wejścia ----
CMD ["bash"]
