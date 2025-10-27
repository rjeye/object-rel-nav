#!/bin/bash
set -e  # exit on error
set -u  # undefined variable = error

# Base directory (relative to script location)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
DATA_DIR="$PROJECT_ROOT/data/hm3d_v0.2"

# Source folders (assuming extracted in data/hm3d_v0.2/)
HABITAT_DIR="$DATA_DIR/hm3d-val-habitat-v0.2"
SEMANTIC_DIR="$DATA_DIR/hm3d-val-semantic-annots-v0.2"
CONFIG_DIR="$DATA_DIR/hm3d-val-semantic-configs-v0.2"
OUT_DIR="$DATA_DIR/val"

# Check if source directories exist
if [ ! -d "$HABITAT_DIR" ]; then
    echo "❌ Error: $HABITAT_DIR not found"
    echo "Please extract hm3d-val-habitat-v0.2.tar to $DATA_DIR/"
    exit 1
fi

# Create output directory
mkdir -p "$OUT_DIR"
echo "Merging scenes into $OUT_DIR ..."

# Loop through all 100 habitat scenes
for scene_path in "$HABITAT_DIR"/*; do
    scene_name=$(basename "$scene_path")
    dest="$OUT_DIR/$scene_name"
    
    # Create destination folder
    mkdir -p "$dest"
    
    # Copy basis and navmesh files
    cp -v "$HABITAT_DIR/$scene_name"/*.basis.* "$dest/" 2>/dev/null || true
    cp -v "$HABITAT_DIR/$scene_name"/*.navmesh* "$dest/" 2>/dev/null || true
    
    # If semantic version exists, copy semantic files
    if [ -d "$SEMANTIC_DIR/$scene_name" ]; then
        cp -v "$SEMANTIC_DIR/$scene_name"/*.semantic.* "$dest/" 2>/dev/null || true
        cp -v "$SEMANTIC_DIR/$scene_name"/*.txt "$dest/" 2>/dev/null || true
        echo " → Added semantic data for $scene_name"
    else
        echo " → No semantic data for $scene_name"
    fi
done

# Copy semantic config file
if [ -f "$CONFIG_DIR/hm3d_annotated_val_basis.scene_dataset_config.json" ]; then
    cp -v "$CONFIG_DIR/hm3d_annotated_val_basis.scene_dataset_config.json" "$OUT_DIR/"
    echo " → Added scene dataset config"
else
    echo " ⚠️  Warning: Scene dataset config not found"
fi

echo "✅ Done! Merged dataset available at: $OUT_DIR/"