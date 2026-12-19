# The Whisper Room relay: one always-on Lightsail instance in Mumbai.
# It holds WebSocket connections and its seat map in memory, so it must be a single long-lived server.

resource "aws_lightsail_instance" "relay" {
  name              = "${var.project_name}-relay"
  availability_zone = var.availability_zone
  blueprint_id      = var.blueprint_id
  bundle_id         = var.bundle_id
  ip_address_type   = "dualstack"

  # First boot only: your optional SSH key. Swap, updates and the app are set up by Ansible.
  user_data = templatefile("${path.module}/bootstrap.sh", {
    ssh_public_key = var.ssh_public_key
  })

  tags = {
    project = var.project_name
  }

  # Lightsail only runs user data on first boot, and changing it would rebuild the server; edits apply to new instances only.
  lifecycle {
    ignore_changes = [user_data]
  }
}

# A fixed public IPv4, so DNS and Caddy's certificate survive a restart. Free while attached.
resource "aws_lightsail_static_ip" "relay" {
  name = "${var.project_name}-relay-ip"
}

resource "aws_lightsail_static_ip_attachment" "relay" {
  static_ip_name = aws_lightsail_static_ip.relay.name
  instance_name  = aws_lightsail_instance.relay.name
}

# Firewall: SSH for you, HTTP for Caddy's certificate challenge and redirect, HTTPS/WSS for everyone.
resource "aws_lightsail_instance_public_ports" "relay" {
  instance_name = aws_lightsail_instance.relay.name

  port_info {
    protocol  = "tcp"
    from_port = 22
    to_port   = 22
    cidrs     = var.ssh_allowed_cidrs
  }

  port_info {
    protocol   = "tcp"
    from_port  = 80
    to_port    = 80
    cidrs      = ["0.0.0.0/0"]
    ipv6_cidrs = ["::/0"]
  }

  port_info {
    protocol   = "tcp"
    from_port  = 443
    to_port    = 443
    cidrs      = ["0.0.0.0/0"]
    ipv6_cidrs = ["::/0"]
  }
}
