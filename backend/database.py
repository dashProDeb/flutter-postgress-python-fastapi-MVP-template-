from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base

# Adjust password if you changed it during PostgreSQL install
SQLALCHEMY_DATABASE_URL = "postgresql+psycopg2://postgres:your_password@localhost/mvp"

engine = create_engine(SQLALCHEMY_DATABASE_URL, future=True, echo=False)
SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False, future=True)
Base = declarative_base()