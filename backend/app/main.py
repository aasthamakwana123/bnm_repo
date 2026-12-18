from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.database import supabase

app = FastAPI(
    title="Shoe store API",
    description="API for shoe store",
    version="1.0.0"
)

#flutter communicating with the backend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def home():
    return { 
        "message":"Shoe store backend is running"
    }

@app.get("/health")
def health_check():
    return {
        "status": "healthy"
    }

@app.get("/products")
def get_prodcuts():
    try: 
        response = (
            supabase
            .table("products")
            .select("*")
            .order("id")
            .execute()
        )
        return response.data
    except Exception as e: 
        raise HTTPException(
            status_code = 500,
            detail= str(e)
        )