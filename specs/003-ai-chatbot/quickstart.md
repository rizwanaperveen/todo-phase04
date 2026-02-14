# Quickstart Guide: Todo AI Chatbot (Phase III)

**Date**: 2026-02-04
**Feature**: 003-ai-chatbot
**Purpose**: Setup, development, and testing instructions

## Overview

This guide provides step-by-step instructions to set up, develop, and test the Todo AI Chatbot feature. Follow these instructions to get the chatbot running locally and verify all functionality.

## Prerequisites

### Required Software
- **Python**: 3.11 or higher
- **Node.js**: 18 or higher
- **PostgreSQL**: 14 or higher (or Neon Serverless account)
- **Git**: For version control

### Required Accounts
- **Cohere API**: Sign up at https://cohere.com and obtain API key
- **Neon Database**: Sign up at https://neon.tech and create database (or use local PostgreSQL)

### Development Tools
- **Code Editor**: VS Code, PyCharm, or similar
- **API Client**: Postman, Insomnia, or curl for testing
- **Browser**: Chrome, Firefox, or Safari for frontend testing

---

## Environment Setup

### 1. Clone Repository

```bash
git clone <repository-url>
cd todo-part3
git checkout 003-ai-chatbot
```

### 2. Backend Setup

**Install Python Dependencies**:
```bash
cd backend
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
```

**Create `.env` File**:
```bash
# backend/.env
DATABASE_URL=postgresql://user:password@localhost:5432/todo_db
COHERE_API_KEY=your_cohere_api_key_here
SECRET_KEY=your_secret_key_for_jwt
ENVIRONMENT=development
```

**Run Database Migrations**:
```bash
alembic upgrade head
```

**Verify Database Tables**:
```bash
# Connect to database and verify tables exist
psql $DATABASE_URL -c "\dt"
# Should show: conversations, messages, tasks
```

### 3. Frontend Setup

**Install Node Dependencies**:
```bash
cd frontend
npm install
```

**Create `.env.local` File**:
```bash
# frontend/.env.local
NEXT_PUBLIC_API_URL=http://localhost:8000
```

---

## Running the Application

### Start Backend Server

```bash
cd backend
source venv/bin/activate  # On Windows: venv\Scripts\activate
uvicorn src.main:app --reload --port 8000
```

**Verify Backend Running**:
- Open http://localhost:8000/docs
- Should see FastAPI Swagger UI with API documentation
- Check health endpoint: http://localhost:8000/health

### Start Frontend Server

```bash
cd frontend
npm run dev
```

**Verify Frontend Running**:
- Open http://localhost:3000
- Should see Todo application with chatbot icon in bottom-right corner

---

## Testing the Chatbot

### Manual Testing via UI

**Test User Story 1: Add Tasks**

1. Click chatbot icon in bottom-right corner
2. Type: "Add buy groceries"
3. Verify response: "✓ Added task: buy groceries"
4. Check task list to confirm task was created

**Test User Story 2: List Tasks**

1. In chat, type: "Show my tasks"
2. Verify response lists all tasks with completion status
3. Try variations: "What do I need to do?", "List my todos"

**Test User Story 3: Complete Tasks**

1. In chat, type: "Mark buy groceries as done"
2. Verify response: "✓ Completed: buy groceries"
3. Check task list to confirm task is marked complete

**Test User Story 4: Update Tasks**

1. In chat, type: "Change buy groceries to buy groceries and milk"
2. Verify response: "✓ Updated task: buy groceries and milk"
3. Check task list to confirm task title updated

**Test User Story 5: Delete Tasks**

1. In chat, type: "Delete buy groceries and milk"
2. Verify response: "✓ Deleted task: buy groceries and milk"
3. Check task list to confirm task removed

### API Testing via curl

**Create Conversation and Add Task**:
```bash
curl -X POST http://localhost:8000/api/user_123/chat \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <your_jwt_token>" \
  -d '{
    "message": "Add buy groceries"
  }'
```

**Expected Response**:
```json
{
  "conversation_id": "550e8400-e29b-41d4-a716-446655440000",
  "response": "✓ Added task: buy groceries",
  "tool_calls": [
    {
      "tool_name": "add_task",
      "parameters": {
        "title": "buy groceries",
        "user_id": "user_123"
      },
      "result": {
        "success": true,
        "task": {
          "id": 1,
          "title": "buy groceries",
          "completed": false
        }
      }
    }
  ]
}
```

