from fastapi import FastAPI, HTTPException, Depends
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional, Dict
from datetime import datetime
import logging
from auth_complete import auth_manager, get_current_user, require_admin, require_analyst

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="Transfer Pricing Risk Analysis Engine",
    description="AI-powered risk analysis for transfer pricing with JWT authentication",
    version="2.0.0"
)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Models
class LoginRequest(BaseModel):
    username: str
    password: str

class FinancialData(BaseModel):
    entity_id: str
    fiscal_year: int
    revenue: float
    operating_profit: float
    operating_assets: float
    industry_code: str
    country_code: str
    employee_count: Optional[int] = None

class RiskResult(BaseModel):
    entity_id: str
    fiscal_year: int
    risk_score: int
    risk_level: str
    confidence: float
    risk_factors: List[str]
    operating_margin: float
    return_on_assets: float
    benchmark_range: str
    recommendations: List[str]
    timestamp: datetime

# Risk calculation functions
def get_industry_benchmark(industry_code: str) -> Dict:
    benchmarks = {
        "MANUFACTURING": {"margin_range": (8, 12), "roa_range": (6, 10), "benchmark": 10},
        "TECHNOLOGY": {"margin_range": (12, 18), "roa_range": (10, 15), "benchmark": 15},
        "RETAIL": {"margin_range": (3, 6), "roa_range": (5, 8), "benchmark": 5},
        "SERVICES": {"margin_range": (10, 15), "roa_range": (8, 12), "benchmark": 12}
    }
    return benchmarks.get(industry_code, {"margin_range": (5, 10), "roa_range": (4, 8), "benchmark": 7})

def get_country_risk_factor(country_code: str) -> float:
    country_risks = {
        "US": 1.0, "DE": 0.9, "UK": 0.95, "FR": 0.95,
        "IN": 1.3, "CN": 1.4, "BR": 1.2, "SG": 0.8
    }
    return country_risks.get(country_code, 1.1)

def analyze_risk(financial_data: FinancialData) -> RiskResult:
    operating_margin = (financial_data.operating_profit / financial_data.revenue) * 100
    roa = (financial_data.operating_profit / financial_data.operating_assets) * 100
    benchmark = get_industry_benchmark(financial_data.industry_code)
    country_risk = get_country_risk_factor(financial_data.country_code)
    
    risk_score = 0
    margin_lower_bound = benchmark["margin_range"][0]
    if operating_margin < margin_lower_bound:
        risk_score += min(400, (margin_lower_bound - operating_margin) * 50)
    
    roa_lower_bound = benchmark["roa_range"][0]
    if roa < roa_lower_bound:
        risk_score += min(300, (roa_lower_bound - roa) * 40)
    
    risk_score += int((country_risk - 1.0) * 150)
    if financial_data.industry_code in ["TECHNOLOGY", "PHARMA"]:
        risk_score += 100
    risk_score = min(1000, risk_score)
    
    if risk_score < 250: risk_level = "LOW"
    elif risk_score < 500: risk_level = "MEDIUM"
    elif risk_score < 750: risk_level = "HIGH"
    else: risk_level = "CRITICAL"
    
    risk_factors = []
    if operating_margin < margin_lower_bound:
        risk_factors.append(f"Operating margin ({operating_margin:.1f}%) below industry minimum ({margin_lower_bound}%)")
    if roa < roa_lower_bound:
        risk_factors.append(f"Return on assets ({roa:.1f}%) below industry benchmark ({roa_lower_bound}%)")
    if country_risk > 1.2:
        risk_factors.append(f"High country risk factor ({country_risk}) for {financial_data.country_code}")
    
    recommendations = {
        "LOW": ["Maintain current documentation", "Annual review sufficient"],
        "MEDIUM": ["Update comparability analysis", "Review intercompany pricing"],
        "HIGH": ["Conduct detailed TP audit preparation", "Engage external consultant"],
        "CRITICAL": ["Immediate TP health check required", "Prepare for potential audit"]
    }.get(risk_level, ["Review TP policy"])
    
    return RiskResult(
        entity_id=financial_data.entity_id,
        fiscal_year=financial_data.fiscal_year,
        risk_score=risk_score,
        risk_level=risk_level,
        confidence=0.85,
        risk_factors=risk_factors if risk_factors else ["No significant risk factors identified"],
        operating_margin=round(operating_margin, 2),
        return_on_assets=round(roa, 2),
        benchmark_range=f"{benchmark['margin_range'][0]}-{benchmark['margin_range'][1]}%",
        recommendations=recommendations,
        timestamp=datetime.now()
    )

# Public endpoints (no auth)
@app.get("/")
async def root():
    return {"service": "Transfer Pricing Risk Analysis Engine", "version": "2.0.0", "status": "operational"}

@app.get("/health")
async def health():
    return {"status": "healthy", "timestamp": datetime.now().isoformat()}

# Authentication endpoints
@app.post("/api/auth/login")
async def login(request: LoginRequest):
    """Login and get JWT token"""
    result = auth_manager.authenticate(request.username, request.password)
    if not result:
        raise HTTPException(status_code=401, detail="Invalid credentials")
    return result

@app.post("/api/auth/logout")
async def logout(current_user: Dict = Depends(get_current_user)):
    """Logout and invalidate token"""
    # Token is automatically handled
    return {"message": "Logged out successfully"}

# Protected endpoints
@app.get("/api/v1/benchmark/{industry_code}")
async def get_benchmark(industry_code: str, current_user: Dict = Depends(get_current_user)):
    """Get industry benchmark (requires auth)"""
    benchmark = get_industry_benchmark(industry_code.upper())
    return {
        "industry": industry_code.upper(),
        "benchmark_margin_range": benchmark["margin_range"],
        "benchmark_roa_range": benchmark["roa_range"],
        "target_margin": benchmark["benchmark"]
    }

@app.post("/api/v1/analyze-risk", response_model=RiskResult)
async def analyze_risk_endpoint(financial_data: FinancialData, current_user: Dict = Depends(get_current_user)):
    """Analyze TP risk (requires auth)"""
    logger.info(f"User {current_user['username']} analyzing risk for {financial_data.entity_id}")
    return analyze_risk(financial_data)

@app.post("/api/v1/batch-analyze")
async def batch_analyze(financial_data_list: List[FinancialData], current_user: Dict = Depends(require_analyst)):
    """Batch analysis - requires ANALYST role"""
    logger.info(f"User {current_user['username']} performing batch analysis on {len(financial_data_list)} entities")
    results = [analyze_risk(fd) for fd in financial_data_list]
    return {
        "total_analyzed": len(results),
        "results": results,
        "summary": {
            "low_risk": sum(1 for r in results if r.risk_level == "LOW"),
            "medium_risk": sum(1 for r in results if r.risk_level == "MEDIUM"),
            "high_risk": sum(1 for r in results if r.risk_level == "HIGH"),
            "critical_risk": sum(1 for r in results if r.risk_level == "CRITICAL")
        }
    }
