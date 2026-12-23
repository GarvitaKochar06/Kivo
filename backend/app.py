"""Stateless demo ledger. Run only on loopback with synthetic records."""
from pathlib import Path
from fastapi.responses import FileResponse
from collections import Counter
from datetime import date, timezone, timedelta
from typing import Literal
from fastapi import FastAPI, HTTPException
from pydantic import AwareDatetime, BaseModel, ConfigDict, Field, StrictInt

app = FastAPI(title="Spendex demo ledger")
IST = timezone(timedelta(hours=5, minutes=30))


class Entry(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)
    reference: str = Field(min_length=1, max_length=96)
    kind: Literal["expense", "income", "refund", "internal"]
    status: Literal["posted", "pending", "failed"] = "posted"
    category: str = Field(min_length=1, max_length=48)
    paise: StrictInt = Field(gt=0, le=10**12)
    timestamp: AwareDatetime


class Statement(BaseModel):
    model_config = ConfigDict(extra="forbid")
    day: date
    opening_paise: StrictInt = Field(ge=-10**12, le=10**12)
    budget_paise: StrictInt = Field(ge=0, le=10**12)
    entries: list[Entry] = Field(max_length=1000)


@app.get("/health")
def health():
    return {"status": "ok", "mode": "demo"}


@app.post("/demo/summary")
def summary(request: Statement):
    # Opening balance already accounts for everything before the selected day.
    unique = {}
    for e in request.entries:
        previous = unique.get(e.reference)
        if previous and previous != e:
            raise HTTPException(409, "Conflicting records for a reference")
        unique[e.reference] = e
    totals, categories = Counter(), Counter()
    for e in unique.values():
        if e.timestamp.astimezone(IST).date() != request.day or e.status != "posted":
            continue
        totals[e.kind] += e.paise
        if e.kind == "expense":
            categories[e.category] += e.paise
    spent = totals["expense"]
    balance = request.opening_paise + totals["income"] + totals["refund"] - spent
    return dict(mode="demo", estimated_paise=balance, gross_expenses_paise=spent,
                income_paise=totals["income"], refunds_paise=totals["refund"],
                remaining_budget_paise=request.budget_paise-spent, categories_paise=categories)


root = Path(__file__).resolve().parents[1]


@app.get("/", include_in_schema=False)
def demo():
    return FileResponse(root / "design" / "demo.html")


@app.get("/design", include_in_schema=False)
def design():
    return FileResponse(root / "design" / "choose.html")

