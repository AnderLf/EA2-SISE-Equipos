
output "dynamodb_table" {
  description = "Tabla DynamoDB creada"
  value       = aws_dynamodb_table.prestamos.name
}

output "lambda_function" {
  description = "Función Lambda desplegada"
  value       = aws_lambda_function.prestamos.function_name
}

output "api_id" {
  description = "Identificador de API Gateway"
  value       = aws_api_gateway_rest_api.prestamos.id
}

output "api_stage" {
  description = "Stage desplegado"
  value       = aws_api_gateway_stage.dev.stage_name
}

output "api_base_url" {
  description = "URL base de la API en FLOCI"
  value       = "${var.floci_endpoint}/restapis/${aws_api_gateway_rest_api.prestamos.id}/dev/_user_request_"
}