**Continue Conversation**:
```bash
curl -X POST http://localhost:8000/api/user_123/chat \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <your_jwt_token>" \
  -d '{
    "conversation_id": "550e8400-e29b-41d4-a716-446655440000",
    "message": "Show my tasks"
  }'
```

---

## Running Tests

### Backend Tests

**Run All Tests**:
```bash
cd backend
pytest
```

**Run Specific Test Suites**:
```bash
# MCP tool tests
pytest tests/test_mcp_tools.py -v

# Agent behavior tests
pytest tests/test_agent.py -v

# Chat API integration tests
pytest tests/test_chat_api.py -v
```

**Run with Coverage**:
```bash
pytest --cov=src --cov-report=html
open htmlcov/index.html  # View coverage report
```

### Frontend Tests

**Run All Tests**:
```bash
cd frontend
npm test
```

**Run Specific Test**:
```bash
npm test -- ChatBot.test.tsx
```

**Run with Coverage**:
```bash
npm test -- --coverage
```

---

## Troubleshooting

### Backend Issues

**Issue: Database connection failed**
- **Solution**: Verify DATABASE_URL in .env file
- **Check**: Run `psql $DATABASE_URL` to test connection
- **Fix**: Ensure PostgreSQL is running and credentials are correct

**Issue: Cohere API error**
- **Solution**: Verify COHERE_API_KEY in .env file
- **Check**: Test API key with simple Cohere API call
- **Fix**: Regenerate API key if invalid

**Issue: MCP tools not working**
- **Solution**: Check MCP server initialization logs
- **Check**: Verify all 5 tools registered on startup
- **Fix**: Review tool implementation for errors

**Issue: Migrations failed**
- **Solution**: Check database permissions
- **Check**: Run `alembic current` to see current migration
- **Fix**: Run `alembic downgrade -1` then `alembic upgrade head`

### Frontend Issues

**Issue: Chatbot icon not visible**
- **Solution**: Check browser console for errors
- **Check**: Verify ChatBot component is imported in layout
- **Fix**: Clear browser cache and reload

**Issue: API requests failing**
- **Solution**: Verify NEXT_PUBLIC_API_URL in .env.local
- **Check**: Open browser DevTools Network tab
- **Fix**: Ensure backend is running on correct port

**Issue: Authentication errors**
- **Solution**: Check JWT token in request headers
- **Check**: Verify token is not expired
- **Fix**: Re-authenticate to get fresh token

### Common Errors

**Error: "Conversation not found"**
- **Cause**: Invalid conversation_id or user_id mismatch
- **Fix**: Start new conversation or verify conversation belongs to user

**Error: "Task not found"**
- **Cause**: Task ID doesn't exist or belongs to different user
- **Fix**: List tasks to get valid task IDs

**Error: "I'm having trouble right now"**
- **Cause**: Cohere API error or MCP tool failure
- **Fix**: Check backend logs for detailed error, verify API key and database connection

---

## Development Workflow

### Adding New Features

1. **Create Feature Branch**:
   ```bash
   git checkout -b feature/new-chatbot-feature
   ```

2. **Update Data Model** (if needed):
   - Modify SQLModel entities in `backend/src/models/`
   - Create migration: `alembic revision --autogenerate -m "description"`
   - Run migration: `alembic upgrade head`

3. **Implement Backend Changes**:
   - Add/modify MCP tools in `backend/src/mcp/tools.py`
   - Update agent logic in `backend/src/agent/cohere_agent.py`
   - Add tests in `backend/tests/`

4. **Implement Frontend Changes**:
   - Update ChatBot components in `frontend/src/components/ChatBot/`
   - Add tests in `frontend/tests/`

5. **Test Changes**:
   ```bash
   # Backend
   cd backend && pytest

   # Frontend
   cd frontend && npm test
   ```

6. **Commit and Push**:
   ```bash
   git add .
   git commit -m "feat: add new chatbot feature"
   git push origin feature/new-chatbot-feature
   ```

### Debugging Tips

**Enable Debug Logging**:
```python
# backend/src/main.py
import logging
logging.basicConfig(level=logging.DEBUG)
```

**Inspect Database State**:
```bash
# Connect to database
psql $DATABASE_URL

# View conversations
SELECT * FROM conversations WHERE user_id = 'user_123';

# View messages
SELECT * FROM messages WHERE conversation_id = '<uuid>';

# View tasks
SELECT * FROM tasks WHERE user_id = 'user_123';
```

