data "hcloud_ssh_key" "mykey" {
  name = var.ssh_key_name
}


# Package Ansible playbooks
data "archive_file" "ansible_package" {
  type        = "zip"
  source_dir  = "${path.module}/ansible"
  output_path = "${path.module}/packaged/humhub-ansible.zip"
}

# Base64 encode the Ansible package for cloud-init
locals {
  ansible_zip_base64 = data.archive_file.ansible_package.output_path != "" ? filebase64(data.archive_file.ansible_package.output_path) : ""
}

# Random password for database
resource "random_password" "db_password" {
  length  = 16
  special = true
}

# Database Server (only created when not in single server mode)
module "database_server" {
  count  = var.single_server_mode ? 0 : 1
  source = "../../modules/terraform-hcloud-tailscale-server"

  server_name       = "${var.project_name}-database"
  image            = var.server_image
  server_type      = var.database_server_type
  location         = var.server_location
  ssh_keys         = [var.ssh_key_name]
  override_cloudinit = true
  username         = var.tailscale_username
  tailscale_api_key = var.tailscale_api_key
  tailscale_tailnet = var.tailscale_tailnet


  runcmd = templatefile("${path.module}/cloud-init/database.yml", {
    server_name                   = "${var.project_name}-database"
    username                      = var.tailscale_username
    ssh_public_key                = data.hcloud_ssh_key.mykey.public_key
    db_password                   = random_password.db_password.result
    mysql_innodb_buffer_pool_size = var.mysql_innodb_buffer_pool_size
    ansible_zip_content           = local.ansible_zip_base64
  })
}

# Redis Server
module "redis_server" {
  source = "../../modules/terraform-hcloud-tailscale-server"

  server_name       = "${var.project_name}-redis"
  image            = var.server_image
  server_type      = var.redis_server_type
  location         = var.server_location
  ssh_keys         = [var.ssh_key_name]
  override_cloudinit = true
  username         = var.tailscale_username
  tailscale_api_key = var.tailscale_api_key
  tailscale_tailnet = var.tailscale_tailnet


  runcmd = templatefile("${path.module}/cloud-init/redis-simple.yml", {
    server_name                   = "${var.project_name}-database"
    username                      = var.tailscale_username
    ssh_public_key                = data.hcloud_ssh_key.mykey.public_key
    redis_maxmemory = var.redis_maxmemory
  })
}

# Application Server (includes database when in single server mode)


module "app_server" {
  source = "../../modules/terraform-hcloud-tailscale-server"

  server_name       = "${var.project_name}-app"
  server_type      = var.app_server_type
  image            = var.server_image
  location         = var.server_location
  ssh_keys         = [var.ssh_key_name,"ssh_re"]
  override_cloudinit = true
  username         = var.tailscale_username
  tailscale_api_key = var.tailscale_api_key
  tailscale_tailnet = var.tailscale_tailnet


  runcmd = var.single_server_mode ? templatefile("${path.module}/cloud-init/app-database.yml", {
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

  depends_on = [
    module.database_server,
    module.redis_server
  ]
}

