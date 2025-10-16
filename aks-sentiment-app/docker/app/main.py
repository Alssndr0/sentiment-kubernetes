from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from transformers import pipeline
import uvicorn
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Initialize FastAPI app
app = FastAPI(
    title="Sentiment Analysis API",
    description="A simple sentiment analysis service using ML",
    version="1.0.0"
)

# Initialize the sentiment analysis pipeline
# This uses a pre-trained model from Hugging Face
# The model is loaded once when the app starts (not per request)
try:
    sentiment_pipeline = pipeline(
        "sentiment-analysis",
        model="distilbert-base-uncased-finetuned-sst-2-english"
    )
    logger.info("Sentiment analysis model loaded successfully")
except Exception as e:
    logger.error(f"Failed to load model: {e}")
    sentiment_pipeline = None

# Request model - defines what data we expect
class SentimentRequest(BaseModel):
    text: str
    
    class Config:
        schema_extra = {
            "example": {
                "text": "I absolutely love this product! It's amazing!"
            }
        }

# Response model - defines what data we return
class SentimentResponse(BaseModel):
    text: str
    sentiment: str
    confidence: float

@app.get("/")
def root():
    """
    Health check endpoint
    """
    return {
        "message": "Sentiment Analysis API is running",
        "status": "healthy",
        "model_loaded": sentiment_pipeline is not None
    }

@app.get("/health")
def health():
    """
    Kubernetes readiness/liveness probe endpoint
    """
    if sentiment_pipeline is None:
        raise HTTPException(status_code=503, detail="Model not loaded")
    return {"status": "healthy"}

@app.post("/analyze", response_model=SentimentResponse)
def analyze_sentiment(request: SentimentRequest):
    """
    Analyze the sentiment of the provided text
    
    Args:
        request: SentimentRequest with text to analyze
        
    Returns:
        SentimentResponse with sentiment (POSITIVE/NEGATIVE) and confidence score
    """
    if sentiment_pipeline is None:
        raise HTTPException(
            status_code=503, 
            detail="Sentiment analysis model not available"
        )
    
    if not request.text or len(request.text.strip()) == 0:
        raise HTTPException(
            status_code=400, 
            detail="Text cannot be empty"
        )
    
    try:
        # Run the sentiment analysis
        result = sentiment_pipeline(request.text)[0]
        
        # Map the label to more user-friendly terms
        sentiment_map = {
            "POSITIVE": "positive",
            "NEGATIVE": "negative",
            "NEUTRAL": "neutral"
        }
        
        sentiment = sentiment_map.get(result['label'].upper(), result['label'].lower())
        
        logger.info(f"Analyzed text: '{request.text[:50]}...' -> {sentiment}")
        
        return SentimentResponse(
            text=request.text,
            sentiment=sentiment,
            confidence=round(result['score'], 4)
        )
    
    except Exception as e:
        logger.error(f"Error during sentiment analysis: {e}")
        raise HTTPException(
            status_code=500, 
            detail=f"Error analyzing sentiment: {str(e)}"
        )

if __name__ == "__main__":
    # This allows you to run the app directly for testing
    # In production, we'll use gunicorn instead
    uvicorn.run(app, host="0.0.0.0", port=8000)