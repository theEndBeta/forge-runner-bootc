ARG fedora_version=45

FROM quay.io/fedora/fedora-bootc:${fedora_version} as runner-bin

WORKDIR /workspace

RUN --mount=type=cache,id=cachednf,target="/var/cache/libdnf5" \
  dnf install -y gnupg

COPY --chmod=0755 download_runner.sh /workspace/

RUN /usr/bin/bash /workspace/download_runner.sh


FROM quay.io/fedora/fedora-bootc:${fedora_version}

RUN --mount=type=cache,id=cachednf,target="/var/cache/libdnf5" \
    --mount=type=cache,id=libdnf,target="/var/lib/dnf" \
    --mount=type=cache,id=rundnf,target="/run/dnf" \
  dnf install -y \
  fd-find \
  ripgrep \
  eza \
  just \
  wget \
  git \
  fish \
  nodejs

# config
COPY --chmod=0644 ./system/skel/ /etc/skel/
COPY --chmod=0644 ./system/sshd_config_99-systemd-userdbd.conf /etc/ssh/sshd_config.d/99-systemd-userdbd.conf
COPY --chmod=0644 ./system/etc-containers-storage.conf /etc/containers/storage.conf
COPY --chmod=0644 ./system/etc-tmpfilesd-containers.conf /etc/tmpfiles.d/containers.conf

RUN mkdir --parents --mode=0754 /etc/forgejo/tokens \
  && chgrp -R 2001 /etc/forgejo
COPY --chmod=0644 ./runner-config.yml /etc/forgejo/runner-config.yml

# Firewall zone and service
COPY --chmod=0644 ./systemd/ /etc/systemd/system/

# Set up user namespace sub{u,g}id
COPY --chmod=0755 ./scripts/user-conf /tmp/user-conf
RUN /tmp/user-conf && rm /tmp/user-conf

ARG userdb_dir=/etc/userdb
RUN mkdir -p ${userdb_dir} && restorecon -rv /run/userdb
COPY ./userdb/ ${userdb_dir}/
RUN chmod 0644 ${userdb_dir}/vesu.user ${userdb_dir}/vesu.group \
    && chmod 0600 ${userdb_dir}/vesu.user-privileged

COPY --link --chmod=755 --from=runner-bin /workspace/forgejo-runner /usr/local/bin/forgejo-runner

# systemd
RUN systemctl enable \
  bootc-fetch-apply-updates.timer \
  firstboot-setup.service \
  podman.service \
  podman-clean-transient.service \
  podman-auto-update.timer \
  podman-image-prune.timer \
  forgejo-runner.service

# Work around issues with bootc (https://github.com/bootc-dev/bootc/issues/2402
# Should be fixed with bootc 1.18
RUN systemctl mask boot.automount

# enable podman socket globally
RUN systemctl --global enable podman.socket

# CLEAN & CHECK
RUN bootc container lint

# vim: set ft=dockerfile
