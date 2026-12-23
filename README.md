# 🚢 Intelligent Supply Chain Anomaly Detector

An automated, event-driven data engineering and analytics pipeline that ingests unstructured logistics data, uses LLMs to assess risk, triggers real-time alerts for critical disruptions, and visualizes operational bottlenecks in Power BI.

## ⚙️ Architecture & Tech Stack

This project is fully containerized using **Docker Compose** and runs locally (with **AWS EC2** cloud deployment planned next):

* **Ingestion & Orchestration:** n8n (Dockerized)
* **AI Backend:** Python / FastAPI
* **LLM Engine:** Google Gemini API (`gemini-3.5-flash-lite`)
* **Database & Analytics:** PostgreSQL & SQL
* **Alerting:** Discord Webhooks
* **Visualization:** Power BI Desktop & Power Query

## 🔄 Data Flow

1. External systems send unstructured text (e.g., weather delays, port strikes) via HTTP POST to the n8n webhook.
2. n8n routes the payload to the internal FastAPI network bridge.
3. FastAPI queries Gemini to parse the unstructured text, extract tracking IDs, and assign a categorical **Risk Level** (`Low`, `Medium`, `High`, `Critical`).
4. FastAPI persists the structured JSON to PostgreSQL.
5. n8n evaluates the AI's response. If `Risk` is `High` or `Critical`, an automated alert is fired to the logistics team via Discord.
6. Cleaned disruption data is exported and visualized in an interactive **Power BI** executive dashboard.

## 📊 Screenshots

| Power BI Dashboard | n8n Automation Workflow | Discord Real-Time Alert |
| :---: | :---: | :---: |
| ![Power BI Dashboard](screenshots/powerbi_dashboard.png) | ![n8n Workflow](screenshots/n8n_workflow.png) | ![Discord Alert](screenshots/discord_alert.png) |

## 🚀 Quick Start (Local Testing)

### 1. Clone the repository

    git clone https://github.com/Parthvanarase07/supply-chain-anomaly-detector.git
    cd supply-chain-anomaly-detector

### 2. Configure environment variables
Create a `.env` file in the root directory (never commit this file):

    GEMINI_API_KEY=your_gemini_api_key
    GEMINI_MODEL=gemini-3.5-flash-lite
    POSTGRES_PASSWORD=your_postgres_password

### 3. Start services with Docker Compose

    docker compose up -d --build

### 4. Test the Webhook (Windows PowerShell)
Send a mock logistics update to trigger the AI extraction and Discord alert:

    $body = @{
        text = "CRITICAL: Vessel carrying #DEL-9081 stuck outside Chennai port due to customs hold, est 6 days delay."
    } | ConvertTo-Json

    Invoke-RestMethod -Uri "http://localhost:5678/webhook/logistics-alert" -Method Post -ContentType "application/json" -Body $body

### 5. Export Data for Power BI

    docker compose exec -T db psql -U postgres -d supply -c "COPY risk_events TO STDOUT WITH CSV HEADER" > supply_chain_data.csv

## 🗄️ SQL Analytics Queries

Check out [`queries.sql`](queries.sql) for the full set of PostgreSQL queries used to analyze:
* KPI summary (Total Shipments, Avg Delay Days, High/Critical Alerts, Active Ports)
* Event counts and average delay grouped by `risk_level`
* Top disruption causes (`issue_type`) ranked by total delay days
* Highest-risk ports/locations filtered by `High` and `Critical` incidents

## 🔮 Future Enhancements

* ☁️ Deploy containerized stack to **AWS EC2** for 24/7 cloud webhook ingestion
* 🔒 Add SSL reverse proxy for production n8n webhooks

🔮 Future Enhancements
☁️ Deploy containerized stack to AWS EC2 for 24/7 cloud webhook ingestion

🔒 Add SSL reverse proxy for production n8n webhooks

