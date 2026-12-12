import uuid
import secrets
from google.oauth2 import id_token
from google.auth.transport import requests as google_requests
from google.auth.exceptions import GoogleAuthError
from datetime import datetime, timedelta, timezone
from typing import Literal
import jwt
from pwdlib import PasswordHash
from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel, Field, ConfigDict
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session
from app.database import get_db
from app.core.config import settings
from app.models.account import Account

router = APIRouter(prefix='/auth', tags=['Authentication'])
hasher = PasswordHash.recommended()
dummy_hash = hasher.hash('not-a-real-account-password')
bearer = HTTPBearer()

class Registration(BaseModel):
    email: str = Field(min_length=3, max_length=254, pattern=r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
    name: str = Field(min_length=1, max_length=100)
    password: str = Field(min_length=12, max_length=128)
    role: Literal['passenger', 'driver']

class Login(BaseModel):
    email: str = Field(max_length=254)
    password: str = Field(max_length=128)

class GoogleLogin(BaseModel):
    id_token: str = Field(
        min_length=1,
        max_length=10000
    )

    role: Literal["passenger", "driver"]

class AccountOut(BaseModel):
    id: uuid.UUID
    email: str
    name: str
    role: str
    model_config = ConfigDict(from_attributes=True)

def secret():
    if len(settings.jwt_secret) < 32:
        raise HTTPException(503, 'Configure a random JWT_SECRET of at least 32 characters')
    return settings.jwt_secret
def create_access_token(account: Account):
    now = datetime.now(timezone.utc)

    return jwt.encode(
        {
            "sub": str(account.id),
            "iat": now,
            "exp": now + timedelta(
                minutes=settings.access_token_minutes
            ),
            "iss": "kdt"
        },
        secret(),
        algorithm="HS256"
    )

@router.post('/register', response_model=AccountOut, status_code=201)
def register(payload: Registration, db: Session = Depends(get_db)):
    account = Account(email=payload.email.lower(), name=payload.name.strip(), role=payload.role, password_hash=hasher.hash(payload.password))
    if not account.name:
        raise HTTPException(422, 'Name cannot be blank')
    db.add(account)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(409, 'Account already exists')
    db.refresh(account)
    return account

@router.post("/login")
def login(
    payload: Login,
    db: Session = Depends(get_db)
):
    account = db.scalar(
        select(Account).where(
            Account.email == payload.email.strip().lower()
        )
    )

    valid = hasher.verify(
        payload.password,
        account.password_hash if account else dummy_hash
    )

    if not account or not valid:
        raise HTTPException(401, "Invalid credentials")

    return {
        "access_token": create_access_token(account),
        "token_type": "bearer"
    }

def current_account(credentials: HTTPAuthorizationCredentials = Depends(bearer), db: Session = Depends(get_db)):
    try:
        claims = jwt.decode(credentials.credentials, secret(), algorithms=['HS256'], issuer='kdt', options={'require': ['sub', 'exp', 'iat', 'iss']})
        account = db.get(Account, uuid.UUID(claims['sub']))
    except (jwt.InvalidTokenError, ValueError, TypeError):
        raise HTTPException(401, 'Invalid token')
    if not account:
        raise HTTPException(401, 'Invalid account')
    return account

@router.get('/me', response_model=AccountOut)
def me(account: Account = Depends(current_account)):
    return account


@router.post("/google")
def google_login(
    payload: GoogleLogin,
    db: Session = Depends(get_db)
):
    if not settings.google_client_id:
        raise HTTPException(
            503,
            "Google authentication is not configured"
        )

    # Validate JWT configuration before creating accounts.
    secret()

    try:
        claims = id_token.verify_oauth2_token(
            payload.id_token,
            google_requests.Request(),
            settings.google_client_id
        )

    except ValueError:
        raise HTTPException(
            401,
            "Invalid Google ID token"
        )

    except GoogleAuthError:
        raise HTTPException(
            503,
            "Google authentication unavailable"
        )

    if claims.get("email_verified") is not True:
        raise HTTPException(
            401,
            "Google email is not verified"
        )

    google_sub = claims.get("sub")
    email = claims.get("email", "").strip().lower()
    name = claims.get("name", "").strip()

    if not google_sub or not email:
        raise HTTPException(
            401,
            "Invalid Google account"
        )

    if not name:
        name = email.split("@")[0]

    # Find an existing Google account.
    account = db.scalar(
        select(Account).where(
            Account.google_sub == google_sub
        )
    )

    if account:
        if account.role != payload.role:
            raise HTTPException(
                403,
                "Account belongs to another application"
            )

    else:
        # Do not automatically link existing accounts
        # based only on matching email addresses.
        existing = db.scalar(
            select(Account).where(
                Account.email == email
            )
        )

        if existing:
            raise HTTPException(
                409,
                "Email already registered. "
                "Sign in using your existing account."
            )

        # Driver onboarding requires a separate
        # verification and approval workflow.
        if payload.role == "driver":
            raise HTTPException(
                403,
                "Driver registration requires approval"
            )

        account = Account(
            email=email,
            name=name[:100],
            role="passenger",
            google_sub=google_sub,
            password_hash=hasher.hash(
                secrets.token_urlsafe(48)
            )
        )

        db.add(account)

        try:
            db.commit()

        except IntegrityError:
            db.rollback()

            raise HTTPException(
                409,
                "Account already exists"
            )

        db.refresh(account)

    return {
        "access_token": create_access_token(account),
        "token_type": "bearer"
    }