from fastapi import HTTPException, Security, Depends
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from datetime import datetime, timedelta
import hashlib
import hmac
import secrets
import json
from typing import Dict, Optional

# Simple token storage (in production, use Redis)
tokens_db = {}

class AuthManager:
    def __init__(self):
        # Demo users (in production, use database with hashed passwords)
        self.users = {
            "admin": {
                "password_hash": self._hash_password("admin123"),
                "role": "ADMIN",
                "permissions": ["read", "write", "delete", "analyze"]
            },
            "analyst": {
                "password_hash": self._hash_password("analyst123"),
                "role": "ANALYST",
                "permissions": ["read", "analyze"]
            },
            "auditor": {
                "password_hash": self._hash_password("auditor123"),
                "role": "AUDITOR",
                "permissions": ["read"]
            }
        }
    
    def _hash_password(self, password: str) -> str:
        """Simple password hashing (in production use bcrypt)"""
        return hashlib.sha256(password.encode()).hexdigest()
    
    def authenticate(self, username: str, password: str) -> Optional[Dict]:
        """Authenticate user and return token"""
        if username in self.users:
            if self.users[username]["password_hash"] == self._hash_password(password):
                # Generate token
                token = secrets.token_urlsafe(32)
                tokens_db[token] = {
                    "username": username,
                    "role": self.users[username]["role"],
                    "permissions": self.users[username]["permissions"],
                    "created_at": datetime.now().isoformat(),
                    "expires_at": (datetime.now() + timedelta(hours=24)).isoformat()
                }
                return {
                    "token": token,
                    "username": username,
                    "role": self.users[username]["role"],
                    "expires_in": 86400
                }
        return None
    
    def verify_token(self, token: str) -> Optional[Dict]:
        """Verify token and return user info"""
        if token in tokens_db:
            token_data = tokens_db[token]
            expires_at = datetime.fromisoformat(token_data["expires_at"])
            if expires_at > datetime.now():
                return token_data
            else:
                # Remove expired token
                del tokens_db[token]
        return None
    
    def logout(self, token: str) -> bool:
        """Invalidate token"""
        if token in tokens_db:
            del tokens_db[token]
            return True
        return False

# Create global auth manager
auth_manager = AuthManager()

# Security scheme
security = HTTPBearer(auto_error=False)

async def get_current_user(credentials: Optional[HTTPAuthorizationCredentials] = Security(security)):
    """Get current user from token"""
    if not credentials:
        raise HTTPException(status_code=401, detail="Not authenticated")
    
    token = credentials.credentials
    user_data = auth_manager.verify_token(token)
    
    if not user_data:
        raise HTTPException(status_code=401, detail="Invalid or expired token")
    
    return user_data

async def require_admin(current_user: Dict = Depends(get_current_user)):
    """Require admin role"""
    if current_user["role"] != "ADMIN":
        raise HTTPException(status_code=403, detail="Admin access required")
    return current_user

async def require_analyst(current_user: Dict = Depends(get_current_user)):
    """Require analyst role or higher"""
    if current_user["role"] not in ["ADMIN", "ANALYST"]:
        raise HTTPException(status_code=403, detail="Analyst access required")
    return current_user
