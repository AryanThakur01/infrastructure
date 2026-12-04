data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "api_execution_role" {
  name               = "${var.project_name}-api-execution-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

# Logs only. The API talks to Supabase and Gemini over the internet, so it
# needs no other AWS permissions.
resource "aws_iam_role_policy_attachment" "api_basic" {
  role       = aws_iam_role.api_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "api" {
  # A placeholder zip for the first create (built by setup.sh); the ask-aryan
  # deploy workflow replaces the code with update-function-code.
  filename      = "${path.module}/functions/zips/api.zip"
  function_name = "${var.project_name}-api"
  role          = aws_iam_role.api_execution_role.arn
  handler       = "dist/lambda.handler" # dist/lambda.js -> exported `handler`
  runtime       = "nodejs24.x"
  architectures = ["arm64"]
  timeout       = 30
  memory_size   = 512

  # Terraform OWNS the env vars. App deploys use `update-function-code` (which
  # never touches env), so these persist across every deployment.
  # AWS_REGION is reserved — the runtime injects ap-south-1 automatically.
  environment {
    variables = {
      PORT                     = "3001"
      NODE_ENV                 = "production"
      DATABASE_URL             = var.database_url
      GEMINI_API_KEY           = var.gemini_api_key
      GEMINI_CHAT_MODEL        = var.gemini_chat_model
      GEMINI_EMBEDDING_MODEL   = var.gemini_embedding_model
      EMBEDDING_DIMENSIONS     = tostring(var.embedding_dimensions)
      RETRIEVAL_TOP_K          = tostring(var.retrieval_top_k)
      RETRIEVAL_MIN_SIMILARITY = tostring(var.retrieval_min_similarity)
    }
  }

  lifecycle {
    # Only the CODE artifact is owned by the NestJS deploy (update-function-code).
    # Handler + env stay managed here so Terraform keeps them correct.
    ignore_changes = [
      filename,
      source_code_hash,
    ]
  }
}

# Free HTTPS endpoint (no API Gateway cost).
# CORS is handled by the NestJS app (app.enableCors in src/bootstrap.ts), not
# here — setting it in both places emits duplicate Access-Control-Allow-Origin
# headers, which browsers reject.
resource "aws_lambda_function_url" "api" {
  function_name      = aws_lambda_function.api.function_name
  authorization_type = "NONE"
}

output "api_function_url" {
  description = "Public HTTPS endpoint for the Ask Aryan API"
  value       = aws_lambda_function_url.api.function_url
}
output "api_function_arn" {
  description = "ARN of the Ask Aryan API Lambda function"
  value       = aws_lambda_function.api.arn
}
