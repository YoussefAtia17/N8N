# AI Generation API

A FastAPI-based API for AI-powered image, video, audio (TTS), and chat generation. Supports local GPU inference with automatic fallback to cloud providers.

## 🚀 Features

- **Image Generation** - Stable Diffusion XL (local GPU) or Replicate fallback
- **Video Generation** - Text-to-video (local GPU) or Replicate fallback
- **Audio/TTS** - Chatterbox Turbo voice synthesis
- **Chat** - Llama via Ollama
- **Auto GPU Detection** - Automatically detects CUDA/MPS and uses local models

---

## 📋 Prerequisites

- **Python 3.10+**
- **NVIDIA GPU with CUDA** (recommended) or Apple Silicon (MPS)
- **16GB+ RAM** (32GB recommended for video generation)
- **50GB+ disk space** for model downloads

---

## 🛠️ Installation (GPU Server)

### 1. Clone the Repository

```bash
git clone https://github.com/arthuar99/ai-api.git
cd ai-api
```

### 2. Set Up Environment Variables

```bash
# Copy example env
cp .env.example .env

# Edit with your tokens
nano .env
```

**Required `.env` variables:**
```env
# Hugging Face Token (required for TTS)
HF_TOKEN=hf_your_token_here

# Optional: Replicate API (fallback when no GPU)
REPLICATE_API_TOKEN=your_replicate_token

# Server
HOST=0.0.0.0
PORT=8000
DEBUG=true
```

Get your Hugging Face token: https://huggingface.co/settings/tokens

### 3. Install Dependencies

```bash
# If using existing venv
pip install -r requirements.txt

# Or create fresh venv
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### 4. Export Tokens (Important!)

Before starting the server, export your tokens to the environment:

```bash
# Required for TTS/Audio generation
export HF_TOKEN=hf_your_token_here

# Also set as HUGGINGFACE_TOKEN (some modules use this)
export HUGGINGFACE_TOKEN=hf_your_token_here

# Optional: For Replicate fallback
export REPLICATE_API_TOKEN=your_replicate_token
```

**Note:** The `.env` file is loaded, but some modules require tokens to be exported directly.

### 5. Start the API

```bash
# Foreground (see logs)
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000

# Background
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 &
```

---

## 🌐 Exposing Publicly (for n8n/webhooks)

If your server doesn't expose ports directly (e.g., Vast.ai, RunPod), use **localtunnel**:

```bash
# Install
npm install -g localtunnel

# Expose (replace 8000 with your port)
lt --port 8000
```

This gives you a public URL like: `https://xxx.loca.lt`

**Note:** When accessing localtunnel URLs, enter your server's public IP as the password:
```bash
curl -s ifconfig.me
```

### Alternative: ngrok

```bash
# Download ngrok
wget https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-linux-amd64.tgz
tar -xvzf ngrok-v3-stable-linux-amd64.tgz

# Authenticate (get token from https://dashboard.ngrok.com/signup)
./ngrok config add-authtoken YOUR_AUTH_TOKEN

# Expose
./ngrok http 8000
```

---

## 🔄 Setting Up n8n (Workflow Automation)

n8n allows you to build AI workflows using HTTP Request nodes.

### Install n8n

```bash
# Install globally
npm install -g n8n

# Start n8n (default port 5678)
n8n start &

# Or run on custom port
N8N_PORT=5678 n8n start &
```

### Expose n8n (if behind firewall)

```bash
lt --port 5678
```

### Using API in n8n

1. Add **HTTP Request** node
2. Configure:
   - **Method:** POST
   - **URL:** `http://localhost:8000/image/generate` (or your tunnel URL)
   - **Body Type:** JSON
   - **Body:**
   ```json
   {
     "prompt": "{{ $json.prompt }}"
   }
   ```

3. The response contains `image_url` with base64 data
4. Use **Move Binary Data** node to convert base64 to file

---

## 📡 API Endpoints

### Health Check
```bash
curl http://localhost:8000/health
```

