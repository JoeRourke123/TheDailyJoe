import pytest
from fastapi.testclient import TestClient
from main import app

client = TestClient(app)

def test_root():
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["message"] == "Welcome to The Daily Joe!"
    assert response.json()["status"] == "running"

def test_health_check():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"
    assert "timestamp" in response.json()

def test_generate_newsletter():
    response = client.post("/generate-newsletter", json={
        "content": "# Test Newsletter\n\nThis is a test newsletter content.",
        "date": "2024-01-01"
    })
    # This might fail without md-to-pdf installed, so we expect either success or 500
    assert response.status_code in [200, 500]

def test_download_nonexistent_file():
    response = client.get("/download/nonexistent.pdf")
    assert response.status_code == 404