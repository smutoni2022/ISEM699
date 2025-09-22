variable "namespace"  { 
  type    = string 
  default = "default"
}

variable "release"    {
  type    = string
  default = "bench"
}

variable "app_name"   {
  type    = string
  default = "nginx-redis"
}

# ----------------
# NGINX
# ----------------
variable "nginx_image" {
  type    = string
  default = "nginx:1.25"
}

variable "nginx_replicas" {
  type    = number
  default = 2
}

variable "nginx_service_type" {
  type    = string
  default = "ClusterIP"
}

variable "nginx_service_port" {
  type    = number
  default = 80
}

variable "nginx_requests_cpu" {
  type    = string
  default = "100m"
}

variable "nginx_requests_memory" {
  type    = string
  default = "64Mi"
}

variable "nginx_limits_cpu" {
  type    = string
  default = "500m"
}

variable "nginx_limits_memory" {
  type    = string
  default = "128Mi"
}

# ----------------
# HPA
# ----------------
variable "nginx_hpa_min" {
  type    = number
  default = 2
}

variable "nginx_hpa_max" {
  type    = number
  default = 5
}

variable "nginx_hpa_target_cpu" {
  type    = number
  default = 60
}

# ----------------
# REDIS
# ----------------
variable "redis_image" {
  type    = string
  default = "redis:7.0"
}

variable "redis_replicas" {
  type    = number
  default = 1
}

variable "redis_service_type" {
  type    = string
  default = "ClusterIP"
}

variable "redis_service_port" {
  type    = number
  default = 6379
}

variable "redis_requests_cpu" {
  type    = string
  default = "50m"
}

variable "redis_requests_memory" {
  type    = string
  default = "64Mi"
}

variable "redis_limits_cpu" {
  type    = string
  default = "200m"
}

variable "redis_limits_memory" {
  type    = string
  default = "256Mi"
}
