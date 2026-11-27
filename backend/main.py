from fastapi import FastAPI, HTTPException
from .database import SessionLocal, engine
from .models import Base, Order
from pydantic import BaseModel

app = FastAPI(title="MVP Order Service")

# Create tables once (remove/migrate for production)
Base.metadata.create_all(bind=engine)

class OrderCreate(BaseModel):
    item: str
    qty: int = 1

# ---- GET /orders -------------------------------------------------
@app.get("/orders")
def list_orders():
    db = SessionLocal()
    try:
        return db.query(Order).all()
    finally:
        db.close()

# ---- POST /orders ------------------------------------------------
@app.post("/orders", response_model=OrderCreate)
def place_order(order: OrderCreate):
    db = SessionLocal()
    try:
        db_order = Order(item=order.item, qty=order.qty, status="placed")
        db.add(db_order)
        db.commit()
        db.refresh(db_order)
        return db_order
    finally:
        db.close()