### Image Generation
```bash
curl -X POST http://localhost:8000/image/generate \
  -H "Content-Type: application/json" \
  -d '{"prompt": "a cute cat in space"}'
```

**Response:**
```json
{
  "success": true,
  "image_url": "data:image/png;base64,...",
  "prompt": "a cute cat in space",
  "provider": "local"
}
```

### Video Generation
```bash
curl -X POST http://localhost:8000/video/generate \
  -H "Content-Type: application/json" \
  -d '{"prompt": "a rocket launching into space"}'
```

### Audio/TTS Generation
```bash
curl -X POST http://localhost:8000/audio/generate \
  -H "Content-Type: application/json" \
  -d '{"text": "Hello world!", "voice_id": "Hagar"}'
```

### Chat (requires Ollama)
```bash
curl -X POST http://localhost:8000/chat/llama \
  -H "Content-Type: application/json" \
  -d '{"prompt": "What is AI?"}'
```

### API Documentation
Open in browser: `http://localhost:8000/docs`

---

## 🔧 Setting Up Ollama (for Chat)

```bash
# Install Ollama
curl -fsSL https://ollama.com/install.sh | sh

# Start Ollama
ollama serve &

# Download Llama model
ollama pull llama3.1

# Test
curl -X POST http://localhost:8000/chat/llama \
  -H "Content-Type: application/json" \
  -d '{"prompt": "Hello!"}'
```

---

## 🐳 Docker Deployment (Optional)

If your server supports Docker:

```bash
# Build
docker build -t ai-api .

# Run with GPU
docker run -d \
  --gpus all \
  -p 8000:8000 \
  -v ~/.cache/huggingface:/root/.cache/huggingface \
  --env-file .env \
  ai-api
```

Or use Docker Compose:

```bash
docker-compose -f docker-compose.gpu.yml up -d
```

---

## 🔍 Troubleshooting

### "Token is required" Error (TTS)
```bash
export HF_TOKEN=hf_your_token_here
# Restart the server
```

### "MinPLogitsWarper" Import Error
The code includes a fallback. If still failing:
```bash
pip install transformers>=4.40.0
```

### NumPy Version Conflict
```bash
pip install "numpy<2"
```

### Port Already in Use
```bash
pkill -f uvicorn
# Then restart
```

### "Address already in use"
```bash
lsof -i :8000
kill -9 <PID>
```

---

## 📁 Project Structure

```
ai-api/
├── app/
│   ├── main.py              # FastAPI app
│   ├── config.py            # Settings
│   ├── routers/
│   │   ├── image.py         # Image generation endpoint
│   │   ├── video.py         # Video generation endpoint
│   │   ├── audio.py         # TTS endpoint
│   │   └── chat.py          # Chat endpoint
│   └── services/
│       ├── chatterbox/      # TTS model (Chatterbox Turbo)
│       └── ...
├── requirements.txt         # Python dependencies
├── Dockerfile               # Docker build
├── docker-compose.gpu.yml   # GPU Docker Compose
└── .env.example        
```

---

## 🧪 Testing with n8n

In n8n HTTP Request node:

| Field | Value |
|-------|-------|
| **Method** | POST |
| **URL** | `https://your-tunnel-url.loca.lt/image/generate` |
| **Body Type** | JSON |
| **Body** | `{"prompt": "your prompt here"}` |

---

## 📊 Resource Usage

| Model | VRAM Required | Disk Space |
|-------|---------------|------------|
| Stable Diffusion XL | ~8GB | ~7GB |
| Text-to-Video | ~12GB | ~10GB |
| Chatterbox TTS | ~4GB | ~8GB |
| Llama 3.1 (8B) | ~8GB | ~5GB |

---

## 🔐 Security Notes

- Never commit `.env` files with real tokens
- Use HTTPS in production
- Consider adding API key authentication for public deployments

---

## 📝 License

MIT License

---

## 🤝 Support

For issues, check the troubleshooting section or open a GitHub issue.
