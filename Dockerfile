FROM debian:12
LABEL maintainer="lotusnoir"

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV container=docker
ENV DEBIAN_FRONTEND=noninteractive
STOPSIGNAL SIGRTMIN+3

# Same as the Ubuntu base image: faster package installations
RUN printf 'path-exclude=%s\n' '/usr/share/man/*' '/usr/share/doc/*' '/usr/share/locale/*/LC_MESSAGES/*.mo' > /etc/dpkg/dpkg.cfg.d/excludes \
    && printf 'path-include=%s\n' '/usr/share/doc/*/copyright' >> /etc/dpkg/dpkg.cfg.d/excludes

# Ansible itself runs on the controller: only Python is needed here
RUN apt-get update \
    && apt-get -y upgrade \
    && apt-get install -y --no-install-recommends \
        apt-utils ca-certificates cron curl dbus git gnupg iproute2 \
        kmod locales logrotate net-tools procps python3 python3-apt python3-cryptography \
        python3-pip python3-setuptools sudo systemd systemd-sysv vim wget \
    && sed -i 's/^# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
    && locale-gen \
    && update-locale LANG=en_US.UTF-8 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8
ENV LANGUAGE=en_US:en

# Last step on systemd: a package upgrade puts these links back.
# Nothing here belongs to a container (udev, getty, sysctl, kernel modules, mounts), and each extra
# service uses inotify instances, limited to 128 for all the containers of a host by default
RUN find /lib/systemd/system/sysinit.target.wants -mindepth 1 ! -name systemd-tmpfiles-setup.service -delete \
    && rm -f /etc/systemd/system/*.wants/* \
        /lib/systemd/system/multi-user.target.wants/* \
        /lib/systemd/system/local-fs.target.wants/* \
        /lib/systemd/system/basic.target.wants/* \
        /lib/systemd/system/sockets.target.wants/*udev* \
        /lib/systemd/system/sockets.target.wants/*initctl*

# No VOLUME: Molecule never removes them, each run would leave orphans. systemd mounts /run itself (--privileged)
ENTRYPOINT ["/lib/systemd/systemd"]
