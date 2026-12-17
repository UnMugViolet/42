# IoT (Inception of Things)

## Description

This is a 42 School System Administration and DevOps project introducing
Kubernetes through **K3s**, **K3d**, **Vagrant**, and **Argo CD**. The mandatory
subject is divided into three parts:

* **Part 1 (`p1`):** A two-node K3s cluster provisioned with Vagrant and libvirt/KVM (**one server node** and **one worker node**).
* **Part 2 (`p2`):** A single-node K3s server running three web applications routed by host headers via Ingress.
* **Part 3 (`p3`):** The target is a local Kubernetes cluster using K3d with continuous deployment managed by Argo CD and GitHub; implementation is not yet present in this checkout.

## Detailed guides

Each part's README contains its procedure, Kubernetes concepts, and useful
commands:

- [P1 — K3s and Vagrant](p1/README.md)
- [P2 — K3s and three applications](p2/README.md)
- [P3 — K3d and Argo CD](p3/README.md)

The `p1`, `p2`, and `p3` directories are at the repository root, as required by
the subject. P1 and P2 contain their configurations and scripts. P3 still needs
to be completed: its README describes the expected steps, but its deployment
scripts and manifests are not present yet.

## Installation (Ubuntu Host)

### 1. Install libvirt/KVM (x86_64 host with hardware virtualization)

```bash
sudo apt update && sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-dev nfs-kernel-server make build-essential
sudo usermod -aG kvm,libvirt $USER   # then log out and back in
```

### 2. Install Vagrant

Install Vagrant from the official HashiCorp repository:

```bash
curl -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install -y vagrant
vagrant plugin install vagrant-libvirt
echo 'export VAGRANT_DEFAULT_PROVIDER=libvirt' >> ~/.zshrc
```

### 3. Verify Installation

```bash
vagrant --version
vagrant plugin list
virsh --connect qemu:///system list --all
```

## Usage

### Part 1: K3s and Vagrant
Launches two VMs (`<login>S` as K3s controller and `<login>SW` as K3s agent):

```bash
cd p1
vagrant up
vagrant ssh <login>S
# Inside the VM:
kubectl get nodes -o wide
```

### Part 2: K3s and Three Simple Applications
Launches one server VM (`<login>S` at `192.168.56.110`) serving three applications (`app1.com`, `app2.com` with 3 replicas, and `app3` as default):

```bash
cd p2
vagrant up
# Test routing from host:
curl -H "Host: app1.com" 192.168.56.110
curl -H "Host: app2.com" 192.168.56.110
curl 192.168.56.110
```

### Part 3: K3d and Argo CD
The intended setup uses K3d without Vagrant, with `argocd` and `dev` namespaces
and an application continuously synchronized from GitHub. The implementation is
not yet present; see the [P3 guide](p3/README.md) for the requirements and
planned verification commands.
