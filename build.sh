#!/usr/bin/env bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# App bundle structure
APP_NAME="Caffy"
APP_DIR="${APP_NAME}.app"
CONTENTS_DIR="${APP_DIR}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"
BINARY_PATH=".build/release/${APP_NAME,,}"
ICON_SOURCE="Sources/${APP_NAME,,}.icns"

# Build the release binary
echo -e "${YELLOW}Building release binary...${NC}"
swift build -c release

echo -e "${YELLOW}Creating app bundle structure...${NC}"
rm -rf "${APP_DIR}"
mkdir -p "${MACOS_DIR}"
mkdir -p "${RESOURCES_DIR}"

# Copy the binary
if [ ! -f "${BINARY_PATH}" ]; then
    echo -e "${RED}Error: Binary not found at ${BINARY_PATH}${NC}"
    exit 1
fi

cp "${BINARY_PATH}" "${MACOS_DIR}/${APP_NAME}"
chmod +x "${MACOS_DIR}/${APP_NAME}"

# Copy the app icon
if [ -f "${ICON_SOURCE}" ]; then
    echo -e "${YELLOW}Copying app icon...${NC}"
    cp "${ICON_SOURCE}" "${RESOURCES_DIR}/${APP_NAME,,}.icns"
else
    echo -e "${YELLOW}Warning: Icon file not found at ${ICON_SOURCE}${NC}"
fi

# Create Info.plist
echo -e "${YELLOW}Creating Info.plist...${NC}"
cp Info.plist "${CONTENTS_DIR}/Info.plist"

echo -e "${GREEN}✓ App bundle created: ${APP_DIR}${NC}"
echo -e "${GREEN}✓ Bundle location: $(pwd)/${APP_DIR}${NC}"
echo -e "${GREEN}Done!${NC}"