**Monitor API Requests**:
```bash
# Watch backend logs
tail -f backend/logs/app.log

# Or use uvicorn with debug
uvicorn src.main:app --reload --log-level debug
```

---

## Performance Testing

### Load Testing with Locust

**Install Locust**:
```bash
pip install locust
```

**Create Load Test** (`locustfile.py`):
```python
from locust import HttpUser, task, between

class ChatbotUser(HttpUser):
    wait_time = between(1, 3)

    @task
    def send_message(self):
        self.client.post(
            "/api/user_123/chat",
            json={"message": "Add test task"},
            headers={"Authorization": "Bearer <token>"}
        )
```

**Run Load Test**:
```bash
locust -f locustfile.py --host=http://localhost:8000
# Open http://localhost:8089 to configure and start test
```

**Performance Goals**:
- Response time: <3s (p95)
- Concurrent users: 100
- Error rate: <1%

---

## Security Testing

### Authentication Testing

**Test Unauthorized Access**:
```bash
# Should return 401
curl -X POST http://localhost:8000/api/user_123/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "Add task"}'
```

**Test Cross-User Access**:
```bash
# User A's token trying to access User B's conversation
# Should return 404 or 403
curl -X POST http://localhost:8000/api/user_b/chat \
  -H "Authorization: Bearer <user_a_token>" \
  -d '{"conversation_id": "<user_b_conversation>", "message": "Show tasks"}'
```

### Input Validation Testing

**Test SQL Injection**:
```bash
curl -X POST http://localhost:8000/api/user_123/chat \
  -H "Authorization: Bearer <token>" \
  -d '{"message": "Add task\"; DROP TABLE tasks; --"}'
# Should be safely handled by SQLModel ORM
```

**Test XSS**:
```bash
curl -X POST http://localhost:8000/api/user_123/chat \
  -H "Authorization: Bearer <token>" \
  -d '{"message": "Add <script>alert(\"XSS\")</script>"}'
# Should be sanitized in frontend
```

---

## Deployment Checklist

### Pre-Deployment

- [ ] All tests passing (backend and frontend)
- [ ] Database migrations applied
- [ ] Environment variables configured
- [ ] API keys secured (not in code)
- [ ] Error handling tested
- [ ] Performance testing completed
- [ ] Security audit passed
- [ ] Documentation updated

### Production Environment

- [ ] Set ENVIRONMENT=production in .env
- [ ] Use production database (Neon Serverless)
- [ ] Enable HTTPS
- [ ] Configure CORS for production domain
- [ ] Set up monitoring and logging
- [ ] Configure rate limiting
- [ ] Set up health checks
- [ ] Configure backup strategy

### Post-Deployment

- [ ] Verify health endpoint
- [ ] Test chat functionality
- [ ] Monitor error rates
- [ ] Check response times
- [ ] Verify database connections
- [ ] Test authentication flow

---

## Useful Commands

### Database

```bash
# Create migration
alembic revision --autogenerate -m "description"

# Apply migrations
alembic upgrade head

# Rollback migration
alembic downgrade -1

# View migration history
alembic history

# Reset database (CAUTION: deletes all data)
alembic downgrade base && alembic upgrade head
```

### Backend

```bash
# Run server
uvicorn src.main:app --reload

# Run tests
pytest

# Run tests with coverage
pytest --cov=src

# Format code
black src/

# Lint code
ruff check src/
```

### Frontend

```bash
# Run dev server
npm run dev

# Build for production
npm run build

# Run production build
npm start

# Run tests
npm test

# Format code
npm run format

# Lint code
npm run lint
```

---

## Additional Resources

### Documentation
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [SQLModel Documentation](https://sqlmodel.tiangolo.com/)
- [Cohere API Documentation](https://docs.cohere.com/)
- [MCP SDK Documentation](https://github.com/modelcontextprotocol/python-sdk)
- [React Documentation](https://react.dev/)

### Support
- **Issues**: Report bugs at <repository-url>/issues
- **Discussions**: Ask questions at <repository-url>/discussions
- **Email**: support@example.com

---

## Next Steps

1. ✅ Environment setup complete
2. ✅ Application running locally
3. ✅ Manual testing completed
4. ⏭️ Run `/sp.tasks` to generate implementation tasks
5. ⏭️ Begin implementation following task order
6. ⏭️ Test each user story as completed
7. ⏭️ Perform integration testing
8. ⏭️ Deploy to production
