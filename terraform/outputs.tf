output "server_public_ips" {
  description = "Web servers ke public IPs"
  value       = aws_instance.web[*].public_ip
}

output "website_url" {
  description = "Load balancer ka address"
  value       = "http://${aws_lb.web.dns_name}"
}
