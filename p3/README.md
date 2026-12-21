# P3 — K3d and Argo CD

[← Project README](../README.md) · [P1 guide](../p1/README.md) · [P2 guide](../p2/README.md) · [P3](./)

## Subject goal

This part should create a local Kubernetes cluster with **K3d**, without
Vagrant, install **Argo CD**, and automatically deploy an application from a
public GitHub repository. The cluster must contain at least:

- a namespace dedicated to Argo CD;
- a `dev` namespace containing the application;
- a containerized application available in `v1` and `v2`.

The expected result is a small **GitOps** workflow: the manifest is stored in
Github repository, Argo CD watches the repository, and synchronizes the cluster with the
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
  example application, which listens on port `8888`.

## Prerequisites and Installation

The demonstration machine will need:

- Docker running correctly;
- K3d;
- `kubectl`;
- Git and network access to the public GitHub repository and image registry;
- a script in `scripts/` that installs the required tools and creates/
  configures the environment for the demonstration.

We decided to package everything inside a single `init.sh` sheel script. 
You can install all the dependencies the project needs by running the following make command : 

```bash
make install
```

It will finally output all the versions of what is installed on the VM. 
If everything went smoothly _(As we expected)_ you can then start the services using : 

```bash
make up
```

## Planned implementation steps

1. **Install the tools.** Write the installation script required by the subject,
   then verify Docker, K3d, and `kubectl`.
2. **Create the K3d cluster.** Choose and document its name, nodes, and expose the service on the host VM 
   using `kubectl port-forward` command to use it on the VM IP address.
3. **Create the namespaces.** Use `argocd` for Argo CD and `dev` for the
   application.
4. **Install Argo CD.** Use the chosen manifests or installation procedure,
   wait for its pods to become ready, and configure UI access if needed for the
   demonstration.
5. **Prepare the public GitHub repository.** You can find the repository by following 
   [this link](https://github.com/Capcapu/IoT_pjaguin_csolari)
   it contains the application's Kubernetes manifests.
6. **Declare the Argo CD application.** Configureg with the public repository
   URL and manifest path, it targets the `dev` namespace, and enable automatic
   synchronization if that is the chosen mode.
7. **Verify both versions.** Deploy `v1`, change the image reference in Git to
   `v2`, push the change, then verify synchronization and the application
   response.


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

`make up` waits for Argo CD to create the `playground` Service and for its
Deployment to become ready, then forwards both services to the VM's network
interfaces. Find the VM IP:

```bash
virsh domifaddr debian13-iot
```

Use the VM IP to check the application and open the Argo CD UI:

```bash
curl http://<vm-ip>:8888/
```

Argo CD is at `https://<vm-ip>:8080` (the default certificate is self-signed).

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
   kubectl get pods -n argocd -w
   ```

4. Repeat the HTTP test and confirm that the response indicates `v2`.

The update time depends on Argo CD's configured polling interval. For manual
synchronization, trigger a sync in the UI or CLI before checking the result.

