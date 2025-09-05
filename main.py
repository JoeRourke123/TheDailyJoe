from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from pydantic import BaseModel
import os
import subprocess
from datetime import datetime

from api.dsl.frontmatter import config
from api.dsl.layout import collection
from api.generator.journal import JournalGenerator

app = FastAPI(
    title="The Daily Joe",
    description="A daily newspaper journal generator",
    version="1.0.0"
)

class NewsletterRequest(BaseModel):
    content: str
    date: str = None

@app.get("/")
async def root():
    return {"message": "Welcome to The Daily Joe!", "status": "running"}

@app.get("/health")
async def health_check():
    return {"status": "healthy", "timestamp": datetime.now().isoformat()}

@app.get("/generate-newsletter")
async def generate_newsletter():
    try:
        todays_date = str(datetime.now().timestamp())

        # Generate markdown content
        markdown_content = generate_markdown_newsletter()
        
        # Save markdown file
        md_filename = f"newsletter_{todays_date}.md"
        with open(md_filename, "w") as f:
            f.write(markdown_content)
        
        # Convert to PDF using md-to-pdf
        result = subprocess.run(
            ["md-to-pdf", md_filename],
            capture_output=True,
            text=True
        )
        
        if result.returncode != 0:
            raise HTTPException(status_code=500, detail=f"PDF generation failed: {result.stderr}")
        
        return {
            "message": "Newsletter generated successfully",
            "markdown_file": md_filename,
            "date": todays_date
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/download/{filename}")
async def download_file(filename: str):
    if not os.path.exists(filename):
        raise HTTPException(status_code=404, detail="File not found")
    
    return FileResponse(
        filename,
        media_type="application/octet-stream",
        filename=filename
    )

def generate_markdown_newsletter() -> str:
    generators = [JournalGenerator(), JournalGenerator()]
    [gen.generate() for gen in generators]

    return collection(
        config(),
        *[gen.build() for gen in generators]
    )

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)