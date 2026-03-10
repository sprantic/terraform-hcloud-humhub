# Configure the Hetzner Cloud Provider
provider "hcloud" {
  token = var.hcloud_token
}

# Configure the Tailscale Provider
provider "tailscale" {
  api_key = var.tailscale_api_key
  tailnet = var.tailscale_tailnet
}

# Deploy HumHub for Sprantic with SSL
module "humhub_sprantic" {
  source = "../../"

  # Project configuration
  project_name   = "sprantic-humhub"
  ssh_key_name = var.ssh_key_name

  # Server configuration - Production sizing
  server_location        = "nbg1"  # Nuremberg, Germany
  app_server_type        = "cpx31"  # 2 vCPUs, 8 GB RAM
  database_server_type   = "cpx31"  # 2 vCPUs, 8 GB RAM
  redis_server_type      = "cpx21"  # 2 vCPUs, 4 GB RAM



  # HumHub configuration
  humhub_version        = "1.15"
  humhub_admin_email    = "admin@sprantic.ai"
  humhub_admin_username = "admin"
  humhub_admin_password = var.humhub_admin_password

  # Production features
  backup_enabled       = true
  monitoring_enabled   = true

  # Performance tuning
  php_version                   = "8.1"
  nginx_worker_processes        = 4
  mysql_innodb_buffer_pool_size = "512M"
  redis_maxmemory              = "512mb"

  # Future Keycloak integration
  keycloak_integration = false  # Enable when ready

  # Use single server mode to reduce server count and avoid IP limits
  single_server_mode = true
  
  # Tailscale configuration
  tailscale_api_key = var.tailscale_api_key
  tailscale_tailnet = var.tailscale_tailnet
  tailscale_username = "admin"
  
  # Note: All servers are now accessible via Tailscale network only
  # No need for public IPs except for web traffic

  tags = {
    Environment = "production"
    Project     = "humhub-sprantic"
    Domain      = "humhub.sprantic.ai"
    Owner       = "sprantic"
    Network     = "tailscale"
  }
}