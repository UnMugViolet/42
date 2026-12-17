# P1 — K3s and Vagrant

## Goal

This part sets up a lightweight Kubernetes cluster with **K3s**, split across
two **Vagrant** virtual machines:

- `csolariS` (`192.168.56.110`): the **server** node, which hosts the control
  plane and manages the cluster;
- `csolariSW` (`192.168.56.111`): the **agent/worker** node, which joins the
  server and can run workloads.

Both VMs use Debian (`debian/trixie64`) and the **libvirt** Vagrant provider.

## Key concepts

- **Vagrant** defines and starts virtual machines from a `Vagrantfile`.
  Provisioning then runs the installation scripts.
- **K3s** is a lightweight Kubernetes distribution. In this setup, the server
  is the control-plane node and the agent is the worker.
- **kubectl** is the Kubernetes command-line client. K3s installs it on the
  server, so the commands below run inside that VM.
- **SSH** opens a remote shell. Vagrant manages the SSH key automatically, so
  `vagrant ssh <vm-name>` does not ask for a password.
- The worker needs the server address and the **K3s token** to join the
  cluster. The server script places the token in the shared `/shared` folder;
  the worker script reads it during installation.
- `192.168.56.110` and `192.168.56.111` are fixed private IP addresses. They
  are reachable from the host if its network/provider supports them.

## Host requirements

Install and verify:

- Vagrant;
- libvirt/KVM and the `vagrant-libvirt` Vagrant plugin;
- NFS support for Vagrant's shared folder;
- hardware virtualization, with enough memory and CPU available.

The provider specified in `p1/Vagrantfile` is `libvirt`. Run the following
commands in a host terminal from the `p1` directory.

> **Resources:** the current `Vagrantfile` assigns 1 CPU and 512 MB per VM. School machines have limited resources, we worked with bigger ressources on our personnals computers.

## Start the cluster

```bash
cd p1
make help             # List available targets
make validate         # Check Vagrantfile syntax
make up               # Create and provision both VMs
make status-vm        # Show Vagrant VM status
make status           # Show Kubernetes nodes and pods
```

The first startup may take several minutes: Vagrant downloads the Debian box,
then the scripts install K3s.

Connect to each VM:

```bash
make server
vagrant ssh csolariSW
```

Run `make server` from `p1`. Once connected to the server, check the cluster:

```bash
sudo kubectl get nodes -o wide
sudo kubectl cluster-info
```

Both nodes should eventually appear with a `Ready` status. The `ROLES` column
may not explicitly show `worker` for the agent; check its name and status too.

## Management commands

Run these commands from `p1` on the host:

| Command | Effect |
|---|---|
| `make up` | Start and provision the VMs |
| `make down` | Stop the VMs without deleting their state |
| `make suspend` | Suspend the VMs |
| `make restart` | Restart the VMs |
| `make status-vm` | Show Vagrant status |
| `make server` | Open a shell on `csolariS` |
| `make status` | Show Kubernetes nodes and pods |
| `make destroy` | Delete the VMs and their Vagrant disks |
| `make re` | Destroy and recreate the VMs |

`make destroy` and `make re` remove VM state. Data that has not been saved
elsewhere will be lost.

## Quick troubleshooting

```bash
make status-vm
vagrant validate
vagrant ssh csolariS
sudo systemctl status k3s
sudo kubectl get nodes -o wide
sudo journalctl -u k3s --no-pager -n 100
```

If the agent does not show as `Ready`, check that both VMs are running, that
the server is ready, and that the token is available on the agent:

```bash
# On csolariSW
sudo systemctl status k3s-agent
sudo journalctl -u k3s-agent --no-pager -n 100
```

The related scripts and settings are in [scripts/](./scripts/) and
[Vagrantfile](./Vagrantfile). The Makefile is in [Makefile](./Makefile).
