variable "hcloud_token" {
  description = "Hetzner Cloud API token"
  type        = string
  sensitive   = true
}

variable "project_name" {
  description = "Name of the project, used as prefix for resources"
  type        = string
  default     = "humhub-example"
}

variable "ssh_key_name" {
  description = "Name of existing SSH key in Hetzner Cloud for server access"
  type        = string
}

variable "server_location" {
  description = "Hetzner Cloud location for servers"
  type        = string
  default     = "nbg1"
}

variable "app_server_type" {
  description = "Server type for the application server"
  type        = string
  default     = "cx21"
}

variable "database_server_type" {
  description = "Server type for the database server"
  type        = string
  default     = "cx21"
}

variable "redis_server_type" {
  description = "Server type for the Redis server"
  type        = string
  default     = "cx11"
}



variable "humhub_version" {
  description = "Version of HumHub to install"
  type        = string
  default     = "1.15"
}

variable "humhub_admin_email" {
  description = "Email address for the HumHub admin user"
  type        = string
  default     = "admin@example.com"
}

variable "humhub_admin_username" {
  description = "Username for the HumHub admin user"
  type        = string
  default     = "admin"
}

variable "humhub_admin_password" {
  description = "Password for the HumHub admin user"
  type        = string
  default     = ""
  sensitive   = true
}


variable "backup_enabled" {
  description = "Whether to enable automated backups"
  type        = bool
  default     = true
}

variable "monitoring_enabled" {
  description = "Whether to enable monitoring with Prometheus/Grafana"
  type        = bool
  default     = false
}

variable "keycloak_integration" {
  description = "Whether to prepare for Keycloak SSO integration"
  type        = bool
  default     = false
}

variable "keycloak_server_url" {
  description = "Keycloak server URL for SSO integration"
  type        = string
  default     = ""
}

variable "keycloak_realm" {
  description = "Keycloak realm for SSO integration"
  type        = string
  default     = "humhub"
}

variable "keycloak_client_id" {
  description = "Keycloak client ID for SSO integration"
  type        = string
  default     = "humhub"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "example"
    Project     = "humhub"
  }
}

variable "tailscale_api_key" {
  description = "Tailscale API key for device management (required for automatic cleanup on destroy)"
  type        = string
  sensitive   = true
}

variable "tailscale_tailnet" {
  description = "Tailscale tailnet name (e.g., 'example.com' or 'user@domain.com')"
  type        = string
}

variable "tailscale_username" {
  description = "Username for the created user on Tailscale servers"
  type        = string
  default     = "sprantic"
}