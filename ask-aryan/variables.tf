# Secrets live in environments/terraform/<env>.tfvars, which is gitignored.
# They also end up in the Terraform state, which is in an encrypted,
# versioned S3 bucket.

variable "database_url" {
  description = "Supabase TRANSACTION pooler connection string (port 6543, sslmode=require)"
  type        = string
  sensitive   = true
}

variable "gemini_api_key" {
  description = "Google AI Studio API key"
  type        = string
  sensitive   = true
}

variable "gemini_chat_model" {
  description = "Answer model"
  type        = string
  default     = "gemini-3.5-flash-lite"
}

variable "gemini_embedding_model" {
  description = "Embedding model. Must match the one used by `yarn ingest`"
  type        = string
  default     = "gemini-embedding-001"
}

variable "embedding_dimensions" {
  description = "Must equal the vector(N) width in the migration"
  type        = number
  default     = 768
}

variable "retrieval_top_k" {
  description = "Chunks fed to the model per question"
  type        = number
  default     = 5
}

variable "retrieval_min_similarity" {
  description = "Cosine-similarity floor below which the API refuses (from `yarn calibrate`)"
  type        = number
  default     = 0.6
}
