from .database import Base
from sqlalchemy import Column, Integer, String, Boolean

class Order(Base):
    __tablename__ = "orders"
    id = Column(Integer, primary_key=True, index=True)
    item = Column(String, nullable=False)
    qty = Column(Integer, default=1)
    status = Column(String, default="placed")