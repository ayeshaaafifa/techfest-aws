variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "Free-tier instance size"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t2.micro", "t3.micro"], var.instance_type)
    error_message = "Sirf t2.micro ya t3.micro allowed hai."
  }
}

variable "server_count" {
  description = "Web servers ki tadaad"
  type        = number
  default     = 2

  validation {
    condition     = var.server_count >= 2 && var.server_count <= 4
    error_message = "server_count 2 se 4 ke darmiyan hona chahiye."
  }
}

variable "my_ip" {
  description = "Aap ka public IP /32 ke sath"
  type        = string

  validation {
    condition     = can(cidrhost(var.my_ip, 0)) && endswith(var.my_ip, "/32")
    error_message = "my_ip is format mein dein: 1.2.3.4/32"
  }
}

variable "public_key_path" {
  description = "SSH public key ka path"
  type        = string
  default     = "~/.ssh/techfest.pub"
}
