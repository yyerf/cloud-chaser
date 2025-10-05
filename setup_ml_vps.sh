#!/bin/bash

################################################################################
# CloudChaser ML Integration - VPS Setup Script
################################################################################
# This script automates the setup of the ML prediction system on your VPS
#
# Usage:
#   chmod +x setup_ml_vps.sh
#   ./setup_ml_vps.sh
#
# What it does:
#   1. Checks system requirements
#   2. Installs Python and dependencies
#   3. Verifies installation
#   4. Sets correct permissions
#   5. Tests the integration
#
# Author: CloudChaser Team
# Version: 1.0
################################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print functions
print_header() {
    echo -e "\n${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

# Configuration
PROJECT_ROOT="/home/diapana-api/htdocs/api.diapana.dev"
STORAGE_PATH="$PROJECT_ROOT/storage/app"
SCRIPTS_PATH="$STORAGE_PATH/scripts"
MODELS_PATH="$STORAGE_PATH/models"
PYTHON_CMD="python3"

print_header "CloudChaser ML Integration Setup"

################################################################################
# Step 1: Check if running as root
################################################################################
print_info "Checking user permissions..."
if [ "$EUID" -eq 0 ]; then 
    print_warning "Running as root. This is OK but not recommended."
else
    print_success "Running as non-root user (recommended)"
fi

################################################################################
# Step 2: Update system packages
################################################################################
print_info "Updating system packages..."
sudo apt update
if [ $? -eq 0 ]; then
    print_success "System packages updated"
else
    print_error "Failed to update system packages"
    exit 1
fi

################################################################################
# Step 3: Check Python installation
################################################################################
print_info "Checking Python 3 installation..."
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    print_success "Python installed: $PYTHON_VERSION"
else
    print_warning "Python 3 not found. Installing..."
    sudo apt install -y python3 python3-pip
    if [ $? -eq 0 ]; then
        print_success "Python 3 installed successfully"
    else
        print_error "Failed to install Python 3"
        exit 1
    fi
fi

################################################################################
# Step 4: Check pip installation
################################################################################
print_info "Checking pip installation..."
if command -v pip3 &> /dev/null; then
    PIP_VERSION=$(pip3 --version)
    print_success "pip installed: $PIP_VERSION"
else
    print_warning "pip not found. Installing..."
    sudo apt install -y python3-pip
    if [ $? -eq 0 ]; then
        print_success "pip installed successfully"
    else
        print_error "Failed to install pip"
        exit 1
    fi
fi

################################################################################
# Step 5: Install PyTorch (CPU version)
################################################################################
print_info "Checking PyTorch installation..."
if python3 -c "import torch" 2>/dev/null; then
    TORCH_VERSION=$(python3 -c "import torch; print(torch.__version__)")
    print_success "PyTorch already installed: $TORCH_VERSION"
else
    print_warning "PyTorch not found. Installing (this may take a few minutes)..."
    pip3 install torch --index-url https://download.pytorch.org/whl/cpu
    if [ $? -eq 0 ]; then
        print_success "PyTorch installed successfully"
    else
        print_error "Failed to install PyTorch"
        exit 1
    fi
fi

################################################################################
# Step 6: Install NumPy
################################################################################
print_info "Checking NumPy installation..."
if python3 -c "import numpy" 2>/dev/null; then
    NUMPY_VERSION=$(python3 -c "import numpy; print(numpy.__version__)")
    print_success "NumPy already installed: $NUMPY_VERSION"
else
    print_warning "NumPy not found. Installing..."
    pip3 install numpy
    if [ $? -eq 0 ]; then
        print_success "NumPy installed successfully"
    else
        print_error "Failed to install NumPy"
        exit 1
    fi
fi

################################################################################
# Step 7: Verify project directories exist
################################################################################
print_info "Verifying project directories..."

if [ ! -d "$PROJECT_ROOT" ]; then
    print_error "Project root not found: $PROJECT_ROOT"
    print_info "Please update PROJECT_ROOT in this script to match your installation"
    exit 1
fi

if [ ! -d "$SCRIPTS_PATH" ]; then
    print_warning "Scripts directory not found. Creating..."
    mkdir -p "$SCRIPTS_PATH"
fi

if [ ! -d "$MODELS_PATH" ]; then
    print_warning "Models directory not found. Creating..."
    mkdir -p "$MODELS_PATH"
fi

print_success "Project directories verified"

################################################################################
# Step 8: Check for predict.py
################################################################################
print_info "Checking for predict.py script..."
if [ -f "$SCRIPTS_PATH/predict.py" ]; then
    print_success "predict.py found"
else
    print_error "predict.py not found at: $SCRIPTS_PATH/predict.py"
    print_info "Please upload predict.py to this location"
    exit 1
fi

################################################################################
# Step 9: Check for model.pth
################################################################################
print_info "Checking for model.pth file..."
if [ -f "$MODELS_PATH/model.pth" ]; then
    MODEL_SIZE=$(du -h "$MODELS_PATH/model.pth" | cut -f1)
    print_success "model.pth found (Size: $MODEL_SIZE)"
else
    print_warning "model.pth not found at: $MODELS_PATH/model.pth"
    print_info "Please upload model.pth to this location"
    print_info "The script will continue, but predictions will fail without the model"
fi

################################################################################
# Step 10: Set correct permissions
################################################################################
print_info "Setting file permissions..."

# Make script executable
chmod 755 "$SCRIPTS_PATH/predict.py"
print_success "Script is executable"

# Set model permissions
if [ -f "$MODELS_PATH/model.pth" ]; then
    chmod 644 "$MODELS_PATH/model.pth"
    print_success "Model permissions set"
fi

# Set directory permissions
chmod 755 "$SCRIPTS_PATH"
chmod 755 "$MODELS_PATH"
print_success "Directory permissions set"

################################################################################
# Step 11: Test Python script
################################################################################
print_info "Testing Python script..."

TEST_INPUT='{"features": [25.0, 70.0, 15.0]}'
TEST_OUTPUT=$(python3 "$SCRIPTS_PATH/predict.py" "$TEST_INPUT" 2>&1)
TEST_EXIT_CODE=$?

if [ $TEST_EXIT_CODE -eq 0 ]; then
    # Check if output contains "success": true
    if echo "$TEST_OUTPUT" | grep -q '"success": true'; then
        print_success "Python script test PASSED"
        print_info "Sample output:"
        echo "$TEST_OUTPUT" | python3 -m json.tool 2>/dev/null || echo "$TEST_OUTPUT"
    else
        print_error "Python script returned error:"
        echo "$TEST_OUTPUT"
        exit 1
    fi
else
    print_error "Python script test FAILED"
    print_error "Output:"
    echo "$TEST_OUTPUT"
    exit 1
fi

################################################################################
# Step 12: Summary
################################################################################
print_header "Setup Complete!"

echo -e "\n${GREEN}✓ All checks passed!${NC}\n"

echo "System Information:"
echo "  - Python: $(python3 --version)"
echo "  - PyTorch: $(python3 -c 'import torch; print(torch.__version__)')"
echo "  - NumPy: $(python3 -c 'import numpy; print(numpy.__version__)')"

echo -e "\nFile Locations:"
echo "  - Project Root: $PROJECT_ROOT"
echo "  - Python Script: $SCRIPTS_PATH/predict.py"
echo "  - Model File: $MODELS_PATH/model.pth"

echo -e "\n${BLUE}Next Steps:${NC}"
echo "  1. Test the API endpoint using cURL or Postman"
echo "  2. Check Laravel logs: tail -f $PROJECT_ROOT/storage/logs/laravel.log"
echo "  3. Test from your Flutter app"
echo "  4. Run automated tests: python3 test_ml_integration.py --vps"

echo -e "\n${GREEN}ML Integration is ready for production! 🚀${NC}\n"
