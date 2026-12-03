variable "report_port" {
  description = "Local port that serves the report."
  type        = number
  default     = 8800

  validation {
    condition     = var.report_port >= 1 && var.report_port <= 65535 && floor(var.report_port) == var.report_port
    error_message = "Choose a whole-number TCP port from 1 to 65535."
  }
}

variable "student_id_last4" {
  description = "Last four digits of the student's ID, including leading zeroes."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{4}$", var.student_id_last4))
    error_message = "Enter exactly four digits."
  }
}
