
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/../lambda/app.py"
  output_path = "${path.module}/../lambda/function.zip"
}

resource "aws_lambda_function" "prestamos" {
  function_name    = var.lambda_name
  role             = aws_iam_role.lambda_role.arn
  runtime          = var.lambda_runtime
  handler          = "app.handler"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  timeout          = 15
  memory_size      = 128

  environment {
    variables = {
      TABLE_NAME   = var.table_name
      DDB_ENDPOINT = var.lambda_ddb_endpoint
    }
  }

  depends_on = [
    aws_iam_role_policy.lambda_policy,
    aws_dynamodb_table.prestamos
  ]
}
