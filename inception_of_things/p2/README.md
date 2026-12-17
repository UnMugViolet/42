# P2 — K3s and three web applications

## Goal

This part starts a K3s server VM at `192.168.56.110` and deploys three web
applications. **Traefik**, the Ingress Controller included by default with
K3s, routes requests according to their host name:

| HTTP `Host` header | Application | Configured replicas |
|---|---|---:|
| `app1.com` | app1 | 1 |
| `app2.com` | app2 | 3 |
| Any other host (including the IP address alone) | app3 | 1 |

The VM is named `csolariS`. Kubernetes definitions are in [confs/](./confs/),
and the provisioning script is [scripts/install.sh](./scripts/install.sh).

## Key concepts

- A **Pod** is the Kubernetes execution unit containing one or more containers.
- A **Deployment** describes an application and its desired number of replicas.
  Kubernetes creates or replaces pods to reach that desired state.
- A **replica** is an instance of a pod. App2 requests three; its Service can
  distribute requests among the available pods.
- A **Service** provides a stable address for pods matching its selector. Here
  it exposes port `80` inside the cluster and forwards traffic to the
  containers' port `8080`.
- An **Ingress** contains incoming HTTP routing rules. It checks the `Host`
  header and forwards the request to the matching Service. The Ingress resource
  is distinct from the controller (Traefik) that applies those rules.
- The name `app1.com` does not need to exist in DNS for testing:
  `curl -H 'Host: app1.com' ...` sends that header directly to the VM's IP.

The manifests use the `paulbouwer/hello-kubernetes:1.11` image and the
`MESSAGE` variable to distinguish the applications' responses.

## Requirements

On the host, install Vagrant, `make`, libvirt/KVM, and the `vagrant-libvirt`
plugin. The `Vagrantfile` configures a Debian VM with a private network
interface at `192.168.56.110`. Run the commands from a host terminal.

## Start and verify

```bash
cd p2
make help
make validate
make up
make status-vm
```

Provisioning installs K3s in server mode, waits for the node to become `Ready`,
then applies the manifests in `confs/`.

Test all three routes from the host:

```bash
curl -H 'Host: app1.com' http://192.168.56.110/
curl -H 'Host: app2.com' http://192.168.56.110/
curl http://192.168.56.110/
```

The first request should reach app1, the second app2, and the last app3 through
the default rule. To use the host names in a browser, edit the `hosts` file on
the **host/client machine**:

```bash
sudo vim /etc/hosts
```

Add this line, then save and exit Vim (`Esc`, type `:wq`, then press `Enter`):

```text
192.168.56.110 app1.com app2.com app3.com
```

Now open `http://app1.com/`, `http://app2.com/`, or `http://app3.com/`. The
`hosts` entry maps the names to the IP, so the browser sends the corresponding
HTTP `Host` header. The Ingress has explicit rules for `app1.com` and
`app2.com`; `app3.com` reaches app3 through the default rule for other host
names.

## Inspect Kubernetes

Run the following commands on the server:

```bash
make server
sudo kubectl get nodes -o wide
sudo kubectl get deployments
sudo kubectl get pods -o wide
sudo kubectl get services
sudo kubectl get ingress
sudo kubectl describe ingress ingress
```

To watch app2 pods and troubleshoot an application:

```bash
sudo kubectl get pods -w
sudo kubectl describe deployment app2
sudo kubectl logs deployment/app2
```

App2 should have three ready pods. Resource names correspond to the
`app1.yml`, `app2.yml`, `app3.yml`, and `ingress.yml` files.

## Vagrant management commands

| Command | Effect |
|---|---|
| `make up` | Start and provision the VM |
| `make down` | Stop the VM |
| `make suspend` | Suspend the VM |
| `make restart` | Restart the VM |
| `make status-vm` | Show Vagrant status |
| `make server` | Open a shell on `csolariS` |
| `make status` | Show Kubernetes nodes and pods |
| `make destroy` | Delete the VM and its Vagrant state |
| `make re` | Destroy and recreate the VM |

Destroying/recreating the VM may erase its state. Keep the manifests in
`confs/`; they can be applied again inside the VM with
`sudo kubectl apply -f /vagrant/confs`.

## Quick troubleshooting

```bash
make status-vm
make server
sudo systemctl status k3s
sudo kubectl get nodes
sudo kubectl get pods -A
sudo kubectl get ingress
sudo journalctl -u k3s --no-pager -n 100
```

If a request does not reach the expected application, check the Ingress,
Services, and Deployment selectors. If a pod is not `Running`, inspect it and
its events with `kubectl describe pod <pod-name>`.

