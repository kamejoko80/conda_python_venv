#!/bin/bash

echo "Select host architecture:"
echo "   (1) x86_64"
echo "   (2) aarch64"
read -p "Choose: 1 (default) " ARCH_CHOICE

# Default = 1
if [ -z "$ARCH_CHOICE" ]; then
    ARCH_CHOICE=1
fi

if [ "$ARCH_CHOICE" == "1" ]; then
    HOST_ARCH="x86_64"
    INSTALL_SCRIPT="Miniforge3-Linux-x86_64.sh"
    DOWNLOAD_URL="https://github.com/kamejoko80/conda_python_venv/raw/refs/heads/main/conda/Miniforge3-Linux-x86_64.sh"
elif [ "$ARCH_CHOICE" == "2" ]; then
    HOST_ARCH="aarch64"
    INSTALL_SCRIPT="Miniforge3-Linux-aarch64.sh"
    DOWNLOAD_URL="https://github.com/kamejoko80/conda_python_venv/raw/refs/heads/main/conda/Miniforge3-Linux-aarch64.sh"
else
    echo "Error: Invalid architecture selection."
    return 1
fi

echo "Selected architecture: $HOST_ARCH"

echo ""
read -p "Select python version: 3.11 (default) " PY_VERSION

# Default python version
if [ -z "$PY_VERSION" ]; then
    PY_VERSION="3.11"
fi

# Validate python version format (basic validation)
if [[ ! "$PY_VERSION" =~ ^3\.[0-9]+$ ]]; then
    echo "Error: Invalid python version format."
    return 1
fi

ENV_NAME="conda_${PY_VERSION}"

echo "Selected Python version: $PY_VERSION"
echo ""

# Download installer
echo "Downloading Miniforge installer..."
wget -O "$INSTALL_SCRIPT" "$DOWNLOAD_URL"
if [ $? -ne 0 ]; then
    echo "Error downloading installer."
    return 1
fi

chmod +x "$INSTALL_SCRIPT"

# Install conda silently
echo "Installing Miniforge to ./conda_env ..."
bash "$INSTALL_SCRIPT" -b -p "$(pwd)/conda_env"
if [ $? -ne 0 ]; then
    echo "Error during conda installation."
    return 1
fi

# Activate base conda
source conda_env/bin/activate

# Create environment
echo "Creating conda environment: $ENV_NAME"
conda create -y -n "$ENV_NAME" python="$PY_VERSION"
if [ $? -ne 0 ]; then
    echo "Error creating conda environment."
    return 1
fi

# Activate environment
conda activate "$ENV_NAME"

echo ""
echo "========================================"
echo "Conda installation completed successfully!"
echo "Architecture : $HOST_ARCH"
echo "Environment  : $ENV_NAME"
echo "Python       : $PY_VERSION"
echo "========================================"

# Create ACTIVATE.sh
cat <<EOF > ACTIVATE.sh
#!/bin/bash
source \$(pwd)/conda_env/bin/activate
conda activate $ENV_NAME
EOF

chmod +x ACTIVATE.sh

# Create DEACTIVATE.sh
cat <<EOF > DEACTIVATE.sh
#!/bin/bash
conda deactivate
source conda_env/bin/deactivate
EOF

chmod +x DEACTIVATE.sh

echo "ACTIVATE.sh has been created."
echo "Use: source ACTIVATE.sh"

