import uuid
from pydantic import BaseModel, Field, ConfigDict

class GovernorateOut(BaseModel):
    id: int
    name_en: str
    name_ar: str
    slug: str
    model_config = ConfigDict(from_attributes=True)

class DestinationCreate(BaseModel):
    user_id: uuid.UUID
    label: str = Field(min_length=1, max_length=80)
    address: str = Field(min_length=1, max_length=500)
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)

class DestinationOut(DestinationCreate):
    id: uuid.UUID
    model_config = ConfigDict(from_attributes=True)

class TripCreate(BaseModel):
    passenger_id: uuid.UUID
    pickup_address: str
    destination_address: str
    pickup_latitude: float = Field(ge=-90, le=90)
    pickup_longitude: float = Field(ge=-180, le=180)
    destination_latitude: float = Field(ge=-90, le=90)
    destination_longitude: float = Field(ge=-180, le=180)

class TripOut(BaseModel):
    id: uuid.UUID
    passenger_id: uuid.UUID
    driver_id: uuid.UUID | None
    pickup_address: str
    destination_address: str
    estimated_fare: float | None
    currency: str
    status: str
    model_config = ConfigDict(from_attributes=True)

    
class GoogleLogin(BaseModel):
    id_token: str = Field(min_length=1)