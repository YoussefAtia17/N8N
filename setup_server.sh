#!/bin/bash

echo "Starting AI Server Setup for H200..."
echo "======================================="

# 1. Update system and install dependencies
echo " Updating system packages..."
sudo apt-get update && sudo apt-get install -y python3-venv python3-pip curl

# 2. Install Ollama (for Llama 3.1)
echo "Installing Ollama..."
if ! command -v ollama &> /dev/null
then
    curl -fsSL https://ollama.com/install.sh | sh
else
    echo " Ollama already installed."
fi

# 3. Pull Llama 3.1 model
echo " Pulling Llama 3.1 (might take a min)..."
ollama serve & sleep 5
ollama pull llama3.1

# 4. Setup Python Virtual Environment
echo " Setting up Python Virtual Environment..."
python3 -m venv venv
source venv/bin/activate

# 5. Install Python Requirements
echo " Installing Python dependencies (this is ⚡ on H200)..."
pip install --upgrade pip
pip install -r requirements.txt

# 6. Success message
echo "======================================="
echo "Setup Complete!"
echo "NEXT STEPS:"
echo "1. Configure your .env file with model paths and tokens."
echo "2. Run 'python3 check_models.py' to verify everything."
echo "3. Run 'python3 run.py' to start the API."
echo "======================================="
