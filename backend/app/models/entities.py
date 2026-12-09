import uuid
from datetime import datetime
from sqlalchemy import String, Boolean, DateTime, ForeignKey, Numeric, Text
from sqlalchemy.dialects.postgresql import UUID, JSONB
from sqlalchemy.orm import Mapped, mapped_column
from geoalchemy2 import Geography
from app.database import Base

class Governorate(Base):
    __tablename__ = "governorates"
    id: Mapped[int] = mapped_column(primary_key=True)
    name_en: Mapped[str] = mapped_column(String(80), unique=True)
    name_ar: Mapped[str] = mapped_column(String(80), unique=True)
    slug: Mapped[str] = mapped_column(String(80), unique=True)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)

class Destination(Base):
    __tablename__ = "saved_destinations"
    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), index=True)
    label: Mapped[str] = mapped_column(String(80))
    address: Mapped[str] = mapped_column(Text)
    latitude: Mapped[float]
    longitude: Mapped[float]
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=datetime.utcnow)

class Trip(Base):
    __tablename__ = "trips"
    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    passenger_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), index=True)
    driver_id: Mapped[uuid.UUID | None] = mapped_column(UUID(as_uuid=True), nullable=True, index=True)
    pickup_address: Mapped[str] = mapped_column(Text)
    destination_address: Mapped[str] = mapped_column(Text)
    pickup_location = mapped_column(Geography(geometry_type="POINT", srid=4326), nullable=True)
    destination_location = mapped_column(Geography(geometry_type="POINT", srid=4326), nullable=True)
    estimated_fare: Mapped[float | None] = mapped_column(Numeric(10, 3), nullable=True)
    currency: Mapped[str] = mapped_column(String(3), default="JOD")
    status: Mapped[str] = mapped_column(String(30), default="requested", index=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=datetime.utcnow)
    extra: Mapped[dict] = mapped_column(JSONB, default=dict)
