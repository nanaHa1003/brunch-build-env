FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update \
 && apt install -y sudo nano neovim \
    git-core curl file zstd kmod pkg-config \
    libncurses-dev build-essential flex bison bc \
    libelf-dev libssl-dev python3-googleapi python3-protobuf

RUN echo "%ubuntu   ALL=(ALL:ALL) NOPASSWD:ALL" > /etc/sudoers.d/ubuntu
