#!/bin/bash
set -e
# This script runs Structurizr (Lite or On-Premises) and optionally PlantUML.
# Usage: ./run.sh [instance_name] [port_mapping]
# Examples:
#   ./run.sh                      # uses baked defaults from generation
#   ./run.sh my-struct 8099:8080  # override name and port mapping for Structurizr

# --- Baked-in defaults from generator ---
STRUCT_EDITION="lite"
STRUCT_IMAGE="docker.io/structurizr/lite"
STRUCT_DEF_NAME="bia"
STRUCT_DEF_PORT="8098"
PLANTUML_ENABLED="true"
PLANTUML_NAME="bia_puml"
PLANTUML_PORT="8002"
ARCHITECTURE_DIR="structurizr"
DOCS_DIR="structurizr/docs"
ADRS_DIR="structurizr/adrs"
DATA_DIR=""
CONTAINER_CMD="podman"
# --- End baked-in defaults ---

# Allow two optional overrides for Structurizr:
INSTANCE_NAME=${1:-$STRUCT_DEF_NAME}
PORT_MAPPING=${2:-${STRUCT_DEF_PORT}:8080}

# Resolve paths
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)
WORKSPACE_DIR="$SCRIPT_DIR/$ARCHITECTURE_DIR"
DOCS_PATH="$SCRIPT_DIR/$DOCS_DIR"
ADRS_PATH="$SCRIPT_DIR/$ADRS_DIR"
if [ -n "$DATA_DIR" ]; then
  DATA_DIR_ABS=$(cd "$SCRIPT_DIR/$DATA_DIR" && pwd)
fi

# Auto-create missing dirs (non-destructive)
mkdir -p "$WORKSPACE_DIR" "$DOCS_PATH" "$ADRS_PATH"

# Basic port-in-use warnings (non-fatal)
warn_port () {
  local port="$1"
  if command -v lsof >/dev/null 2>&1; then
    if lsof -iTCP -sTCP:LISTEN -P 2>/dev/null | grep -q ":${port}\b"; then
      echo "Warning: host port ${port} appears to be in use."
    fi
  fi
}
warn_port "${PORT_MAPPING%%:*}"
if [[ "$PLANTUML_ENABLED" == "true" ]]; then
  warn_port "$PLANTUML_PORT"
fi

echo "Starting Structurizr:"
echo "  Image:        $STRUCT_IMAGE"
echo "  Name:         $INSTANCE_NAME"
echo "  Port map:     $PORT_MAPPING"
if [[ "$STRUCT_EDITION" == "onprem" ]]; then
  echo "  Data dir:     $DATA_DIR_ABS"
else
  echo "  Architecture: $WORKSPACE_DIR"
  echo "  Docs:         $DOCS_PATH"
  echo "  ADRs:         $ADRS_PATH"
fi

if [[ "$STRUCT_EDITION" == "onprem" ]]; then
  # On-Prem: mount ONLY the data dir to /usr/local/structurizr
  if [[ -z "$DATA_DIR_ABS" ]]; then
    echo "Error: DATA_DIR could not be resolved for onprem. Regenerate or set DATA_DIR." >&2
    exit 1
  fi
  mkdir -p "$DATA_DIR_ABS"
  $CONTAINER_CMD run --rm -d \
    -p "$PORT_MAPPING" \
    -v "$DATA_DIR_ABS:/usr/local/structurizr:Z" \
    --name "$INSTANCE_NAME" \
    "$STRUCT_IMAGE"
else
  # Lite: mount the architecture/doc/adr folders
  $CONTAINER_CMD run --rm -d \
    -p "$PORT_MAPPING" \
    -v "$WORKSPACE_DIR:/usr/local/structurizr" \
    -v "$DOCS_PATH:/usr/local/structurizr/docs:Z" \
    -v "$ADRS_PATH:/usr/local/structurizr/adrs:Z" \
    --name "$INSTANCE_NAME" \
    "$STRUCT_IMAGE"
fi

if [[ "$PLANTUML_ENABLED" == "true" ]]; then
  echo "Starting PlantUML:"
  echo "  Name:     $PLANTUML_NAME"
  echo "  Port map: ${PLANTUML_PORT}:8080"
  $CONTAINER_CMD run --rm -d \
    -p "${PLANTUML_PORT}:8080" \
    --name "$PLANTUML_NAME" \
    docker.io/plantuml/plantuml-server
else
  echo "PlantUML not enabled."
fi

if [[ "$STRUCT_EDITION" == "onprem" ]]; then
  STATE_FILE="$WORKSPACE_DIR/.workspace.state"

  if [ ! -f "$STATE_FILE" ]; then
    echo "-------------------------------------------------------------------"
    echo "FIRST-TIME SETUP for On-Premises Workspace"
    echo "-------------------------------------------------------------------"
    echo "1. Open your browser to: http://localhost:${PORT_MAPPING%%:*}"
    echo "2. Log in (default credentials are user: structurizr, pass: password)."
    echo "3. Create a new, empty workspace."
    echo "4. Go to the 'Settings' tab for your new workspace."
    echo "5. Copy the entire 'Structurizr CLI' string provided on that page."
    echo "-------------------------------------------------------------------"
    
    read -p "Paste the full Structurizr CLI string here: " cli_string
    
    WORKSPACE_ID=$(echo "$cli_string" | grep -o -E -- '-id\s+[0-9]+' | awk '{print $2}')
    WORKSPACE_API_KEY=$(echo "$cli_string" | grep -o -E -- '-key\s+[a-f0-9-]+' | awk '{print $2}')
    WORKSPACE_API_SECRET=$(echo "$cli_string" | grep -o -E -- '-secret\s+[a-f0-9-]+' | awk '{print $2}')
    
    if [ -z "$WORKSPACE_ID" ] || [ -z "$WORKSPACE_API_KEY" ] || [ -z "$WORKSPACE_API_SECRET" ]; then
      echo "Error: Could not parse credentials from the provided string. Aborting."
      exit 1
    fi
    
    echo "WORKSPACE_ID=${WORKSPACE_ID}" > "$STATE_FILE"
    echo "WORKSPACE_API_KEY=${WORKSPACE_API_KEY}" >> "$STATE_FILE"
    echo "WORKSPACE_API_SECRET=${WORKSPACE_API_SECRET}" >> "$STATE_FILE"
    
    echo "Credentials parsed and saved to $STATE_FILE for future runs."
  else
    echo "Loading workspace credentials from $STATE_FILE..."
    source "$STATE_FILE"
  fi

  echo "Pushing DSL to workspace ${WORKSPACE_ID}..."
  $CONTAINER_CMD run --rm --network="host" \
    -v "$WORKSPACE_DIR:/usr/structurizr-cli/data:Z" \
    docker.io/structurizr/cli push \
    -url "http://localhost:${PORT_MAPPING%%:*}/api" \
    -id "${WORKSPACE_ID}" \
    -key "${WORKSPACE_API_KEY}" \
    -secret "${WORKSPACE_API_SECRET}" \
    -workspace "/usr/structurizr-cli/data/workspace.dsl"
fi

echo "Done."
echo "Structurizr URL: http://localhost:${PORT_MAPPING%%:*}/"
[[ "$PLANTUML_ENABLED" == "true" ]] && echo "PlantUML URL: http://localhost:${PLANTUML_PORT}/"
