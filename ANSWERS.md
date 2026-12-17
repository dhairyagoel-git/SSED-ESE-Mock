# TaskFlow (SSED-ESE-Mock) — Written Conceptual Answers

**Course:** AI316B – Software System Engineering and DevOps  

---

## Lab 1: Multi-Container Networking & Reverse Proxy

### 1. Why is a user-defined bridge network preferred over the default bridge network for multi-service applications?
- **Automatic DNS resolution:** Containers attached to a user-defined bridge network can resolve one another by service or container name (e.g., `backend:3000`, `postgres:5432`, `redis:6379`) via Docker's embedded DNS server (`127.0.0.11`). The default `bridge` network requires legacy `--link` flags or hardcoded container IP addresses.
- **Network isolation:** Only containers explicitly attached to the user-defined bridge network can communicate with each other, isolating application tiers from unrelated containers running on the same Docker host.
- **Live attachment/detachment & per-network configuration:** Containers can be connected or disconnected on the fly, and custom subnet, gateway, and MTU options can be configured per network.

### 2. Explain how Nginx acts as a reverse proxy in your setup and state the purpose of forwarding original client headers to the backend.
- Nginx listens on the public entry port (`80`), serves the static React build (`/`), and proxies API/health requests (`/api/`, `/health`) internally over the Docker bridge network to `http://backend:3000`. The backend, PostgreSQL, and Redis never expose ports to the host.
- **Forwarded headers:**
  - `Host $host`: Preserves the original `Host` header requested by the client so the backend knows the external hostname/port.
  - `X-Real-IP $remote_addr`: Passes the actual client IP address instead of the Nginx container's internal bridge IP.
  - `X-Forwarded-For $proxy_add_x_forwarded_for`: Appends the client IP to the proxy chain for auditing, rate limiting, and logging.
  - `X-Forwarded-Proto $scheme`: Tells the backend whether the original client request arrived over `http` or `https`, enabling accurate redirects and security checks.

---

## Lab 2: Container Image Publishing & VM Deployment

### Outline the end-to-end steps required to move a locally built container image to a running state on a remote VM instance.
1. **Build and tag with semantic versions:** Build reproducible images and tag them with explicit registry coordinates and SemVer tags (e.g., `localhost:5000/ssed-frontend:1.0.0`, `localhost:5000/ssed-backend:1.0.0`), avoiding mutable `:latest` tags.
2. **Push to a container registry:** Push the versioned images to a reachable OCI registry (`docker push ...`) so image layers and manifests can be distributed over HTTP/HTTPS.
3. **Prepare the remote VM & firewall:** Provision the Ubuntu VM with Docker installed, configure `insecure-registries` if pulling from a local HTTP registry, and restrict inbound firewall rules (`ufw`) to SSH (`22/tcp`) and the web entrypoint (`80/tcp`).
4. **Pull and run on the VM:** On the VM, pull the tagged images from the registry, create an isolated Docker bridge network, start PostgreSQL and Redis without publishing their ports, pass runtime environment variables (`DATABASE_URL`, `REDIS_URL`, `JWT_SECRET`), and start the backend (internal only) and frontend (publishing port `80`).
5. **Verify:** Confirm the containers are running (`docker ps`), restricted ports (`3000`, `5432`, `6379`) are closed externally, and the web endpoint returns HTTP 200.

---

## Lab 3: Infrastructure Provisioning as Code (Terraform)

### 1. Explain how Terraform supports declarative infrastructure provisioning and describe the roles of providers and the state file.
- **Declarative provisioning:** You describe the desired end state of resources in `.tf` HCL files (networks, containers, labels, outputs), and Terraform computes the dependency graph and exact create/update/destroy actions needed to converge reality to that specification.
- **Providers:** Plugins (such as `kreuzwerker/docker`) that translate Terraform resource schemas into API calls against a target platform (Docker daemon, VirtualBox, AWS, etc.).
- **State file (`terraform.tfstate`):** Maps declared HCL resource blocks to real-world resource IDs and attributes, enabling drift detection, dependency ordering, idempotent plans, and clean teardowns. Because state may contain sensitive values, it is excluded from Git via `.gitignore`.

