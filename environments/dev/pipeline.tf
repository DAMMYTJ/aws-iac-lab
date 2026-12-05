module "pipeline" {
  source = "../../modules/event-pipeline"

  name = "lab-${var.environment}"
}
