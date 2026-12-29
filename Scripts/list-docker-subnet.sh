#!/bin/bash

echo "Docker Networks and their Subnets:"
echo "------------------------------------"

docker network ls --format '{{.Name}}' | while read -r net; do
    subnet=$(docker network inspect "$net" \
        --format '{{range .IPAM.Config}}{{.Subnet}}{{end}}')
    
    if [ -n "$subnet" ]; then
        echo "Network: $net"
        echo "  Subnet: $subnet"
        echo
    fi
done
