#!/bin/bash
#
# update-formula.sh - Update tsk formula to latest go-task release
#
# Usage:
#   ./update-formula.sh [OPTIONS]
#
# Options:
#   --check     Check if update is available (no changes)
#   --dry-run   Show what would change without modifying
#   --commit    Commit and push changes after updating
#   --help      Show this help message
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FORMULA="$SCRIPT_DIR/Formula/tsk.rb"
GITHUB_API="https://api.github.com/repos/go-task/task/releases/latest"
DOWNLOAD_BASE="https://github.com/go-task/task/releases/download"

# Architectures to update
ARCHS=(darwin_amd64 darwin_arm64 linux_amd64 linux_arm linux_arm64)

# Parse arguments
CHECK_ONLY=false
DRY_RUN=false
DO_COMMIT=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --check)
            CHECK_ONLY=true
            shift
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --commit)
            DO_COMMIT=true
            shift
            ;;
        --help | -h)
            head -15 "$0" | tail -13
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Check dependencies
for cmd in curl jq sha256sum; do
    if ! command -v "$cmd" &> /dev/null; then
        echo "Error: $cmd is required but not installed."
        exit 1
    fi
done

# Fetch latest version from GitHub API
echo "Fetching latest go-task release..."
LATEST=$(curl -s "$GITHUB_API" | jq -r .tag_name | sed 's/^v//')

if [ -z "$LATEST" ] || [ "$LATEST" = "null" ]; then
    echo "Error: Failed to fetch latest version from GitHub API"
    exit 1
fi

# Get current version from formula
CURRENT=$(grep 'version "' "$FORMULA" | head -1 | sed 's/.*version "\([^"]*\)".*/\1/')

echo "Current version: $CURRENT"
echo "Latest version:  $LATEST"

# Compare versions
if [ "$LATEST" = "$CURRENT" ]; then
    echo "Already up to date."
    exit 0
fi

echo ""
echo "Update available: $CURRENT -> $LATEST"

# If --check, stop here
if [ "$CHECK_ONLY" = true ]; then
    exit 0
fi

# Compute SHA256 for each architecture
echo ""
echo "Computing SHA256 checksums..."

declare -A CHECKSUMS
for arch in "${ARCHS[@]}"; do
    url="${DOWNLOAD_BASE}/v${LATEST}/task_${arch}.tar.gz"
    echo -n "  $arch: "
    sha=$(curl -sL "$url" | sha256sum | awk '{print $1}')
    if [ -z "$sha" ] || [ ${#sha} -ne 64 ]; then
        echo "FAILED"
        echo "Error: Failed to compute checksum for $arch"
        exit 1
    fi
    CHECKSUMS[$arch]=$sha
    echo "$sha"
done

# If --dry-run, show what would change and stop
if [ "$DRY_RUN" = true ]; then
    echo ""
    echo "Dry run - would update Formula/tsk.rb with:"
    echo "  version \"$LATEST\""
    for arch in "${ARCHS[@]}"; do
        echo "  $arch: ${CHECKSUMS[$arch]}"
    done
    exit 0
fi

# Update the formula file
echo ""
echo "Updating Formula/tsk.rb..."

# Update version
sed -i "s/version \"$CURRENT\"/version \"$LATEST\"/" "$FORMULA"

# Update URLs (version in URL path)
sed -i "s|/v$CURRENT/|/v$LATEST/|g" "$FORMULA"

# Update SHA256 checksums
# The formula has sha256 lines following each url line for the specific architecture
# We need to update each one based on the architecture context

# darwin_amd64
sed -i "/task_darwin_amd64\.tar\.gz/,/sha256/{s/sha256 \"[a-f0-9]*\"/sha256 \"${CHECKSUMS[darwin_amd64]}\"/}" "$FORMULA"

# darwin_arm64
sed -i "/task_darwin_arm64\.tar\.gz/,/sha256/{s/sha256 \"[a-f0-9]*\"/sha256 \"${CHECKSUMS[darwin_arm64]}\"/}" "$FORMULA"

# linux_amd64
sed -i "/task_linux_amd64\.tar\.gz/,/sha256/{s/sha256 \"[a-f0-9]*\"/sha256 \"${CHECKSUMS[linux_amd64]}\"/}" "$FORMULA"

# linux_arm (32-bit, not arm64)
sed -i "/task_linux_arm\.tar\.gz/,/sha256/{s/sha256 \"[a-f0-9]*\"/sha256 \"${CHECKSUMS[linux_arm]}\"/}" "$FORMULA"

# linux_arm64
sed -i "/task_linux_arm64\.tar\.gz/,/sha256/{s/sha256 \"[a-f0-9]*\"/sha256 \"${CHECKSUMS[linux_arm64]}\"/}" "$FORMULA"

echo "Formula updated."

# Verify the update
NEW_VERSION=$(grep 'version "' "$FORMULA" | head -1 | sed 's/.*version "\([^"]*\)".*/\1/')
if [ "$NEW_VERSION" != "$LATEST" ]; then
    echo "Error: Version update verification failed"
    exit 1
fi

# If --commit, commit and push
if [ "$DO_COMMIT" = true ]; then
    echo ""
    echo "Committing and pushing..."
    cd "$SCRIPT_DIR"
    git add Formula/tsk.rb
    git commit -m "Update tsk to v$LATEST"
    git push
    echo ""
    echo "Pushed to origin. Run 'brew update && brew upgrade tsk' to upgrade locally."
else
    echo ""
    echo "Changes made but not committed. Review with 'git diff' and commit manually, or run with --commit."
fi

echo ""
echo "Done."
