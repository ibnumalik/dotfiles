#!/bin/bash

printf "%-25s %-15s %-20s\n" "NETWORK NAME" "DRIVER" "SUBNET"
printf "%-25s %-15s %-20s\n" "------------" "------" "------"

docker network ls --format '{{.Name}}\t{{.Driver}}' | while IFS=$'\t' read -r name driver; do
    subnet=$(docker network inspect "$name" \
        --format '{{range .IPAM.Config}}{{.Subnet}}{{end}}')

    if [ -n "$subnet" ]; then
        printf "%-25s %-15s %-20s\n" "$name" "$driver" "$subnet"
    fi
done
