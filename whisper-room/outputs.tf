output "relay_ipv4" {
  description = "The relay's static public IPv4"
  value       = aws_lightsail_static_ip.relay.ip_address
}

output "relay_ipv6" {
  description = "The relay's public IPv6"
  value       = aws_lightsail_instance.relay.ipv6_addresses
}

output "web_hostname" {
  description = "Where the web app will answer once Caddy is set up"
  value       = var.web_hostname
}

output "relay_hostname" {
  description = "Where the relay will answer once Caddy is set up"
  value       = var.relay_hostname
}

output "ssh_command" {
  description = "Log in from your terminal (needs ssh_public_key); otherwise use Connect using SSH in the Lightsail console"
  value       = "ssh ubuntu@${aws_lightsail_static_ip.relay.ip_address}"
}
