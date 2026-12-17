# IoT (Inception of Things)

## Description

This is a 42 School System Administration and DevOps project introducing Kubernetes through **K3s**, **K3d**, **Vagrant**, and **Argo CD**. 

Across three mandatory parts (and an optional bonus), this repository sets up:
* **Part 1 (`p1`):** A two-node K3s cluster provisioned with Vagrant and libvirt/KVM (**one server node** and **one worker node**).
* **Part 2 (`p2`):** A single-node K3s server running three web applications routed by host headers via Ingress.
* **Part 3 (`p3`):** A local Kubernetes cluster using K3d with continuous deployment managed by Argo CD and GitHub.
* **Bonus (`bonus`):** Integration of a self-hosted local GitLab instance into the Part 3 K3d + Argo CD workflow.

## Project Structure

Following the subject's submission guidelines, configuration files and scripts are organized at the root of the repository:

```text
.
├── p1/
│   ├── Vagrantfile          # Provisions <login>S (192.168.56.110) and <login>SW (192.168.56.111)
│   └── Makefile             # Makefile for managing the Vagrant VMs and K3s cluster
├── p2/
│   ├── Vagrantfile          # Provisions single server VM <login>S (192.168.56.110)
│   └── confs/               # Kubernetes manifests (Deployments, Services, Ingress)
│   └── Makefile             # Makefile for managing the Vagrant VM, K3s cluster of three applications
├── p3/
│   ├── scripts/             # Installation script for Docker, K3d, kubectl, and Argo CD
│   └── confs/               # K3d, Argo CD, and namespace configuration manifests
└── bonus/                   # (Optional) Local GitLab + K3d + Argo CD setup
    ├── confs/               # GitLab, K3d, and Argo CD and dummy application manifests
│   └── Makefile             # Makefile for managing the Vagrant VM, Gitlab, K3d cluster, and Argo CD

```

## Installation (Ubuntu Host)

### 1. Install libvirt/KVM (x86_64 host with hardware virtualization)

```bash
sudo apt update && sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-dev nfs-kernel-server make
sudo usermod -aG libvirt $USER   # then log out and back in
```

### 2. Install Vagrant

Install Vagrant from the official HashiCorp repository:

```bash
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install -y vagrant
vagrant plugin install vagrant-libvirt
echo 'export VAGRANT_DEFAULT_PROVIDER=libvirt' >> ~/.bashrc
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
Sets up a K3d cluster without Vagrant, creating the `argocd` and `dev` namespaces to continuously sync application versions (`v1` / `v2`) from GitHub:

```bash
cd p3
# Run your setup script to install dependencies and initialize the cluster
```