### 2. What happens during each of the four core Terraform lifecycle stages (`init`, `plan`, `apply`, `destroy`)?
- `terraform init`: Initializes the working directory, downloads required provider plugins and modules, and configures the state backend.
- `terraform plan`: Compares the HCL configuration against the current state file and live infrastructure, reporting what will be created, modified, or destroyed without making changes (exiting `0` with `-detailed-exitcode` when there is zero drift).
- `terraform apply`: Executes the planned API calls in dependency order to converge live infrastructure to the desired configuration and updates `terraform.tfstate` and outputs.
- `terraform destroy`: Reads the state file and deletes all Terraform-managed resources in reverse dependency order, leaving state empty.

---

## Lab 4: Container Orchestration with Kubernetes

### Explain the exact purpose of the following fields in your manifests:
- `apiVersion`: Specifies the Kubernetes API group and version schema for the resource (e.g., `apps/v1` for `Deployment`, `v1` for `Service`).
- `kind`: Identifies the object type being declared (e.g., `Deployment`, `Service`, `ConfigMap`).
- `metadata`: Holds identifying attributes such as `name`, `namespace`, and `labels`.
- `spec`: Defines the desired state for the resource (replicas, Pod template, ports, selectors).
- `replicas`: Target number of identical Pod instances maintained continuously by the ReplicaSet controller.
- `selector`: Label query (`matchLabels` on a Deployment, `selector` on a Service) determining which Pods are managed or targeted for traffic.
- `template`: Pod specification embedded in a Deployment from which new Pods (metadata/labels + containers/volumes/probes) are created.
- `Service type`: Controls network exposure—`ClusterIP` provides internal cluster-only virtual IP routing (used for `ssed-backend-svc`), while `NodePort` or `LoadBalancer` exposes the Service externally (`ssed-frontend-svc`).
- `port`: The port on which the Kubernetes Service listens.
- `targetPort`: The port on the backing Pod container to which Service traffic is forwarded.

---

## Lab 5: Application Release Management with Helm Charts

### Explain how Helm manages application releases across `install`, `upgrade`, `rollback`, and `uninstall` operations, and describe what happens to revision numbering during a rollback.
- `helm install`: Renders the chart templates with `values.yaml` (and `--set` overrides), applies the resulting Kubernetes manifests, and records the release in cluster Secrets/ConfigMaps as **Revision 1**.
- `helm upgrade`: Computes a diff against the current release and applies updated manifests/values, creating a new revision (**Revision 2**); with `--atomic`, Helm automatically reverts if the rollout fails within `--timeout`.
- `helm rollback <release> <rev>`: Restores the Kubernetes manifests and values from an earlier revision (e.g., Revision 1). Importantly, **rollback never overwrites or reuses Revision 1**—it creates a **new monotonically increasing revision** (e.g., **Revision 3**) whose history description records `Rollback to 1`, preserving a complete audit trail.
- `helm uninstall`: Deletes all Kubernetes resources tracked by the release and removes its release metadata cleanly with zero orphaned objects.

---

## Lab 6: Observability, Alerting & Dashboards

### 1. Differentiate between Prometheus and Grafana in a monitoring architecture, clearly stating the primary responsibility of each.
- **Prometheus:** A time-series metrics collection, storage, and alerting engine. It periodically **scrapes** `/metrics` HTTP endpoints (application, `node-exporter`, `cadvisor`), stores samples in its TSDB, evaluates PromQL queries, and fires alerting rules defined in `alerts.yml`.
- **Grafana:** A visualization and dashboarding platform. It connects to Prometheus (and other data sources) to query metrics via PromQL and render interactive time-series graphs, tables, and operational dashboards.

### 2. Explain how metrics, alerts, and dashboards work together to detect, notify, and diagnose slow response times and intermittent failures in production.
- **Metrics** continuously capture quantitative system and application signals (`http_requests_total`, `http_request_duration_seconds_bucket`, CPU/memory usage) at fine-grained intervals.
- **Alerts** continuously evaluate threshold/rate expressions over those metrics (e.g., p95 latency > 0.5s or `up == 0` / 5xx error rate > 0) and transition from `inactive` -> `pending` -> `firing` to notify operators immediately when SLOs degrade.
- **Dashboards** correlate throughput, latency percentiles, error rates, and container/host resource utilization side by side, enabling engineers to pinpoint whether a spike is caused by traffic surges, database/cache bottlenecks, CPU/memory saturation, or a crashed service.
