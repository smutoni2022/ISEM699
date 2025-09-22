locals {
  name = var.app_name

  labels = {
    "app.kubernetes.io/name"      = local.name
    "app.kubernetes.io/instance"  = var.release
    "app.kubernetes.io/managed-by"= "terraform"
  }

  selector_labels = {
    "app.kubernetes.io/name"     = local.name
    "app.kubernetes.io/instance" = var.release
  }
}


# -------------------------
# NGINX ConfigMap (adds /ready endpoint)
# -------------------------
resource "kubernetes_config_map" "nginx_conf" {
  metadata {
    name      = "${var.release}-${local.name}-nginx-conf"
    namespace = var.namespace
    labels    = local.labels
  }

  data = {
    "nginx.conf" = <<-EOT
      user  nginx;
      worker_processes  auto;
      error_log  /var/log/nginx/error.log warn;
      pid        /var/run/nginx.pid;

      events { worker_connections 1024; }

      http {
        include       /etc/nginx/mime.types;
        default_type  application/octet-stream;
        sendfile      on;
        keepalive_timeout 65;

        server {
          listen 80;

          # Lightweight readiness endpoint
          location = /ready {
            add_header Content-Type text/plain;
            return 200 'ok';
          }

          # Basic root path (optional demo)
          location / {
            return 200 'nginx up';
          }
        }
      }
    EOT
  }
}

# -------------------------
# NGINX Deployment
# -------------------------
resource "kubernetes_deployment" "nginx" {
  metadata {
    name      = "${var.release}-${local.name}-nginx"
    namespace = var.namespace
    labels    = merge(local.labels, { "component" = "nginx" })
  }

  spec {
    replicas = var.nginx_replicas

    selector {
      match_labels = merge(local.selector_labels, { "component" = "nginx" })
    }

    template {
      metadata {
        labels = merge(local.selector_labels, { "component" = "nginx" })
      }

      spec {
        container {
          name  = "nginx"
          image = var.nginx_image

          port {
            container_port = 80
          }

          readiness_probe {
            http_get {
              path = "/ready"
              port = 80
            }
            initial_delay_seconds = 1
            period_seconds        = 2
            failure_threshold     = 3
          }

          liveness_probe {
            http_get {
              path = "/"
              port = 80
            }
            initial_delay_seconds = 5
            period_seconds        = 10
          }

          resources {
            requests = {
              cpu    = var.nginx_requests_cpu
              memory = var.nginx_requests_memory
            }
            limits = {
              cpu    = var.nginx_limits_cpu
              memory = var.nginx_limits_memory
            }
          }

          volume_mount {
            name       = "nginx-conf"
            mount_path = "/etc/nginx/nginx.conf"
            sub_path   = "nginx.conf"
          }
        }

        volume {
          name = "nginx-conf"
          config_map {
            name = kubernetes_config_map.nginx_conf.metadata[0].name
            items {
              key  = "nginx.conf"
              path = "nginx.conf"
            }
          }
        }
      }
    }
  }
}

# -------------------------
# NGINX Service
# -------------------------
resource "kubernetes_service" "nginx" {
  metadata {
    name      = "${var.release}-${local.name}-nginx"
    namespace = var.namespace
    labels    = local.labels
  }

  spec {
    selector = merge(local.selector_labels, { "component" = "nginx" })

    port {
      port        = var.nginx_service_port
      target_port = 80
    }

    type = var.nginx_service_type
  }
}

# -------------------------
# HPA for NGINX (autoscaling/v2)
# -------------------------
resource "kubernetes_horizontal_pod_autoscaler_v2" "nginx" {
  metadata {
    name      = "${var.release}-${local.name}-nginx"
    namespace = var.namespace
    labels    = local.labels
  }

  spec {
    min_replicas = var.nginx_hpa_min
    max_replicas = var.nginx_hpa_max

    scale_target_ref {
      api_version = "apps/v1"
      kind        = "Deployment"
      name        = kubernetes_deployment.nginx.metadata[0].name
    }

    metric {
      type = "Resource"
      resource {
        name = "cpu"
        target {
          type                = "Utilization"
          average_utilization = var.nginx_hpa_target_cpu
        }
      }
    }
  }
}

# -------------------------
# Redis Deployment
# -------------------------
resource "kubernetes_deployment" "redis" {
  metadata {
    name      = "${var.release}-${local.name}-redis"
    namespace = var.namespace
    labels    = merge(local.labels, { "component" = "redis" })
  }

  spec {
    replicas = var.redis_replicas

    selector {
      match_labels = merge(local.selector_labels, { "component" = "redis" })
    }

    template {
      metadata {
        labels = merge(local.selector_labels, { "component" = "redis" })
      }

      spec {
        container {
          name  = "redis"
          image = var.redis_image

          port {
            container_port = 6379
          }

          readiness_probe {
            tcp_socket {
              port = 6379
            }
          }

          liveness_probe {
            tcp_socket {
              port = 6379
            }
            initial_delay_seconds = 10
            period_seconds        = 10
          }

          resources {
            requests = {
              cpu    = var.redis_requests_cpu
              memory = var.redis_requests_memory
            }
            limits = {
              cpu    = var.redis_limits_cpu
              memory = var.redis_limits_memory
            }
          }
        }
      }
    }
  }
}

# -------------------------
# Redis Service
# -------------------------
resource "kubernetes_service" "redis" {
  metadata {
    name      = "${var.release}-${local.name}-redis"
    namespace = var.namespace
    labels    = local.labels
  }

  spec {
    selector = merge(local.selector_labels, { "component" = "redis" })

    port {
      port        = var.redis_service_port
      target_port = 6379
    }

    type = var.redis_service_type
  }
}
