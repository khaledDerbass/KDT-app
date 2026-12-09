import json
import uuid
from fastapi import APIRouter, Depends, HTTPException, WebSocket, WebSocketDisconnect
from sqlalchemy.orm import Session
from sqlalchemy import select
from app.database import get_db
from app.models.entities import Governorate, Destination, Trip
from app.schemas import GovernorateOut, DestinationCreate, DestinationOut, TripCreate, TripOut

router = APIRouter()

@router.get("/governorates", response_model=list[GovernorateOut])
def list_governorates(db: Session = Depends(get_db)):
    return db.scalars(select(Governorate).where(Governorate.is_active == True).order_by(Governorate.name_en)).all()

@router.post("/destinations", response_model=DestinationOut, status_code=201)
def save_destination(payload: DestinationCreate, db: Session = Depends(get_db)):
    item = Destination(**payload.model_dump())
    db.add(item)
    db.commit()
    db.refresh(item)
    return item

@router.get("/destinations", response_model=list[DestinationOut])
def list_destinations(user_id: uuid.UUID, db: Session = Depends(get_db)):
    return db.scalars(select(Destination).where(Destination.user_id == user_id).order_by(Destination.created_at.desc())).all()

@router.post("/trips", response_model=TripOut, status_code=201)
def request_trip(payload: TripCreate, db: Session = Depends(get_db)):
    trip = Trip(
        passenger_id=payload.passenger_id,
        pickup_address=payload.pickup_address,
        destination_address=payload.destination_address,
        pickup_location=f"SRID=4326;POINT({payload.pickup_longitude} {payload.pickup_latitude})",
        destination_location=f"SRID=4326;POINT({payload.destination_longitude} {payload.destination_latitude})",
        status="requested",
    )
    db.add(trip)
    db.commit()
    db.refresh(trip)
    return trip

@router.get("/trips/{trip_id}", response_model=TripOut)
def get_trip(trip_id: uuid.UUID, db: Session = Depends(get_db)):
    trip = db.get(Trip, trip_id)
    if not trip:
        raise HTTPException(status_code=404, detail="Trip not found")
    return trip

@router.websocket("/ws/drivers/{driver_id}")
async def driver_location_socket(websocket: WebSocket, driver_id: str):
    # Development transport only: add JWT verification, Redis persistence/pub-sub,
    # rate limits, and authorization before production use.
    await websocket.accept()
    try:
        while True:
            raw = await websocket.receive_text()
            try:
                location = json.loads(raw)
                lat = float(location["latitude"])
                lon = float(location["longitude"])
                if not (-90 <= lat <= 90 and -180 <= lon <= 180):
                    raise ValueError("Coordinates out of range")
                await websocket.send_json({"type": "location_ack", "driver_id": driver_id})
            except (ValueError, KeyError, TypeError, json.JSONDecodeError):
                await websocket.send_json({"type": "error", "message": "Invalid location payload"})
    except WebSocketDisconnect:
        pass
