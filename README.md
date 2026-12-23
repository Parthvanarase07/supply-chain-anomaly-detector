# Intelligent Supply Chain Anomaly Detector

An end-to-end, AI-powered data engineering and analytics pipeline that transforms unstructured logistics alerts into structured risk records, triggers real-time Discord notifications for High/Critical disruptions, and visualizes operational bottlenecks in Power BI.

## Architecture Overview

Raw Logistics Text (Webhook)
│
▼
n8n Workflow (Automation & Filtering)
│
▼
FastAPI Backend ──► Google Gemini API (Structured JSON Extraction)
│
▼
PostgreSQL (Relational Storage & SQL Analytics)
│
├──► Discord Webhook (Real-Time High/Critical Alerts)
└──► Power BI Dashboard (KPIs, Delay Causes & Risk Matrix)


## Tech Stack
* **Containerization:** Docker & Docker Compose
* **Backend API:** Python, FastAPI
* **AI Processing:** Google Gemini API (`gemini-3.5-flash-lite`)
* **Workflow Automation:** n8n
* **Database & Analytics:** PostgreSQL, SQL
* **Alerting:** Discord Webhooks
* **Visualization:** Power BI Desktop, Power Query

## Key Features
* **Unstructured-to-Structured ETL:** Uses Gemini AI via FastAPI to extract `tracking_id`, `location`, `issue_type`, `risk_level`, `estimated_delay_days`, and a concise `summary` from raw logistics messages.
* **Automated Risk Routing:** An n8n workflow routes incoming alerts, handles retries on transient API errors, logs every event in PostgreSQL, and fires instant Discord alerts only when `risk_level` is `High` or `Critical`.
* **Data Quality & Cleaning:** Power Query transformations filter out malformed test payloads, standardize tracking IDs (stripping inconsistent `#` prefixes), and deduplicate records.
* **Executive Dashboard:** 1-page Power BI report featuring KPI cards, delay breakdown by issue type, stacked risk distribution by port/location, and a conditionally formatted disruption log.

## Screenshots

| Power BI Dashboard | n8n Automation Workflow | Discord Real-Time Alert |
| :---: | :---: | :---: |
| ![Power BI Dashboard](screenshots/powerbi_dashboard.png) | ![n8n Workflow](screenshots/n8n_workflow.png) | ![Discord Alert](screenshots/discord_alert.png) |

## Quick Start (Local Setup)

1. **Clone the repository**
   ```bash
   git clone [https://github.com/Parthvanarase07/supply-chain-anomaly-detector.git](https://github.com/Parthvanarase07/supply-chain-anomaly-detector.git)
   cd supply-chain-anomaly-detector
Configure environment variables
Create a .env file in the root directory (never commit this file):

Code snippet
GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=gemini-3.5-flash-lite
POSTGRES_PASSWORD=your_postgres_password
Start services with Docker Compose

Bash
docker compose up -d --build
Test the webhook (PowerShell)

PowerShell
$body = @{
    text = "CRITICAL: Vessel carrying #DEL-9081 stuck outside Chennai port due to customs hold, est 6 days delay."
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:5678/webhook/logistics-alert" -Method Post -ContentType "application/json" -Body $body
Run SQL analytics & export for Power BI

PowerShell
docker compose exec -T db psql -U postgres -d supply -c "COPY risk_events TO STDOUT WITH CSV HEADER" > supply_chain_data.csv
Sample SQL Analytics Queries
See queries.sql for the full set of queries used to analyze:

Average delay days and event counts grouped by risk_level

Top disruption causes (issue_type) ranked by total delay days

Highest-risk ports/locations filtered by High and Critical incidents

Future Enhancements
Deploy containerized stack to AWS EC2 for 24/7 cloud webhook ingestion

Add automated scheduled refreshes and SSL reverse proxy for n8n


4. Click **Commit changes...** (top-right green button) → **Commit changes**.

*Verification:* Your GitHub README will immediately render numbered steps, separate copyable code blocks, and clean headings (`Sample SQL Analytics Queries` and `Future Enhancements`) instead of one giant gray box.
