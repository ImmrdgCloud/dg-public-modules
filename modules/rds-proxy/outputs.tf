output "name" {
  value = aws_db_proxy.this.name
}

output "arn" {
  value = aws_db_proxy.this.arn
}

output "endpoint" {
  description = "Connect here (TLS when require_tls = true)."
  value       = aws_db_proxy.this.endpoint
}
