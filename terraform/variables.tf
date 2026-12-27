
variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "ea2-prestamos"
}

variable "table_name" {
  description = "Nombre de la tabla DynamoDB"
  type        = string
  default     = "ea2-prestamos"
}

variable "lambda_name" {
  description = "Nombre de la función Lambda"
  type        = string
  default     = "ea2-prestamos-lambda"
}

variable "floci_endpoint" {
  description = "Endpoint local de FLOCI"
  type        = string
  default     = "http://localhost:14566"
}

variable "lambda_runtime" {
  description = "Runtime de Lambda"
  type        = string
  default     = "python3.12"
}

variable "lambda_ddb_endpoint" {
  description = "Endpoint de DynamoDB visto desde Lambda"
  type        = string
  default     = "http://floci:4566"
}