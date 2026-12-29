#!/bin/bash

echo "Listing Docker Compose Service Hostnames (using fd-find):"
echo "------------------------------------------------------"

fd -H -t f -g "docker-compose.y*ml" . | while read compose_file; do # Using fd instead of find
  project_dir=$(dirname "$compose_file")
  project_name=$(basename "$project_dir") # Optional: Project name from directory
  echo ""
  echo "Compose File: $compose_file"
  if command -v docker compose &> /dev/null; then # Check if 'docker compose' is available
    services=$(docker compose -f "$compose_file" config --services 2>/dev/null)
  elif command -v docker-compose &> /dev/null; then # Fallback to 'docker-compose' (older version)
    services=$(docker-compose -f "$compose_file" config --services 2>/dev/null)
  else
    echo "Error: Docker Compose command not found (docker compose or docker-compose)"
    continue # Skip to the next file
  fi

  if [ -n "$services" ]; then
    echo "  Services (Hostnames):"
    IFS=$'\n' read -r -d '' -a service_array <<< "$services"
    for service in "${service_array[@]}"; do
      echo "    - $service"
    done
  else
    echo "  No services found or error parsing file."
  fi
done

echo ""
echo "------------------------------------------------------"
echo "End of List."
