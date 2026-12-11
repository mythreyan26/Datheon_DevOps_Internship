variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "app_port" {
  description = "Port the application listens on"
  type        = number
  default     = 8000
}

variable "allowed_http_cidrs" {
  description = "Who may reach the load balancer on port 80"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
