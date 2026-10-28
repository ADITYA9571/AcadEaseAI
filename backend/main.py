from fastapi import FastAPI
from pathlib import Path
import shutil
import tempfile
from fastapi import UploadFile, File, HTTPException
from module1.main import main as parse_pdf
from module3.future_work_generator import generate_future_work
from pydantic import BaseModel, Field
from module2.humanizer_core import humanize_text

app = FastAPI(
    title="AcadEase AI API",
    description="Backend for the AcadEase AI desktop application",
    version="1.0.0",
)

class HumanizerRequest(BaseModel):
    text: str = Field(..., min_length=1)
    temperature: float = Field(default=0.85, ge=0.0, le=1.0)
    top_k: int = Field(default=70, ge=1, le=100)
    top_p: float = Field(default=0.85, gt=0.0, le=1.0)
    num_predict: int = Field(default=5000, ge=1, le=5000)

@app.get("/")
def home():
    return {
        "message": "AcadEase AI backend is running",
        "status": "ok",
    }

@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "application": "AcadEase AI",
    }

@app.post("/api/parser")
async def parse_research_paper(file: UploadFile = File(...)):
    if not file.filename or Path(file.filename).suffix.lower() != ".pdf":
        raise HTTPException(
            status_code=400,
            detail="Please upload a PDF file.",
        )

    temp_path = None
    try:
        # Save the uploaded PDF temporarily.
        with tempfile.NamedTemporaryFile(
            suffix=".pdf",
            delete=False,
        ) as temp_file:
            temp_path = Path(temp_file.name)
            shutil.copyfileobj(file.file, temp_file)

        # Run Module 1 and retrieve its returned dictionary.
        result = parse_pdf(str(temp_path))
        return {
            "status": "success",
            "filename": Path(file.filename).name,
            "data": result,
        }
    
    except HTTPException:
        raise

    except Exception as exc:
        raise HTTPException(
            status_code=500,
            detail=f"PDF processing failed: {exc}",
        ) from exc

    finally:
        if temp_path is not None:
            temp_path.unlink(missing_ok=True)
        await file.close()

@app.post("/api/future-work")
def generate_future_work_endpoint():
    try:
        result = generate_future_work()
        return {
            "status": "success",
            "data": result,
        }
    except FileNotFoundError as exc:
        raise HTTPException(
            status_code=400,
            detail=str(exc),
        ) from exc
    except ValueError as exc:
        raise HTTPException(
            status_code=400,
            detail=str(exc),
        ) from exc
    except Exception as exc:
        raise HTTPException(
            status_code=500,
            detail=f"Future work generation failed: {exc}",
        ) from exc

@app.post("/api/humanizer")
def humanizer_endpoint(request: HumanizerRequest):
    try:
        result = humanize_text(
            user_text=request.text,
            temperature=request.temperature,
            top_k=request.top_k,
            top_p=request.top_p,
            num_predict=request.num_predict,
        )
        return {
            "status": "success",
            "data": result,
        }
    except ValueError as exc:
        raise HTTPException(
            status_code=400,
            detail=str(exc),
        ) from exc
    except TypeError as exc:
        raise HTTPException(
            status_code=400,
            detail=str(exc),
        ) from exc
    except Exception as exc:
        raise HTTPException(
            status_code=500,
            detail=f"Humanization failed: {exc}",
        ) from exc


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(
        app,
        host="127.0.0.1",
        port=8000,
        log_level="info",
    )
