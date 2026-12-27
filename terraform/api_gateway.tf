
resource "aws_api_gateway_rest_api" "prestamos" {
  name        = "ea2-prestamos-api"
  description = "API REST para prestamos de equipos SISE"
}

resource "aws_api_gateway_resource" "health" {
  rest_api_id = aws_api_gateway_rest_api.prestamos.id
  parent_id   = aws_api_gateway_rest_api.prestamos.root_resource_id
  path_part   = "health"
}

resource "aws_api_gateway_resource" "prestamos_resource" {
  rest_api_id = aws_api_gateway_rest_api.prestamos.id
  parent_id   = aws_api_gateway_rest_api.prestamos.root_resource_id
  path_part   = "prestamos"
}

resource "aws_api_gateway_resource" "prestamo_id" {
  rest_api_id = aws_api_gateway_rest_api.prestamos.id
  parent_id   = aws_api_gateway_resource.prestamos_resource.id
  path_part   = "{id}"
}

resource "aws_api_gateway_method" "health_get" {
  rest_api_id   = aws_api_gateway_rest_api.prestamos.id
  resource_id   = aws_api_gateway_resource.health.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_method" "prestamos_post" {
  rest_api_id   = aws_api_gateway_rest_api.prestamos.id
  resource_id   = aws_api_gateway_resource.prestamos_resource.id
  http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_method" "prestamo_get" {
  rest_api_id   = aws_api_gateway_rest_api.prestamos.id
  resource_id   = aws_api_gateway_resource.prestamo_id.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "health" {
  rest_api_id             = aws_api_gateway_rest_api.prestamos.id
  resource_id             = aws_api_gateway_resource.health.id
  http_method             = aws_api_gateway_method.health_get.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.prestamos.invoke_arn
}

resource "aws_api_gateway_integration" "prestamos_post" {
  rest_api_id             = aws_api_gateway_rest_api.prestamos.id
  resource_id             = aws_api_gateway_resource.prestamos_resource.id
  http_method             = aws_api_gateway_method.prestamos_post.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.prestamos.invoke_arn
}

resource "aws_api_gateway_integration" "prestamo_get" {
  rest_api_id             = aws_api_gateway_rest_api.prestamos.id
  resource_id             = aws_api_gateway_resource.prestamo_id.id
  http_method             = aws_api_gateway_method.prestamo_get.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.prestamos.invoke_arn
}

resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.prestamos.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.prestamos.execution_arn}/*/*"
}

resource "aws_api_gateway_deployment" "prestamos" {
  rest_api_id = aws_api_gateway_rest_api.prestamos.id

  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_method.health_get.id,
      aws_api_gateway_method.prestamos_post.id,
      aws_api_gateway_method.prestamo_get.id,
      aws_api_gateway_integration.health.id,
      aws_api_gateway_integration.prestamos_post.id,
      aws_api_gateway_integration.prestamo_get.id
    ]))
  }

  depends_on = [
    aws_api_gateway_integration.health,
    aws_api_gateway_integration.prestamos_post,
    aws_api_gateway_integration.prestamo_get,
    aws_lambda_permission.api_gateway
  ]

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "dev" {
  rest_api_id   = aws_api_gateway_rest_api.prestamos.id
  deployment_id = aws_api_gateway_deployment.prestamos.id
  stage_name    = "dev"
}
