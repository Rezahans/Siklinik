from sqlalchemy import Column, Integer, String, DateTime, ForeignKey, Text
from sqlalchemy.orm import relationship
from datetime import datetime
from app.db import Base

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, unique=True, index=True)
    hashed_password = Column(String)
    role = Column(String, default="doctor") # doctor, admin

class Appointment(Base):
    __tablename__ = "appointments"

    id = Column(Integer, primary_key=True, index=True)
    patient_name = Column(String, index=True)
    nik = Column(String, index=True)
    complaint = Column(Text)
    triage_result = Column(String) # urgent, normal
    status = Column(String, default="waiting") # waiting, in_progress, done
    created_at = Column(DateTime, default=datetime.utcnow)
