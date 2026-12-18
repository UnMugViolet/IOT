# IoT (Inception of Things)

> [P1 guide](p1/README.md) · [P2 guide](p2/README.md) · [P3 guide](p3/README.md)

## Description

This is a 42 School System Administration and DevOps project introducing
Kubernetes through **K3s**, **K3d**, **Vagrant**, and **Argo CD**. The mandatory
subject is divided into three parts:

| Part | Technology | What it demonstrates | Guide |
|---|---|---|---|
| **P1** | K3s + Vagrant + libvirt | Two-node Kubernetes cluster: one server and one worker | [Open P1 guide](p1/README.md) |
| **P2** | K3s + Traefik + Ingress | One server hosting three applications selected by HTTP host | [Open P2 guide](p2/README.md) |
| **P3** | K3d + Docker + Argo CD | GitOps deployment and image updates from GitHub | [Open P3 guide](p3/README.md) |

P1 and P2 are implemented in this checkout. P3 is documented as planned work,
but its cluster setup and application manifests are not implemented yet.

## Architecture

**⚠️ We tried creating 4 different VMS to do nested virtualization using VirtualBox, it does not work**

The project is designed to run from a physical or virtual Linux host. A Debian
virtual machine provides the consistent environment for libvirt, Vagrant, and
Docker. P1 and P2 then create Vagrant-managed virtual machines; P3 runs its
K3d cluster directly inside Docker containers in that Debian environment.


```mermaid
flowchart LR
    H["Linux host"]
    D["Debian VM<br/>ssh <login>@<debian-vm-ip>"]
    LV["libvirt / KVM"]
    VG["Vagrant"]
    P1S["P1 server<br/>csolariS<br/>192.168.56.110"]
    P1W["P1 worker<br/>csolariSW<br/>192.168.56.111"]
    P2S["P2 server<br/>csolariS<br/>192.168.56.110"]
    DK["Docker"]
    K3D["P3 K3d cluster"]
    AR["Argo CD"]
    DEV["dev namespace"]
    GH["Public GitHub repository"]

    H -->|"libvirt VM"| D
    D --> LV
    D --> DK
    LV --> VG
    VG --> P1S
    VG --> P1W
    VG --> P2S
    P1S <-->|"K3s API :6443"| P1W
    DK --> K3D
    K3D --> AR
    AR -->|"sync manifests"| DEV
    GH -->|"watch / pull"| AR
```

The `p1`, `p2`, and `p3` directories are at the repository root, as required by
the subject:

- [`p1/`](p1/) contains the two-node Vagrant/K3s cluster;
- [`p2/`](p2/) contains the single-node application and Ingress setup;
- [`p3/`](p3/) contains the P3 requirements and planned procedure.

## Detailed guides

- [P1 — K3s and Vagrant](p1/README.md): cluster nodes, shared token, scripts,
  K3s verification, and troubleshooting.
- [P2 — K3s and three applications](p2/README.md): deployments, Services,
  Traefik routing, host headers, and application verification.
- [P3 — K3d and Argo CD](p3/README.md): K3d cluster, GitOps workflow,
  namespaces, rollout to `v2`, and implementation checklist.

## Debian libvirt environment

The VM-based setup uses libvirt/KVM for the Debian environment and the
`vagrant-libvirt` provider for the Vagrant machines. VirtualBox was not used
because nested virtualization in the test environment was unstable.

## Usage on the Linux host

Check exact VM name / state
```bash
virsh list --all
```

Start the debian VM
```bash
virsh start <vm-name>
```

Stop vm
```bash
virsh shutdown <vm-name>
```

**Get Debian VM network information and connect by SSH**
```bash
virsh domifaddr debian13-iot
```

```bash
ssh <login>@<debian-vm-ip>
```

## Usage inside the Debian VM

### 1. Install libvirt/KVM and required dependencies

```bash
sudo apt update && sudo apt install -y \
  qemu-kvm \
  libvirt-daemon-system \
  libvirt-dev \
  libvirt-clients \
  qemu-system-x86 \
  nfs-kernel-server \
  qemu-utils \
  dnsmasq-base \
  cpu-checker \
  rsync \
  ebtables \
  make \
  build-essential \
  curl \
  gpg \
  git \
  vim

sudo usermod -aG kvm,libvirt $USER
```

Reboot the machine to apply group membership changes.
If the user is not yet in the `sudo` group, add it first:

```bash
su
sudo usermod -aG sudo <username>
```

### 2. Install Vagrant

Install Vagrant from the official HashiCorp repository.

**Install Vagrant:**

```bash
sudo apt update
sudo apt install -y vagrant
```

**Install the Libvirt provider:**

```bash
vagrant plugin install vagrant-libvirt
```

**Set Libvirt as the default provider:**

```bash
echo 'export VAGRANT_DEFAULT_PROVIDER=libvirt' >> ~/.bashrc
source ~/.bashrc
```

### 3. Verify Installation

```bash
# Check KVM/libvirt
virsh list --all

# Check Vagrant
vagrant --version

# Check Vagrant plugins
vagrant plugin list
```

### Add the app.com to the hosts file

```bash
sudo vim /etc/hosts
```
Paste this:
```bash
192.168.56.110  app1.com
192.168.56.110  app2.com
192.168.56.110  app3.com
```
