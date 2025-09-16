# Brunch Build Environment (Docker)

This repository provides a reproducible **Docker-based environment** for building the **brunch framework**.
It ships a minimal Ubuntu 24.04 image with the toolchain and kernel build dependencies preinstalled, plus a helper
script to start an interactive shell that works directly on the project sources in `./source`.

> **What this repo is (and isn’t):**
>
> * ✅ A ready-to-use containerized environment to build brunch.
> * ✅ Clear, copy-pasteable steps to build the image and enter the shell.
> * ❌ It does not include brunch source code itself. Put (or clone) it under `./source/`.
> * ❌ It does not replace upstream brunch build docs. Use the official instructions inside this environment.

---

## Repository layout

```
.
├─ docker/
│  └─ Dockerfile        # Ubuntu 24.04 with toolchain & build deps
├─ source/              # Mount point for your brunch sources (host) → /workspace (container)
└─ start_env.sh         # Runs the container with the right mounts and flags
```

---

## Prerequisites

* Docker (Engine or Desktop) installed and running.
* At least 25 GB free disk space (for image, toolchain, and build artifacts).
* Network access (to clone brunch and fetch build dependencies/artifacts).

> **Note on privileges**
> The container is started with `--privileged` so kernel modules, loop devices, and related operations required by some build steps will work. Only run trusted code in this environment.

---

## Quick start

### 1) Clone this repo (or copy these files into your project)

```bash
git clone <this-repo> brunch-build-env
cd brunch-build-env
```

### 2) Build the Docker image

From the repository root (where the `docker/` folder lives):

```bash
docker build -t brunch-build:latest ./docker
```

### 3) Put the brunch sources into `./source`

You have two options:

* **Clone upstream into `source/`:**

  ```bash
  # from repo root
  git clone <upstream-brunch-repo-url> ./source
  ```

* **Or copy your existing brunch tree:**

  ```bash
  rsync -a /path/to/your/brunch/ ./source/
  ```

Your host `./source` will appear as `/workspace` inside the container.

### 4) Start the environment

```bash
./start_env.sh
```

This drops you into a bash shell **inside** the container at `/workspace` (which is your host `./source`).
All files you edit or generate in `/workspace` persist on the host.

---

## Using the environment

Inside the container:

```bash
# you're here: /workspace (mounted from host ./source)

# verify toolchain is present
gcc --version
ld --version
make --version
git --version

# now follow the upstream brunch build instructions,
# e.g. run the project's build scripts from /workspace
# (the exact commands depend on the brunch repo you’re building)
```

> **Tip:** If upstream docs instruct you to install additional packages, do it **inside** the container so your host stays clean.

---

## Building Brunch Framework



## Clean up

The container is ephemeral (`--rm`), so exiting the shell stops and removes it:

```bash
exit
```

To remove the image later:

```bash
docker rmi brunch-build:latest
```

---

## Troubleshooting & notes

* **File ownership on the host**
  The launcher runs the container as `-u 1000:1000` so files created in `/workspace` map cleanly to your host user.
  If you need root inside the container (e.g., to `apt install`), you have a few options:

  * Temporarily run as root:

    ```bash
    docker run -it --rm --privileged -v "$PWD/source:/workspace" -w /workspace brunch-build:latest /bin/bash
    ```
  * Or add a proper user/group in the Dockerfile and grant sudo there (advanced).

* **“sudo: permission denied / not in sudoers” inside container**
  That can happen when running as UID 1000 (not root). Either start the shell without `-u 1000:1000` (see above) or bake a user with sudo into the image.

* **Package name issues during build**
  If `apt` complains about a specific package from the Dockerfile (mirror hiccups or naming differences), update the package name accordingly and rebuild the image.

* **Why `--privileged`?**
  Some brunch build steps require kernel features (loop devices, kmods, etc.). `--privileged` avoids a long tail of Docker capability tweaks. If your workflow does not need it, you can try dropping `--privileged`.

---

## What’s installed in the image

From `docker/Dockerfile`:

* Base: `ubuntu:24.04`
* Essentials: `git-core`, `curl`, `file`, `pkg-config`, `zstd`, `kmod`
* Build toolchain: `build-essential`, `flex`, `bison`, `bc`
* Headers & libs: `libncurses-dev`, `libelf-dev`, `libssl-dev`
* Editors: `nano`, `neovim`
* Python bits (for common tooling): `python3-protobuf`, `python3-googleapi` (adjust if needed)

You can extend this list to match your brunch build requirements.

---

## FAQ

**Q: Where do build artifacts end up?**
A: Wherever the brunch build scripts put them under `/workspace`. Because `/workspace` is mounted from `./source` on the host, you’ll find them on your host filesystem too.

**Q: Can I mount a different source folder?**
A: Yes—edit `start_env.sh` and change the `-v $PWD/source:/workspace` mapping.

**Q: Can I use Podman?**
A: Yes—translate the `docker run` flags to Podman equivalents. The key bits are the UID/GID mapping, `--privileged`, the bind mount to `/workspace`, and the working directory.

---

## License

This environment is provided as-is. The brunch framework is licensed and distributed separately—refer to its upstream repository for license and usage terms.

