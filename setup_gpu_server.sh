#!/bin/bash

# setup_gpu_server.sh
# ---------------------------------------------------------
# This script prepares a fresh GPU server (Ubuntu) for AI API
# ---------------------------------------------------------

echo "🚀 Starting GPU Server Setup..."

# 1. Update and Install Docker if not present
if ! command -v docker &> /dev/null; then
    echo "📦 Installing Docker..."
    sudo apt-get update
    sudo apt-get install -y ca-certificates curl gnupg lsb-release
    sudo mkdir -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
fi

# 2. Check for Nvidia Drivers and Docker Support
if ! command -v nvidia-smi &> /dev/null; then
    echo "⚠️ NVIDIA Drivers not found. Please install them using: sudo ubuntu-drivers autoinstall"
else
    echo "✅ NVIDIA Drivers found."
fi

# Install NVIDIA Container Toolkit (Crucial for Docker GPU)
if ! dpkg -l | grep -q nvidia-container-toolkit; then
    echo "🛠️ Installing NVIDIA Container Toolkit..."
    curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg \
      && curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
        sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
        sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
    sudo apt-get update
    sudo apt-get install -y nvidia-container-toolkit
    sudo systemctl restart docker
fi

# 3. Create Project Directory
mkdir -p ~/ai-api && cd ~/ai-api

# 4. Create .env file (User needs to fill these!)
if [ ! -f .env ]; then
    echo "📝 Creating .env template... (PLEASE EDIT THIS LATER)"
    cat <<EOF > .env
HUGGINGFACE_TOKEN=your_token_here
REPLICATE_API_TOKEN=your_token_here
EOF
fi

# 5. Bring up the services
echo "🚀 pulling and starting Docker containers..."
sudo docker compose -f docker-compose.gpu.yml up -d

# 6. Pull Llama Model
echo "🦙 Pulling Llama 3.1 model into Ollama..."
sudo docker exec -it ollama_container ollama pull llama3.1

echo "✨ SETUP COMPLETE!"
echo "------------------------------------------------"
echo "API is running at: http://your-server-ip:8000"
echo "n8n is running at: http://your-server-ip:5678"
echo "------------------------------------------------"
