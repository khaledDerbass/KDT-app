from sqlalchemy import select
from app.database import SessionLocal, initialize_database
from app.models.entities import Governorate

GOVERNORATES = [
    ("Amman", "عمّان", "amman"),
    ("Irbid", "إربد", "irbid"),
    ("Zarqa", "الزرقاء", "zarqa"),
    ("Balqa", "البلقاء", "balqa"),
    ("Madaba", "مادبا", "madaba"),
    ("Karak", "الكرك", "karak"),
    ("Tafileh", "الطفيلة", "tafileh"),
    ("Ma'an", "معان", "maan"),
    ("Aqaba", "العقبة", "aqaba"),
    ("Jerash", "جرش", "jerash"),
    ("Ajloun", "عجلون", "ajloun"),
    ("Mafraq", "المفرق", "mafraq"),
]

if __name__ == "__main__":
    initialize_database()
    with SessionLocal() as db:
        for en, ar, slug in GOVERNORATES:
            existing = db.scalar(select(Governorate).where(Governorate.slug == slug))
            if not existing:
                db.add(Governorate(name_en=en, name_ar=ar, slug=slug))
        db.commit()
    print("Jordan's 12 governorates seeded.")
