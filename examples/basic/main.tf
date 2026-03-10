terraform {
  required_version = ">= 1.0"
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.45"
    }
    tailscale = {
      source  = "tailscale/tailscale"
      version = "~> 0.17"
    }
  }
}

# Configure the Hetzner Cloud Provider
provider "hcloud" {
  token = var.hcloud_token
}

# Configure the Tailscale Provider
provider "tailscale" {
  api_key = var.tailscale_api_key
  tailnet = var.tailscale_tailnet
}

# Use the HumHub module
module "humhub" {
  source = "../../"

  # Basic configuration
  project_name   = var.project_name
  ssh_key_name = var.ssh_key_name

  # Server configuration
  server_location        = var.server_location
  app_server_type        = var.app_server_type
  database_server_type   = var.database_server_type
  redis_server_type      = var.redis_server_type



  # HumHub configuration
  humhub_version        = var.humhub_version
  humhub_admin_email    = var.humhub_admin_email
  humhub_admin_username = var.humhub_admin_username
  humhub_admin_password = var.humhub_admin_password

  # Optional features
  backup_enabled       = var.backup_enabled
  monitoring_enabled   = var.monitoring_enabled

  # Keycloak integration (optional)
  keycloak_integration = var.keycloak_integration
  keycloak_server_url  = var.keycloak_server_url
  keycloak_realm       = var.keycloak_realm
  keycloak_client_id   = var.keycloak_client_id

  # Tailscale configuration
  tailscale_api_key = var.tailscale_api_key
  tailscale_tailnet = var.tailscale_tailnet
  tailscale_username = var.tailscale_username

  tags = var.tags
}