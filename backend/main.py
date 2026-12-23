import json
import os
import psycopg2
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from google import genai

app = FastAPI(title="Supply Chain Risk Analyzer")

client = genai.Client(api_key=os.environ["GEMINI_API_KEY"])
MODEL = os.environ.get("GEMINI_MODEL", "gemini-2.5-flash")
DATABASE_URL = os.environ["DATABASE_URL"]


class MessageInput(BaseModel):
    text: str


@app.get("/")
def health_check():
    return {"status": "running"}


@app.post("/analyze")
def analyze_message(payload: MessageInput):
    prompt = f"""
    Extract supply chain disruption details from this message and return ONLY valid JSON with these exact keys:
    - tracking_id (string or "Unknown")
    - location (city/port name or "Unknown")
    - issue_type (one of: Weather, Port Strike, Customs, Mechanical, Delay, Normal)
    - risk_level (one of: Low, Medium, High, Critical)
    - estimated_delay_days (integer, 0 if none mentioned)
    - summary (1 short sentence)

    Message: "{payload.text}"
    """

    try:
        response = client.models.generate_content(
            model=MODEL,
            contents=prompt,
            config={"response_mime_type": "application/json"},
        )
        data = json.loads(response.text)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"AI Error: {e}")

    try:
        conn = psycopg2.connect(DATABASE_URL)
        cur = conn.cursor()
        cur.execute(
            """
            INSERT INTO risk_events
            (raw_message, tracking_id, location, issue_type, risk_level, estimated_delay_days, summary)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
            RETURNING id;
            """,
            (
                payload.text,
                data.get("tracking_id", "Unknown"),
                data.get("location", "Unknown"),
                data.get("issue_type", "Delay"),
                data.get("risk_level", "Low"),
                int(data.get("estimated_delay_days", 0)),
                data.get("summary", ""),
            ),
        )
        event_id = cur.fetchone()[0]
        conn.commit()
        cur.close()
        conn.close()
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"DB Error: {e}")

    return {"id": event_id, **data}