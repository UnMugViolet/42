# P3 — K3d and Argo CD

## Subject goal

This part should create a local Kubernetes cluster with **K3d**, without
Vagrant, install **Argo CD**, and automatically deploy an application from a
public GitHub repository. The cluster must contain at least:

- a namespace dedicated to Argo CD;
- a `dev` namespace containing the application;
- a containerized application available in `v1` and `v2`.

The expected result is a small **GitOps** workflow: the manifest is stored in
Git, Argo CD watches the repository, and synchronizes the cluster with the
declared state. Changing the image version in the repository should therefore
update the running application.

## Current state of this directory

This page is a draft of the concepts and procedure. The [p3/](./) directory
currently contains a Makefile and an empty Vagrantfile, but no installation
script or K3d/Argo CD/application manifests yet. **The deployment commands
below describe the checks and steps to implement; they do not replace those
missing files.**

The existing Makefile contains Vagrant targets copied from the other parts.
They do not set up K3d or Argo CD. Do not treat `make up` as a P3 installation.

## Key concepts

- **K3s** is a lightweight Kubernetes distribution. **K3d** runs K3s nodes
  inside Docker containers, making it easier to create a local cluster. K3d
  does not replace Kubernetes; it creates and manages a K3s cluster.
- **Docker** provides the containers used by K3d's cluster nodes and by the
  application.
- A **namespace** isolates and organizes Kubernetes resources. P3 separates
  the deployment tool (`argocd`) from the application (`dev`).
- **Argo CD** is a continuous delivery controller for Kubernetes. It compares
  the resources in the cluster with the manifests in the configured
  repository, and can synchronize them automatically.
- **GitOps** means that the Git repository is the source of truth for
  deployments. Change the manifest in Git rather than manually editing the
  application in the cluster.
- A **tagged image** identifies a container version, for example
  `wil42/playground:v1` or `wil42/playground:v2`. The subject allows this
  example application, which listens on port `8888`, or a public image of your
  own with two visibly different versions.

## Prerequisites to prepare

The demonstration machine will need:

- Docker running correctly;
- K3d;
- `kubectl`;
- Git and network access to the public GitHub repository and image registry;
- a script in `scripts/` that installs the required tools and creates/
  configures the environment for the demonstration.

The versions to install and the exact method depend on the machine's
distribution. Document them in the script and verify the tools with:

```bash
docker --version
k3d version
kubectl version --client
git --version
```

## Planned implementation steps

1. **Install the tools.** Write the installation script required by the subject,
   then verify Docker, K3d, and `kubectl`.
2. **Create the K3d cluster.** Choose and document its name, nodes, and how the
   application will be exposed on the local machine.
3. **Create the namespaces.** Use `argocd` for Argo CD and `dev` for the
   application.
4. **Install Argo CD.** Use the chosen manifests or installation procedure,
   wait for its pods to become ready, and configure UI access if needed for the
   demonstration.
5. **Prepare the public GitHub repository.** Its name must include the login
   required by the subject; it must also contain the application's Kubernetes
   manifests.
6. **Declare the Argo CD application.** Configure it with the public repository
   URL and manifest path, target the `dev` namespace, and enable automatic
   synchronization if that is the chosen mode.
7. **Verify both versions.** Deploy `v1`, change the image reference in Git to
   `v2`, push the change, then verify synchronization and the application
   response.

Do not put a password, GitHub token, or other secret in a public repository.
Since the subject requires a public repository, prepare the manifests and
application configuration accordingly.

## Cluster verification commands

Once the cluster is created and its kubeconfig context is configured:

```bash
k3d cluster list
kubectl config current-context
kubectl get nodes -o wide
kubectl get namespaces
kubectl get pods -n argocd
kubectl get pods -n dev
```

System and Argo CD pods should be ready. To inspect the application deployment:

```bash
kubectl get deployments,services,pods -n dev
kubectl describe deployment -n dev <deployment-name>
kubectl logs -n dev deployment/<deployment-name>
```

The Deployment name and the method for reaching port `8888` will depend on the
manifests to be added. If the Service is configured for it, `kubectl
port-forward` can be used for a local test; replace the placeholder with the
actual Service name:

```bash
kubectl port-forward -n dev service/<service-name> 8888:8888
```

In another terminal, check the version returned by the application:

```bash
curl http://localhost:8888/
```

With the subject's example application, the response should indicate `v1`,
then `v2` after the Git change and Argo CD synchronization.

## Expected update cycle

1. Change the image tag in the repository (`v1` to `v2`).
2. Stage, commit, and push the change:

   ```bash
   git status
   git add <manifest-path>
   git commit -m "Update application to v2"
   git push
   ```

3. Check in Argo CD that the application is synchronized and healthy. In
   parallel, watch the pods roll out:

   ```bash
   kubectl get pods -n dev -w
   ```

4. Repeat the HTTP test and confirm that the response indicates `v2`.

The update time depends on Argo CD's configured polling interval. For manual
synchronization, trigger a sync in the UI or CLI before checking the result.

## To complete in the repository

- [ ] `scripts/`: reproducible installation and setup script;
- [ ] `confs/`: K3d cluster, namespaces, Argo CD installation/configuration, and
  application resources;
- [ ] cluster name, tool versions, and local exposure procedure;
- [ ] public GitHub repository URL, branch, and manifest path;
- [ ] evidence that both `v1` and `v2` respond correctly.


