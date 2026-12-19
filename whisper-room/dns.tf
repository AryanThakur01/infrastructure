# The aryanthakur.dev zone belongs to the portfolio-aryan project; here it is only looked up.
data "aws_route53_zone" "main" {
  name = var.dns_zone
}

# The web app and the relay live on the same instance; Caddy tells them apart by name.
resource "aws_route53_record" "web" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.web_hostname
  type    = "A"
  ttl     = 300
  records = [aws_lightsail_static_ip.relay.ip_address]
}

resource "aws_route53_record" "web_aaaa" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.web_hostname
  type    = "AAAA"
  ttl     = 300
  records = aws_lightsail_instance.relay.ipv6_addresses
}

resource "aws_route53_record" "relay" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.relay_hostname
  type    = "A"
  ttl     = 300
  records = [aws_lightsail_static_ip.relay.ip_address]
}

resource "aws_route53_record" "relay_aaaa" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.relay_hostname
  type    = "AAAA"
  ttl     = 300
  records = aws_lightsail_instance.relay.ipv6_addresses
}
