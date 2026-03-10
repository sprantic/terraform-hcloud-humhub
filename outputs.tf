output "app_server_ip" {
  description = "Public IP address of the application server"
  value       = module.app_server.ip_address
}

output "app_server_tailscale_ip" {
  description = "Tailscale IP address of the application server"
  value       = module.app_server.ip_address
}

output "database_server_ip" {
  description = "Public IP address of the database server (null in single server mode)"
  value       = var.single_server_mode ? null : (length(module.database_server) > 0 ? module.database_server[0].ip_address : null)
}

output "database_server_tailscale_ip" {
  description = "Tailscale IP address of the database server (app server IP in single server mode)"
  value       = var.single_server_mode ? module.app_server.ip_address : (length(module.database_server) > 0 ? module.database_server[0].ip_address : null)
}

output "redis_server_ip" {
  description = "Public IP address of the Redis server"
  value       = module.redis_server.ip_address
}

output "redis_server_tailscale_ip" {
  description = "Tailscale IP address of the Redis server"
  value       = module.redis_server.ip_address
}

output "database_password" {
  description = "Generated database password"
  value       = random_password.db_password.result
  sensitive   = true
}

output "humhub_url" {
  description = "URL to access HumHub via Tailscale"
  value       = "http://${var.project_name}-app"
}


output "connection_info" {
  description = "Connection information for the servers via Tailscale"
  value = {
    app_ssh      = "ssh ${var.tailscale_username}@${var.project_name}-app"
    database_ssh = var.single_server_mode ? "ssh ${var.tailscale_username}@${var.project_name}-app (same as app)" : "ssh ${var.tailscale_username}@${var.project_name}-database"
    redis_ssh    = "ssh ${var.tailscale_username}@${var.project_name}-redis"
    note         = "All servers are accessible via Tailscale network using server names"
  }
}

output "service_endpoints" {
  description = "Internal service endpoints via Tailscale"
  value = {
    mysql_host = var.single_server_mode ? "${var.project_name}-app" : "${var.project_name}-database"
    mysql_port = 3306
    redis_host = "${var.project_name}-redis"
    redis_port = 6379
  }
  sensitive = false
}

output "tailscale_info" {
  description = "Tailscale network information"
  value = {
    tailnet = var.tailscale_tailnet
    username = var.tailscale_username
    note = "All servers are connected to Tailscale network for secure access"
  }
}

output "backup_info" {
  description = "Backup configuration information"
  value = var.backup_enabled ? {
    enabled         = true
    retention_days  = var.backup_retention_days
    backup_location = "/opt/humhub-backups"
  } : {
    enabled = false
  }
}

output "monitoring_info" {
  description = "Monitoring configuration information"
  value = var.monitoring_enabled ? {
    enabled            = true
    prometheus_port    = 9090
    grafana_port       = 3000
    node_exporter_port = 9100
  } : {
    enabled            = false
    prometheus_port    = null
    grafana_port       = null
    node_exporter_port = null
  }
}

output "keycloak_integration_info" {
  description = "Keycloak integration configuration"
  value = var.keycloak_integration ? {
    enabled     = true
    server_url  = var.keycloak_server_url
    realm       = var.keycloak_realm
    client_id   = var.keycloak_client_id
  } : {
    enabled = false
  }
  sensitive = false
}

output "runcmd" {
  value = var.single_server_mode ? templatefile("${path.module}/cloud-init/app-database.yml", {
    server_name                   = "${var.project_name}-database"
    username                      = var.tailscale_username
    ssh_public_key                = data.hcloud_ssh_key.mykey.public_key
    db_password                   = random_password.db_password.result
    mysql_innodb_buffer_pool_size = var.mysql_innodb_buffer_pool_size
    redis_host                    = "${var.project_name}-redis"
    php_version                   = var.php_version
    humhub_version                = var.humhub_version
    nginx_worker_processes        = var.nginx_worker_processes
    humhub_admin_email            = var.humhub_admin_email
    humhub_admin_username         = var.humhub_admin_username
    humhub_admin_password         = var.humhub_admin_password != "" ? var.humhub_admin_password : random_password.db_password.result
    keycloak_integration          = var.keycloak_integration
    keycloak_server_url           = var.keycloak_server_url
    keycloak_realm                = var.keycloak_realm
    keycloak_client_id            = var.keycloak_client_id
    ansible_zip_content           = local.ansible_zip_base64
  }) : templatefile("${path.module}/cloud-init/app.yml", {
    server_name                   = "${var.project_name}-database"
    username                      = var.tailscale_username
    ssh_public_key                = data.hcloud_ssh_key.mykey.public_key
    db_host                = "${var.project_name}-database"
    db_password            = random_password.db_password.result
    redis_host             = "${var.project_name}-redis"
    php_version            = var.php_version
    humhub_version         = var.humhub_version
    nginx_worker_processes = var.nginx_worker_processes
    humhub_admin_email     = var.humhub_admin_email
    humhub_admin_username  = var.humhub_admin_username
    humhub_admin_password  = var.humhub_admin_password != "" ? var.humhub_admin_password : random_password.db_password.result
    keycloak_integration   = var.keycloak_integration
    keycloak_server_url    = var.keycloak_server_url
    keycloak_realm         = var.keycloak_realm
    keycloak_client_id     = var.keycloak_client_id
    ansible_zip_content    = local.ansible_zip_base64
  })
}