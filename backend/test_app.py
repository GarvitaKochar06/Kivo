import unittest
from fastapi import HTTPException
from pydantic import ValidationError
from app import Statement, summary


def row(amount, kind="expense", **extra):
    return dict(reference=str(amount), kind=kind, category="Demo", paise=amount,
                timestamp="2026-03-31T18:30:00Z") | extra


def run(*rows):
    return summary(Statement(day="2026-04-01", opening_paise=0, budget_paise=150000, entries=rows))


class TestLedger(unittest.TestCase):
    def test_day(self):
        result = run(row(10000000,"income"),row(25000),row(65000),row(120000))
        self.assertEqual(result["estimated_paise"],9790000)
        self.assertEqual(result["remaining_budget_paise"],-60000)

    def test_ignore(self):
        self.assertEqual(run(row(5,"internal"),row(7,status="failed"),row(8,status="pending"),
                             row(1,timestamp="2026-03-31T18:29:59Z"))["estimated_paise"],0)

    def test_refund_duplicate(self):
        result=run(row(125),row(125),row(50,"refund"))
        self.assertEqual(result["estimated_paise"],-75)
        self.assertEqual(result["gross_expenses_paise"],125)

    def test_conflict(self):
        with self.assertRaises(HTTPException):
            run(row(12), row(13,reference="12"))

    def test_bad_input(self):
        for value in [0,-3,1.2,True,"1"]:
            with self.assertRaises(ValidationError):
                run(row(value))


class TestTransport(unittest.TestCase):
    def test_api(self):
        from fastapi.testclient import TestClient
        from app import app
        with TestClient(app) as client:
            self.assertEqual(client.get("/health").json()["mode"], "demo")
            payload = dict(day="2026-04-01", opening_paise=10000,
                           budget_paise=5000, entries=[row(3225)])
            self.assertEqual(client.post("/demo/summary", json=payload).json()["estimated_paise"], 6775)
            payload["entries"] = [row(0)]
            self.assertEqual(client.post("/demo/summary", json=payload).status_code, 422)
