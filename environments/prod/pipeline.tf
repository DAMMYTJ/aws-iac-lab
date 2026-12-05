module "pipeline" {
  source = "../../modules/event-pipeline"

  name               = "lab-${var.environment}"
  max_receive_count  = 5
  log_retention_days = 30
}
