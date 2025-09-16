#!/bin/bash

docker run -it --rm \
  -u 1000:1000 \
  --privileged \
  -v $PWD/source:/workspace \
  -w /workspace \
  brunch-build:latest /bin/bash
