from fastapi import FastAPI, WebSocket, Depends, HTTPException, status, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import OAuth2PasswordRequestForm
from pydantic import BaseModel
from sqlalchemy.orm import Session
from typing import List

from app.db import engine, Base, get_db
from app.models.db_models import User, Appointment
from app.auth import get_password_hash, verify_password, create_access_token, get_current_user
from app.services.ai_service import screening_text

# Create Tables
Base.metadata.create_all(bind=engine)

app = FastAPI(title="Clinic AI Backend")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def read_root():
    return {"message": "Welcome to Clinic AI Backend"}

@app.get("/auth/register")
def register_info():
    return {"message": "Please use POST to register"}

# --- Pydantic Models ---
class AppointmentCreate(BaseModel):
    patient_name: str
    nik: str
    complaint: str

class AppointmentResponse(AppointmentCreate):
    id: int
    triage_result: str
    status: str
    class Config:
        orm_mode = True

class Token(BaseModel):
    access_token: str
    token_type: str

# --- WebSocket Manager ---
class ConnectionManager:
    def __init__(self):
        self.active_connections: List[WebSocket] = []

    async def connect(self, websocket: WebSocket):
        await websocket.accept()
        self.active_connections.append(websocket)

    def disconnect(self, websocket: WebSocket):
        self.active_connections.remove(websocket)

    async def broadcast(self, message: str):
        for connection in self.active_connections:
            await connection.send_text(message)

manager = ConnectionManager()

# --- Auth Routes ---
@app.post("/auth/register")
def register(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    # Only for dev/setup purposes
    user = db.query(User).filter(User.username == form_data.username).first()
    if user:
        raise HTTPException(status_code=400, detail="Username already registered")
    hashed_password = get_password_hash(form_data.password)
    db_user = User(username=form_data.username, hashed_password=hashed_password)
    db.add(db_user)
    db.commit()
    return {"message": "User created"}

@app.post("/auth/login", response_model=Token)
async def login_for_access_token(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    user = db.query(User).filter(User.username == form_data.username).first()
    if not user or not verify_password(form_data.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect username or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    access_token = create_access_token(data={"sub": user.username})
    return {"access_token": access_token, "token_type": "bearer"}

# --- AI & Booking Routes ---
@app.post('/ai/screen')
async def ai_screen(message: str):
    return screening_text(message)

@app.post("/appointments", response_model=AppointmentResponse)
async def create_appointment(appt: AppointmentCreate, db: Session = Depends(get_db)):
    # 1. Auto-screen
    screen_res = screening_text(appt.complaint)
    triage = screen_res['triage']
    
    # 2. Save to DB
    db_appt = Appointment(
        patient_name=appt.patient_name,
        nik=appt.nik,
        complaint=appt.complaint,
        triage_result=triage,
        status="waiting"
    )
    db.add(db_appt)
    db.commit()
    db.refresh(db_appt)
    
    # 3. Notify WebSocket
    await manager.broadcast("update_queue")
    
    return db_appt

@app.get("/appointments", response_model=List[AppointmentResponse])
async def get_appointments(db: Session = Depends(get_db)):
    # Public endpoint to see queue (or restrict to auth if needed)
    return db.query(Appointment).filter(Appointment.status != "done").all()

@app.put("/appointments/{id}/status")
async def update_status(id: int, status: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)):
    appt = db.query(Appointment).filter(Appointment.id == id).first()
    if not appt:
        raise HTTPException(status_code=404, detail="Appointment not found")
    
    appt.status = status
    db.commit()
    
    await manager.broadcast("update_queue")
    return {"message": "Status updated"}

# --- WebSocket ---
@app.websocket("/ws/queue")
async def websocket_endpoint(websocket: WebSocket):
    await manager.connect(websocket)
    try:
        while True:
            await websocket.receive_text()
    except WebSocketDisconnect:
        manager.disconnect(websocket)
