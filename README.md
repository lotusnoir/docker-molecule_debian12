# Docker Image with Debian 12 base image

This repo was created in order to test ansible roles with molecule.

## Build it locally

### Build

  docker build -t debian12img .

### Run

  docker run -d --name debian12con \
  --privileged \
  --cgroupns=host \
  --volume=/sys/fs/cgroup:/sys/fs/cgroup:rw debian12img

### Test

  docker exec debian12con systemctl is-system-running --wait

### Explore

  docker exec -it debian12con bash

## Use it from dockerhub

    https://hub.docker.com/repository/docker/lotusnoir/ansible_molecule_test_images:debian12
