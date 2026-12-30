#!/bin/bash

echo "Gathering information..."

# Get a list of all image IDs
ALL_IMAGE_IDS=$(docker images -q)

# Get a list of image IDs currently used by *any* container (running or stopped)
# Using --no-trunc to ensure full ImageID is captured, and sort -u for unique IDs
USED_IMAGE_IDS=$(docker ps -aq --no-trunc --format '{{.ImageID}}' | sort -u)

echo -e "\nPotentially unused tagged images (not by any container, not dangling, not <none> repository):"
echo "----------------------------------------------------------------------------------"

# Print header for better readability
printf "%-40s %-20s %-15s %-10s %s\n" "REPOSITORY" "TAG" "IMAGE ID" "CREATED" "SIZE"

FOUND_UNUSED=false
for IMG_ID in $ALL_IMAGE_IDS; do
    # 1. Check if it's a dangling image (REPOSITORY and TAG are both <none>)
    #    These are effectively "anonymous" layers that are no longer referenced.
    #    'docker image prune' handles these.
    if docker images -f "dangling=true" | grep -q "$IMG_ID"; then
        continue # Skip, as these are typically removed by 'docker image prune'
    fi

    # 2. Check if the image's repository name is '<none>' but it has a tag (e.g., intermediate build steps not explicitly tagged)
    #    Or if it's simply an untagged layer (REPOSITORY is <none>, but not considered 'dangling' by docker sometimes)
    #    We pass the IMG_ID directly to `docker images` to get details about *that specific image*.
    REPO_NAME=$(docker images "$IMG_ID" --format "{{.Repository}}")
    if [ "$REPO_NAME" == "<none>" ]; then
        # If it's not dangling and still has <none> for repo, it's an untagged intermediate layer.
        # These are usually also covered by 'docker image prune'.
        continue
    fi

    # 3. Check if this image ID is currently used by *any* container (running or stopped)
    if echo "$USED_IMAGE_IDS" | grep -q "$IMG_ID"; then
        continue # Skip, image is currently in use by a container
    fi

    # If it passes all the above checks, it's a candidate for "unused tagged image"
    # Print its details using a formatted output
    docker images "$IMG_ID" --format "{{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.CreatedAt}}\t{{.Size}}" | \
        awk '{
            # Adjusting for "Created" column which has multiple words (e.g., "3 weeks ago")
            repo = $1; tag = $2; id = $3; size = $NF;
            # Reconstruct "Created" part - everything between id and size
            created = "";
            for (i = 4; i < NF; i++) {
                created = created (created == "" ? "" : " ") $i;
            }
            printf "%-40s %-20s %-15s %-10s %s\n", repo, tag, id, created, size
        }'
    FOUND_UNUSED=true
done

if [ "$FOUND_UNUSED" = false ]; then
    echo "No such unused tagged images found."
fi

echo -e "\n----------------------------------------------------------------------------------"
echo "NOTE: This script lists images with a REPOSITORY name that are not currently in use by any container."
echo "      Dangling images (those with <none> for both REPOSITORY and TAG) and other"
echo "      images with <none> for REPOSITORY are not listed above but can be removed with:"
echo "      'docker image prune'"
echo "      To remove *all* images not used by any container (including those above and dangling ones):"
echo "      'docker image prune --all' (or -a)"
echo "      For a comprehensive cleanup (containers, images, networks, build cache):"
echo "      'docker system prune'"
