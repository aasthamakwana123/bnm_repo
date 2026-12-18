import os
from pathlib import Path

from dotenv import load_dotenv
from supabase import create_client, Client

ENV_FILE = Path(__file__).resolve().parent.parent / ".env"
load_dotenv(ENV_FILE)

SUPABASE_URL=os.getenv("SUPABASE_URL")
SUPABASE_KEY = os.getenv("SUPABASE_PUBLISHABLE_KEY")

if not SUPABASE_URL or not SUPABASE_KEY:
    raise ValueError(
        "Supabase URL or publishable key is missing."
    )

supabase: Client = create_client(
    SUPABASE_URL,
    SUPABASE_KEY
)
