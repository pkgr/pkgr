# Builds the packaging image for one target:
#   TARGET=sles:15 docker buildx bake -f images/docker-bake.hcl --load
variable "TARGET" {
  default = "ubuntu:24.04"
}

# Full image reference to tag the result with, if any.
variable "TAG" {
  default = ""
}

target "base" {
  context   = "images/${replace(TARGET, ":", "/")}"
  platforms = ["linux/amd64"]
}

target "default" {
  context    = "."
  dockerfile = "images/Dockerfile.template"
  contexts   = { base = "target:base" }
  args       = { TARGET = TARGET }
  platforms  = ["linux/amd64"]
  tags       = TAG == "" ? [] : [TAG]
}
