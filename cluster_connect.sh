#!/bin/bash
# Wrapper script for cluster connection via GlueLang

# Set default region if not provided
REGION="${1:-ap-southeast-1}"
CMD="${2:-}"

# Run the GlueLang script
exec ./glue fixed_script.glue "$REGION" "$CMD"



