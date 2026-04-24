# 🏢 Transfer Pricing Intelligence Platform

[![GitHub stars](https://img.shields.io/github/stars/pkverma7750it/transfer-pricing-platform)](https://github.com/pkverma7750it/transfer-pricing-platform/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/pkverma7750it/transfer-pricing-platform)](https://github.com/pkverma7750it/transfer-pricing-platform/network)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Python 3.11+](https://img.shields.io/badge/python-3.11+-blue.svg)](https://www.python.org/downloads/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.104+-green.svg)](https://fastapi.tiangolo.com/)
[![Docker](https://img.shields.io/badge/docker-✓-blue.svg)](https://www.docker.com/)

## 🎯 Overview

Enterprise-grade Transfer Pricing risk analysis platform with JWT authentication, real-time risk scoring, and interactive dashboards. Built for multinational corporations to automate transfer pricing compliance and risk assessment.

## ✨ Features

- 🔐 **JWT Authentication** with role-based access (Admin/Analyst/Auditor)
- 📊 **Real-time Risk Analysis** (0-1000 scoring system)
- 🌍 **Multi-country Support** (USA, India, China, Germany, UK, Singapore)
- 🏭 **Industry Benchmarks** (Manufacturing, Technology, Retail, Services)
- 📈 **Batch Processing** for multiple entities
- 💾 **Analysis History** with localStorage persistence
- 📄 **Export Reports** functionality
- 🐳 **Docker Containerization** for easy deployment
- 🎨 **Interactive Dashboard** with real-time updates

## 🚀 Quick Start

### Prerequisites
- Docker and Docker Compose
- Git
- Python 3.11+ (for local development)

### Clone and Run

```bash
# Clone the repository
git clone https://github.com/pkverma7750it/transfer-pricing-platform.git
cd transfer-pricing-platform

# Start all services
docker-compose -f docker-compose.working.yml up -d

# Access the platform
# Open in browser: http://localhost:8082/docs
# Web Dashboard: open enhanced_tp_dashboard.html
🔑 Demo Credentials
Role	Username	Password	Permissions
👑 Admin	admin	admin123	Full access
📊 Analyst	analyst	analyst123	Can analyze and batch process
👁️ Auditor	auditor	auditor123	Read-only access
📊 API Endpoints
Method	Endpoint	Description	Auth Required
POST	/api/auth/login	Authenticate user	No
POST	/api/v1/analyze-risk	Analyze single entity	Yes
POST	/api/v1/batch-analyze	Batch analysis	Yes (Analyst+)
GET	/api/v1/benchmark/{industry}	Get industry benchmarks	Yes
📈 Sample API Response
json
{
  "entity_id": "US-MFG-001",
  "risk_score": 45,
  "risk_level": "LOW",
  "operating_margin": 12.5,
  "return_on_assets": 8.2,
  "benchmark_range": "8-12%",
  "recommendations": [
    "Maintain current documentation",
    "Annual review sufficient"
  ]
}
🛠️ Technology Stack
Layer	Technology
Backend	FastAPI (Python 3.11)
Authentication	JWT Tokens
Container	Docker & Docker Compose
Frontend	HTML5, CSS3, JavaScript
Database	PostgreSQL (optional)
Cache	Redis (optional)
📁 Project Structure
text
transfer-pricing-platform/
├── services/
│   └── risk-analysis-engine/
│       ├── src/
│       │   └── main.py      # FastAPI application
│       ├── Dockerfile
│       └── requirements.txt
├── enhanced_tp_dashboard.html  # Web dashboard
├── docker-compose.working.yml  # Docker configuration
├── .gitignore
└── README.md
🧪 Testing the API
bash
# Login
curl -X POST http://localhost:8082/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'

# Analyze risk (use token from login response)
curl -X POST http://localhost:8082/api/v1/analyze-risk \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "entity_id": "test-001",
    "fiscal_year": 2024,
    "revenue": 25000000,
    "operating_profit": 2500000,
    "operating_assets": 12000000,
    "industry_code": "MANUFACTURING",
    "country_code": "US"
  }'
🔄 CI/CD Pipeline
This project includes GitHub Actions for:

Automated testing on push

Docker image building

API endpoint validation

🤝 Contributing
Contributions are welcome! Please read CONTRIBUTING.md for guidelines.

📄 License
MIT License - see LICENSE file

👨‍💻 Author
Pk Verma

GitHub: @pkverma7750it

LinkedIn: [Add your LinkedIn]

⭐ Show Your Support
If this project helped you, please give it a ⭐ on GitHub!

📧 Contact
For questions or support, please open an issue on GitHub.
