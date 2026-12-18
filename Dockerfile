ARG UBUNTU_VERSION=26.04
FROM ubuntu:${UBUNTU_VERSION}

ARG USER=johndoe

# Docker イメージは /usr/share/doc 配下を除外している。
# git-credential-libsecret のソースが git パッケージの doc 配下にあるため、除外設定を外す
RUN rm -f /etc/dpkg/dpkg.cfg.d/excludes \
    && apt-get update \
    && apt-get install -y --no-install-recommends curl sudo ca-certificates gnupg \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --shell /bin/bash ${USER} \
    && echo "${USER} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USER} \
    && chmod 0440 /etc/sudoers.d/${USER}

ENV LANG=C.UTF-8
USER ${USER}
ENV USER=${USER}
WORKDIR /home/${USER}

COPY --chown=${USER} install.sh .
RUN chmod +x install.sh

CMD ["bash"]
