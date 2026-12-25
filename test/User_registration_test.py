import pytest
from flask import Flask
from app import app, db, User

@pytest.fixture
def client():
    app.config['TESTING'] = True
    app.config['SQLALCHEMY_DATABASE_URI'] = 'http://localhost:5001'
    client = app.test_client()

    with app.app_context():
        db.create_all()

    yield client

    with app.app_context():
        db.drop_all()

def test_register_user(client):
    response = client.post('/register', json={
        'username': 'testuser',
        'email': 'testuser@example.com',
        'password': 'StrongPassword123!'
    })
    assert response.status_code == 201
    assert b'User registered successfully' in response.data

    with app.app_context():
        user = User.query.filter_by(username='testuser').first()
        assert user is not None
        assert user.email == 'testuser@example.com'

def test_register_user_weak_password(client):
    response = client.post('/register', json={
        'username': 'testuser2',
        'email': 'testuser2@example.com',
        'password': 'weak'
    })
    assert response.status_code == 400
    assert b'Password does not meet strength requirements' in response.data

def test_register_user_duplicate_email(client):
    client.post('/register', json={
        'username': 'testuser3',
        'email': 'duplicate@example.com',
        'password': 'StrongPassword123!'
    })
    response = client.post('/register', json={
        'username': 'testuser4',
        'email': 'duplicate@example.com',
        'password': 'AnotherStrongPassword123!'
    })
    assert response.status_code == 500
    assert b'Registration failed' in response.data