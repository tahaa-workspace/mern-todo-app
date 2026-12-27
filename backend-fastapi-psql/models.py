from typing import Optional
from pydantic import BaseModel, Field

class CategoryCreate(BaseModel):
    name: str = Field(..., min_length=1)
    
class TodoCreate(BaseModel):
    title: str = Field(..., min_length=1)
    completed: bool = False
    category_id : Optional[int] = None

class TodoUpdate(BaseModel):
    title: Optional[str] = None
    completed: Optional[bool] = None
    category_id : Optional[int] = None
    