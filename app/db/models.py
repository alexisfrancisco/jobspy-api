"""SQLAlchemy models for persisted application data."""
from datetime import datetime
from typing import Dict, Optional

from sqlalchemy import Boolean, DateTime, Float, Integer, JSON, String, Text, func
from sqlalchemy.orm import Mapped, mapped_column

from app.db.database import Base


class TrackedJob(Base):
    """A job saved for tracking through the application pipeline."""

    __tablename__ = "tracked_jobs"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    job_url: Mapped[str] = mapped_column(String(2048), unique=True, index=True, nullable=False)
    title: Mapped[str] = mapped_column(String(500), nullable=False)
    company: Mapped[str] = mapped_column(String(500), nullable=False)
    location: Mapped[Optional[str]] = mapped_column(String(500))
    posted_date: Mapped[Optional[str]] = mapped_column(String(100))
    job_type: Mapped[Optional[str]] = mapped_column(String(100))
    is_remote: Mapped[bool] = mapped_column(Boolean, nullable=False, default=False)
    min_amount: Mapped[Optional[float]] = mapped_column(Float)
    max_amount: Mapped[Optional[float]] = mapped_column(Float)
    currency: Mapped[Optional[str]] = mapped_column(String(20))
    description: Mapped[Optional[str]] = mapped_column(Text)
    status: Mapped[str] = mapped_column(String(20), nullable=False, default="saved", index=True)
    raw_data: Mapped[Optional[Dict]] = mapped_column(JSON)
    saved_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now()
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now(), onupdate=func.now()
    )