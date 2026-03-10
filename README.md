# Terraform HumHub Module for Hetzner Cloud with Tailscale

This Terraform module creates a complete HumHub social network platform on Hetzner Cloud infrastructure with Tailscale networking for secure, private access.

## Architecture

The module deploys a three-tier architecture accessible only via Tailscale:

- **Application Server**: Runs HumHub with NGINX and PHP-FPM
- **Database Server**: Dedicated MySQL server for data storage (optional, can be combined with app server)
- **Redis Server**: Provides caching and session storage
- **Tailscale Network**: Secure mesh networking for all servers
- **Private Network**: Additional layer of security between servers

## Features

- ✅ **Tailscale Integration**: All servers automatically join your Tailscale network
- ✅ **Multi-server Architecture**: Separate application, database, and cache servers
- ✅ **Automated Installation**: Uses Ansible playbooks deployed via cloud-init
- ✅ **Security Hardened**: No public internet access, Tailscale-only connectivity
- ✅ **Backup System**: Automated daily backups for database and application
- ✅ **Monitoring Ready**: Optional Prometheus/Grafana integration
- ✅ **Keycloak SSO**: Prepared for single sign-on integration
- ✅ **Scalable**: Easy to adjust server sizes

## Quick Start

```hcl
module "humhub" {
  source = "github.com/your-org/terraform-hcloud-humhub"

  project_name = "my-humhub"
  ssh_key_name = "my-existing-ssh-key"
  
  # Tailscale configuration
  tailscale_api_key = var.tailscale_api_key
  tailscale_tailnet = "your-tailnet.ts.net"
}
```

## Prerequisites

### SSH Key Setup

Before using this module, you need to create an SSH key in the Hetzner Cloud Console:

1. **Generate SSH Key** (if you don't have one):
   ```bash
   ssh-keygen -t rsa -b 4096 -C "your_email@example.com"
   ```

2. **Add SSH Key to Hetzner Cloud**:
   - Go to [Hetzner Cloud Console](https://console.hetzner.cloud/)
   - Navigate to "SSH Keys" in the sidebar
   - Click "Add SSH Key"
   - Paste your public key content (from `cat ~/.ssh/id_rsa.pub`)
   - Give it a descriptive name (e.g., "my-humhub-key")

3. **Reference the SSH Key** in your Terraform configuration:
   ```hcl
   ssh_key_name = "my-humhub-key"  # Use the name you gave it in step 2
   ```

### Tailscale Setup

1. **Create Tailscale Account**: Sign up at [tailscale.com](https://tailscale.com)
2. **Generate API Key**: 
   - Go to [Tailscale Admin Console](https://login.tailscale.com/admin/settings/keys)
   - Create an API key with device management permissions
3. **Get Your Tailnet Name**: Found in your Tailscale admin console URL

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| hcloud | ~> 1.45 |
| tailscale | ~> 0.17 |
| random | ~> 3.1 |
| archive | ~> 2.4 |

## Providers

| Name | Version |
|------|---------|
| hcloud | ~> 1.45 |
| tailscale | ~> 0.17 |
| random | ~> 3.1 |
| archive | ~> 2.4 |

## Resources Created

- 2-3x Hetzner Cloud servers (app, database, redis - or app+database combined in single server mode)
- 1x Private network with subnet
- Tailscale devices for each server
- Automatic Tailscale device cleanup on destroy

## Usage Examples

### Basic Deployment

```hcl
module "humhub" {
  source = "./terraform-hcloud-humhub"

  project_name = "humhub-prod"
  ssh_key_name = "my-production-key"
  
  # Tailscale configuration
  tailscale_api_key = var.tailscale_api_key
  tailscale_tailnet = "company.ts.net"
  
  # Server configuration
  app_server_type      = "cx21"
  database_server_type = "cx21"
  redis_server_type    = "cx11"
}
```

### Single Server Mode (Reduced Cost)

```hcl
module "humhub" {
  source = "./terraform-hcloud-humhub"

  project_name = "humhub-small"
  ssh_key_name = "my-production-key"
  
  # Tailscale configuration
  tailscale_api_key = var.tailscale_api_key
  tailscale_tailnet = "company.ts.net"
  
  # Enable single server mode (app + database on same server)
  single_server_mode = true
  
  # Only need 2 servers instead of 3
  app_server_type   = "cx21"  # Runs both app and database
  redis_server_type = "cx11"  # Separate Redis server
}
```

### Production with Monitoring

```hcl
module "humhub" {
  source = "./terraform-hcloud-humhub"

  project_name = "humhub-prod"
  ssh_key_name = "my-production-key"
  
  # Tailscale configuration
  tailscale_api_key = var.tailscale_api_key
  tailscale_tailnet = "company.ts.net"
  tailscale_username = "admin"
  
  # Monitoring
  monitoring_enabled = true
  
  # Larger servers for production
  app_server_type      = "cx31"
  database_server_type = "cx31"
  redis_server_type    = "cx21"
}
```

### With Keycloak SSO

```hcl
module "humhub" {
  source = "./terraform-hcloud-humhub"

  project_name = "humhub-sso"
  ssh_key_name = "my-sso-key"
  
  # Tailscale configuration
  tailscale_api_key = var.tailscale_api_key
  tailscale_tailnet = "company.ts.net"
  
  # Keycloak integration
  keycloak_integration = true
  keycloak_server_url  = "https://auth.company.com"
  keycloak_realm       = "company"
  keycloak_client_id   = "humhub"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| project_name | Name of the project, used as prefix for resources | `string` | `"humhub"` | no |
| ssh_key_name | Name of existing SSH key in Hetzner Cloud for server access | `string` | n/a | yes |
| tailscale_api_key | Tailscale API key for device management | `string` | n/a | yes |
| tailscale_tailnet | Tailscale tailnet name | `string` | n/a | yes |
| tailscale_username | Username for the created user on Tailscale servers | `string` | `"sprantic"` | no |
| server_image | Server image to use for all instances | `string` | `"ubuntu-22.04"` | no |
| server_location | Hetzner Cloud location for servers | `string` | `"nbg1"` | no |
| app_server_type | Server type for the application server | `string` | `"cx21"` | no |
| database_server_type | Server type for the database server | `string` | `"cx21"` | no |
| redis_server_type | Server type for the Redis server | `string` | `"cx11"` | no |
| domain_name | Domain name for the HumHub installation (optional) | `string` | `""` | no |
| humhub_version | Version of HumHub to install | `string` | `"1.15"` | no |
| backup_enabled | Whether to enable automated backups | `bool` | `true` | no |
| monitoring_enabled | Whether to enable monitoring with Prometheus/Grafana | `bool` | `false` | no |
| keycloak_integration | Whether to prepare for Keycloak SSO integration | `bool` | `false` | no |
| single_server_mode | Deploy app and database on the same server (reduces server count from 3 to 2) | `bool` | `false` | no |

## Outputs

| Name | Description |
|------|-------------|
| humhub_url | URL to access HumHub via Tailscale |
| humhub_public_url | Public URL to access HumHub (if domain configured) |
| app_server_ip | Public IP address of the application server |
| app_server_tailscale_ip | Tailscale IP address of the application server |
| database_server_tailscale_ip | Tailscale IP address of the database server |
| redis_server_tailscale_ip | Tailscale IP address of the Redis server |
| connection_info | SSH connection information for the servers via Tailscale |
| database_password | Generated database password (sensitive) |
| service_endpoints | Internal service endpoints via Tailscale |
| tailscale_info | Tailscale network information |

## Post-Deployment

### Initial Setup

1. **Install Tailscale** on your local machine if not already installed
2. **Access HumHub**: Navigate to `http://<project-name>-app` in your browser
3. **Complete Setup**: Follow the HumHub installation wizard
4. **Configure Community**: Set up your social network settings

### SSH Access via Tailscale

```bash
# Application server
ssh <tailscale_username>@<project-name>-app

# Database server (if not in single server mode)
ssh <tailscale_username>@<project-name>-database

# Redis server
ssh <tailscale_username>@<project-name>-redis
```

### Backup Management

Automated backups are stored in `/opt/humhub-backups/` on each server:
- Database backups: Daily at 2:00 AM
- Application backups: Daily at 3:00 AM
- Redis backups: Daily at 2:30 AM

### Monitoring (if enabled)

Access via Tailscale network:
- **Prometheus**: `http://<project-name>-app:9090`
- **Grafana**: `http://<project-name>-app:3000`
- **Node Exporter**: Port 9100 on all servers

## Security Considerations

- All servers are accessible only via Tailscale network
- No public internet access to servers (except for package updates)
- Firewall rules are optimized for Tailscale connectivity
- SSH access is handled through Tailscale SSH
- Automatic device cleanup prevents orphaned Tailscale entries
- Regular security updates via automated patching

## Cost Estimation

Approximate monthly costs (EUR):
- **Basic Setup** (3 servers: cx11 + 2x cx21): ~€20.57
- **Single Server Mode** (2 servers: cx21 + cx11): ~€13.72
- **Production Setup** (3 servers: cx21 + 2x cx31): ~€41.14
- **Production Single Server** (2 servers: cx31 + cx21): ~€27.43
- **Network Traffic**: Usually free within limits

**Note**: Single server mode reduces costs by ~33% by combining app and database on one server.

## Troubleshooting

### Common Issues

1. **Cloud-init failures**: Check `/var/log/cloud-init-output.log`
2. **Ansible errors**: Review `/opt/ansible-setup.sh` execution
3. **Service issues**: Use `systemctl status <service>`
4. **Tailscale connectivity**: Check `tailscale status` on servers
5. **Network connectivity**: Verify Tailscale network and private IPs

### Useful Commands

```bash
# Check installation progress
tail -f /var/log/cloud-init-output.log

# Verify services
systemctl status nginx php8.1-fpm mysql redis tailscaled

# Check HumHub logs
tail -f /var/www/humhub/protected/runtime/logs/app.log

# Test database connection via Tailscale
mysql -h <project-name>-database -u humhub -p

# Check Tailscale status
tailscale status
```

## Tailscale Network Benefits

- **Zero-config networking**: Servers automatically discover each other
- **End-to-end encryption**: All traffic is encrypted by default
- **NAT traversal**: Works behind firewalls and NAT
- **Access control**: Fine-grained permissions via Tailscale ACLs
- **Audit logging**: Complete visibility into network access
- **Cross-platform**: Access from any device with Tailscale installed

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This module is licensed under the MIT License. See [LICENSE](LICENSE) for details.

## References

- [HumHub Documentation](https://docs.humhub.org/)
- [HumHub Server Setup](https://docs.humhub.org/docs/admin/server-setup)
- [HumHub Installation](https://docs.humhub.org/docs/admin/installation)
- [HumHub Requirements](https://docs.humhub.org/docs/admin/requirements)
- [Hetzner Cloud Documentation](https://docs.hetzner.cloud/)
- [Tailscale Documentation](https://tailscale.com/kb/)
- [Terraform Tailscale Provider](https://registry.terraform.io/providers/tailscale/tailscale/latest/docs)
- [Keycloak Integration](https://github.com/cuzy-app/auth-keycloak)
