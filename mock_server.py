from fastapi import FastAPI, UploadFile, File, Form
from fastapi.middleware.cors import CORSMiddleware
import uvicorn
import time
from typing import Optional

app = FastAPI(title="AI API Mock Server")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.post("/api/v1/image/generate")
async def generate_image(prompt: str = Form(...)):
    print(f"🎨 generating image for: {prompt}")
    time.sleep(2)
    return {
        "status": "success",
        "output": ["https://picsum.photos/1024/1024"], # Random Image
        "meta": {"prompt": prompt}
    }

@app.post("/api/v1/video/generate")
async def generate_video(prompt: str = Form(...)):
    print(f"🎬 generating video for: {prompt}")
    time.sleep(3)
    return {
        "status": "success",
        "output": "https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4",
        "meta": {"prompt": prompt}
    }

@app.post("/api/v1/generate/audio")
async def generate_audio(prompt: str = Form(...), voice_sample: Optional[UploadFile] = File(None)):
    print(f"🗣️ generating audio for: {prompt}")
    time.sleep(2)
    # Return a dummy audio file URL or raw bytes
    return {
        "status": "success", 
        "message": "Audio generated (Mock)",
        "output": "https://www2.cs.uic.edu/~i101/SoundFiles/BabyElephantWalk60.wav"
    }

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
