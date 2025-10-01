"""
This can be used to validate a subset of fields with a Pydantic model.
"""
from pydantic import BaseModel


# pydantic models for the data
class Elements(BaseModel):
    id: int
    team: int
    element_type: int
    _dlt_load_id: str


class Teams(BaseModel):
    id: int
    name: str
    short_name: str
    _dlt_load_id: str


class Events(BaseModel):
    id: int
    _dlt_load_id: str


class ElementTypes(BaseModel):
    id: int
    plural_name: str
    plural_name_short: str
    singular_name: str
    singular_name_short: str
    _dlt_load_id: str

class Fixtures(BaseModel):
    id: int
    _dlt_load_id: str
