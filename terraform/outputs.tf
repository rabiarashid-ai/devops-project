# outputs.tf — Terraform output definitions (separated for clarity)

output "deployment_summary" {
  value = <<-EOT
    ╔══════════════════════════════════════╗
    ║      NoteFlow Deployment Summary     ║
    ╠══════════════════════════════════════╣
    ║  App     : noteflow-app              ║
    ║  Env     : local                     ║
    ║  Port    : 8080                      ║
    ║  URL     : http://localhost:8080     ║
    ╚══════════════════════════════════════╝
  EOT
  description = "Human-readable deployment summary"
}
