# Throwaway Ubuntu 24.04 lab for the "Linux Production Troubleshooting for DevOps" series.
# Everything here is disposable: run it, break it, delete it. Never practise on a shared server.
# The lab scripts are MOUNTED (not copied) so you can edit them without rebuilding:
#   docker run --rm -it -v "$PWD":/lab linux-lab:base bash
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      procps htop psmisc util-linux sysstat stress-ng python3 lsof iproute2 \
      curl dnsutils iputils-ping traceroute netcat-openbsd telnet less ca-certificates \
      file tree strace iptables \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /lab
CMD ["bash"]
