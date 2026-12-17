# Verification Screenshots (Labs 1–6)

All terminal and live UI screenshots captured against the running local environment (`verify.sh` full suite score: **38 / 38 passed — 100%**).

- **Full End-to-End Scorecard:** [`00-full-verification-scorecard.png`](./00-full-verification-scorecard.png)

## Lab 1 — Docker Compose, Bridge Network & Nginx Reverse Proxy
- [`lab1/01-compose-ps-and-network.png`](./lab1/01-compose-ps-and-network.png) — `docker compose ps`, `docker network inspect ssed-ese-mock_app-net`, `nginx -t`, `curl -sI http://127.0.0.1:80`, and `verify.sh --suite lab1`
- [`lab1/02-taskflow-ui-nginx.png`](./lab1/02-taskflow-ui-nginx.png) — Live TaskFlow web UI served via Nginx (`http://127.0.0.1:80`)

## Lab 2 — Local Container Registry & Ubuntu VM Deployment
- [`lab2/01-registry-and-vm-status.png`](./lab2/01-registry-and-vm-status.png) — Local registry catalog (`localhost:5000`), tagged images, VM `ufw status` & `docker ps`, and `verify.sh --suite lab2`
- [`lab2/02-taskflow-ui-vm.png`](./lab2/02-taskflow-ui-vm.png) — Live TaskFlow web UI served from the Ubuntu VM (`http://192.168.56.20:80`)

## Lab 3 — Infrastructure Provisioning as Code (Terraform)
- [`lab3/01-terraform-state-plan-output.png`](./lab3/01-terraform-state-plan-output.png) — `terraform state list`, `terraform output`, `terraform plan -detailed-exitcode`, and `verify.sh --suite lab3`
- [`lab3/02-taskflow-ui-terraform.png`](./lab3/02-taskflow-ui-terraform.png) — Live TaskFlow web UI provisioned by Terraform (`http://localhost:8082`)

## Lab 4 — Kubernetes Orchestration (Deployment, Service & Self-Healing)
- [`lab4/01-k8s-pods-svc-chaos.png`](./lab4/01-k8s-pods-svc-chaos.png) — `kubectl get deployments,pods,svc,endpoints -o wide` and `verify.sh --suite lab4 --allow-destructive`
- [`lab4/02-taskflow-ui-k8s.png`](./lab4/02-taskflow-ui-k8s.png) — Live TaskFlow web UI served through Kubernetes `ssed-frontend-svc`

## Lab 5 — Application Release Management with Helm Charts
- [`lab5/01-helm-lifecycle-and-verify.png`](./lab5/01-helm-lifecycle-and-verify.png) — `helm lint --strict ./helm/ssed-makeup` and full `install` / `upgrade` / `rollback` / `uninstall` verification (`verify.sh --suite lab5 --allow-destructive -v`)
- [`lab5/02-taskflow-ui-helm-v2.png`](./lab5/02-taskflow-ui-helm-v2.png) — Live TaskFlow web UI deployed from the Helm chart (`image.tag=2.0.0`)

## Lab 6 — Observability, Alerting & Dashboards (Prometheus & Grafana)
- [`lab6/01-prometheus-targets-ui.png`](./lab6/01-prometheus-targets-ui.png) — Prometheus Targets UI (`http://localhost:9090/targets`) showing all 4 targets `UP`
- [`lab6/02-prometheus-alerts-ui.png`](./lab6/02-prometheus-alerts-ui.png) — Prometheus Alerts UI (`http://localhost:9090/alerts`) showing configured latency & downtime/error rules
- [`lab6/03-grafana-dashboard-ui.png`](./lab6/03-grafana-dashboard-ui.png) — Grafana 4-panel `TaskFlow Observability Dashboard` with live PromQL metrics (`http://localhost:3030`)
- [`lab6/04-observability-verify.png`](./lab6/04-observability-verify.png) — Monitoring `docker compose ps`, Prometheus targets/rules API queries, and `verify.sh --suite lab6`
