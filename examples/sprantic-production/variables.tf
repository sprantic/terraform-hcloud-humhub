variable "hcloud_token" {
  description = "Hetzner Cloud API token"
  type        = string
  sensitive   = true
}

variable "ssh_key_name" {
  description = "Name of existing SSH key in Hetzner Cloud for server access"
  type        = string
}

variable "humhub_admin_password" {
  description = "Password for the HumHub admin user"
  type        = string
  sensitive   = true
}

variable "allowed_ssh_ips" {
  description = "List of IP addresses allowed to SSH to servers (deprecated with Tailscale)"
  type        = list(string)
  default     = ["0.0.0.0/0"]  # Not used with Tailscale, kept for compatibility
}

variable "tailscale_api_key" {
  description = "Tailscale API key for device management (required for automatic cleanup on destroy)"
  type        = string
  sensitive   = true
}

variable "tailscale_tailnet" {
  description = "Tailscale tailnet name (e.g., 'sprantic.ai' or 'user@domain.com')"
  type        = string
}