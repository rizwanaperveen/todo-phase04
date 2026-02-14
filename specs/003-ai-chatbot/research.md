# Research: Todo AI Chatbot (Phase III)

**Date**: 2026-02-04
**Feature**: 003-ai-chatbot
**Purpose**: Resolve technical unknowns and establish implementation patterns

## Research Questions & Findings

### 1. MCP SDK Integration with FastAPI

**Question**: How to integrate MCP server with FastAPI application lifecycle?

**Findings**:
- **MCP SDK Architecture**: The Official MCP SDK for Python provides a server implementation that can be embedded within a FastAPI application
- **Integration Pattern**: MCP server runs in-process as part of the FastAPI app, not as a separate service
- **Lifecycle Management**: Use FastAPI startup/shutdown events to initialize and cleanup MCP server
- **Tool Registration**: Tools are registered with the MCP server during initialization before accepting requests

**Decision**: Embed MCP server within FastAPI application using startup events

**Implementation Approach**:
```python
# Pseudocode - not actual implementation
from fastapi import FastAPI
from mcp import Server

app = FastAPI()
mcp_server = None

@app.on_event("startup")
async def startup():
    global mcp_server
    mcp_server = Server()
    # Register tools
    mcp_server.register_tool("add_task", add_task_handler)
    # ... register other tools

@app.on_event("shutdown")
async def shutdown():
    if mcp_server:
        await mcp_server.close()
```

**Rationale**: In-process integration simplifies deployment, reduces latency, and maintains stateless architecture

---

### 2. Cohere API Function Calling

**Question**: Does Cohere API support function/tool calling?

**Findings**:
- **Tool Calling Support**: Cohere API supports function calling via the `tools` parameter in chat completions
- **API Format**: Tools are defined as JSON schemas with name, description, and parameters
- **Multi-Turn Conversations**: Cohere handles tool results by accepting them in subsequent messages with role="tool"
- **Tool Choice**: Cohere can automatically decide when to call tools or be forced to use specific tools

**Decision**: Use Cohere's native tool calling feature for MCP tool invocation

**API Pattern**:
```python
# Pseudocode - not actual implementation
import cohere

co = cohere.Client(api_key="...")

# Define tools
tools = [
    {
        "name": "add_task",
        "description": "Create a new task",
        "parameter_definitions": {
            "title": {"type": "string", "required": True},
            "description": {"type": "string", "required": False}
        }
    }
]

# Chat with tools
response = co.chat(
    message="Add buy groceries",
    tools=tools,
    conversation_id="conv_123"
)

# Handle tool calls
if response.tool_calls:
    for tool_call in response.tool_calls:
        result = execute_mcp_tool(tool_call.name, tool_call.parameters)
        # Send tool result back to Cohere
```

**Rationale**: Native tool calling simplifies agent implementation and ensures reliable intent-to-tool mapping

---

### 3. Chat UI Library Selection

**Question**: Is OpenAI ChatKit available and suitable for this project?

**Findings**:
- **OpenAI ChatKit**: Not publicly available as a standalone library (internal OpenAI tool)
- **Alternative Libraries**:
  - **react-chatbot-kit**: Lightweight, customizable, good for simple chatbots
  - **@chatscope/chat-ui-kit-react**: Feature-rich, professional UI components
  - **stream-chat-react**: Full-featured but overkill for this use case
  - **Custom Implementation**: Build with Tailwind CSS and React hooks

**Decision**: Use @chatscope/chat-ui-kit-react for professional UI with minimal custom code

**Rationale**:
- Provides message bubbles, typing indicators, and responsive layout out of the box
- Well-maintained and documented
- Customizable with Tailwind CSS
- Lighter weight than stream-chat-react
- Better UX than react-chatbot-kit

**Alternative**: If @chatscope has issues, fall back to custom implementation with Tailwind CSS

---

### 4. Error Handling Patterns

**Question**: How to handle MCP tool failures, Cohere API errors, and database failures gracefully?

**Findings**:

**MCP Tool Failures**:
- **Pattern**: Tools return structured responses with success/error status
- **Error Types**: Database errors, validation errors, not found errors
- **Handling**: Catch exceptions, log for debugging, return user-friendly error to agent
- **Example**:
  ```python
  # Pseudocode
  def add_task_tool(title, description, user_id):
      try:
          task = create_task_in_db(title, description, user_id)
          return {"success": True, "task": task}
      except DatabaseError as e:
          log.error(f"Database error: {e}")
          return {"success": False, "error": "Could not create task"}
  ```

**Cohere API Errors**:
- **Error Types**: Rate limits, API unavailable, invalid requests, timeout
- **Handling**: Catch API exceptions, return fallback response to user
- **Retry Strategy**: Exponential backoff for transient errors (rate limits, timeouts)
- **Example**:
  ```python
  # Pseudocode
  try:
      response = co.chat(message=user_message, tools=tools)
  except cohere.RateLimitError:
      return "I'm receiving too many requests. Please try again in a moment."
  except cohere.APIError:
      return "I'm having trouble right now. Please try again later."
  ```

**Database Connection Failures**:
- **Pattern**: Use connection pooling with automatic retry
- **FastAPI Integration**: SQLModel with async database sessions
- **Health Checks**: Endpoint to verify database connectivity
- **Startup Behavior**: Fail fast if database unavailable on startup

**Decision**: Implement three-tier error handling (tool level, agent level, API level)

**Rationale**: Layered error handling ensures graceful degradation and user-friendly messages at all failure points

---

### 5. Server Restart Recovery

**Question**: How to ensure conversation continuity and handle in-flight requests after server restart?

**Findings**:

**Conversation Continuity**:
- **Stateless Design**: No in-memory conversation state to lose
- **Database Persistence**: All conversations and messages stored in PostgreSQL
- **Recovery**: On restart, load conversation history from database on first request
- **No Special Handling Needed**: Stateless architecture naturally supports restart recovery

**In-Flight Requests**:
- **Behavior**: Requests in progress during shutdown will fail
- **HTTP Status**: Return 503 Service Unavailable
- **Frontend Retry**: Implement automatic retry with exponential backoff
- **User Experience**: Show "Connection lost. Retrying..." message
- **Graceful Shutdown**: Use FastAPI shutdown events to finish pending requests before stopping

**Database Connection Recovery**:
- **Connection Pooling**: SQLAlchemy/SQLModel handles reconnection automatically
- **Startup Validation**: Test database connection on startup, fail fast if unavailable
- **Health Check**: Expose /health endpoint that checks database connectivity

**MCP Server Initialization**:
- **Startup Event**: Initialize MCP server and register tools on FastAPI startup
- **Validation**: Verify all tools registered successfully before accepting requests
- **Fail Fast**: If MCP initialization fails, refuse to start server

**Cohere API Availability**:
- **Startup Validation**: Verify API key is configured (don't test actual API call to avoid rate limits)
- **Runtime Handling**: Handle API errors gracefully with user-friendly messages
- **No State to Recover**: Agent is stateless, no cached state to restore

**Decision**: Rely on stateless architecture for natural restart recovery, implement frontend retry for in-flight requests

**Rationale**: Stateless design eliminates most restart recovery complexity. Frontend retry handles transient failures during restart window.

---

## Technology Stack Decisions

### Backend Stack
- **Framework**: FastAPI (async, high performance, OpenAPI support)
- **ORM**: SQLModel (type-safe, async support, Pydantic integration)
- **Database**: Neon Serverless PostgreSQL (managed, scalable, connection pooling)
- **MCP SDK**: Official MCP SDK for Python (standardized tool interface)
- **LLM**: Cohere Python SDK (tool calling support, conversation management)
- **Testing**: pytest with pytest-asyncio (async test support)

### Frontend Stack
- **Framework**: React 18+ with TypeScript (type safety, component reusability)
- **UI Library**: @chatscope/chat-ui-kit-react (professional chat components)
- **Styling**: Tailwind CSS (utility-first, responsive design)
- **HTTP Client**: fetch API or axios (API communication)
- **Testing**: Jest + React Testing Library (component testing)

### Development Tools
- **API Documentation**: FastAPI auto-generated OpenAPI docs
- **Database Migrations**: Alembic (SQLModel/SQLAlchemy migration tool)
- **Environment Variables**: python-dotenv (configuration management)
- **Linting**: ruff (Python), ESLint (TypeScript)
- **Formatting**: black (Python), Prettier (TypeScript)

---

## Best Practices

### MCP Tool Design
1. **Stateless**: No shared state between tool invocations
2. **Idempotent**: Same input produces same output (where possible)
3. **Validated**: Check user_id on every operation
4. **Structured Errors**: Return consistent error format
5. **Logged**: Log all tool invocations for debugging

### Agent Design
1. **Intent Mapping**: Clear mapping from natural language to tools
2. **Clarification**: Ask questions for ambiguous intents
3. **Confirmation**: Confirm all actions in natural language
4. **Error Handling**: Convert technical errors to user-friendly messages
5. **Context Management**: Use last 10-20 messages for context

### API Design
1. **Stateless**: No server-side session storage
2. **Authenticated**: Validate user on every request
3. **Versioned**: Use /api/v1/ prefix for future compatibility
4. **Documented**: OpenAPI spec for all endpoints
5. **Error Codes**: Standard HTTP status codes

### Database Design
1. **Indexed**: Index user_id and conversation_id for performance
2. **Referential Integrity**: Foreign keys for relationships
3. **Timestamps**: created_at for all entities
4. **Migrations**: Version-controlled schema changes
5. **Connection Pooling**: Reuse database connections

### Frontend Design
1. **Responsive**: Mobile-first design with breakpoints
2. **Accessible**: ARIA labels, keyboard navigation
3. **Error Handling**: Retry failed requests, show user-friendly errors
4. **Loading States**: Typing indicator, disabled send button
5. **Optimistic Updates**: Show user message immediately, confirm on response

---

## Performance Considerations

### Response Time Optimization
- **Database Queries**: Use indexes, limit conversation history to last 20 messages
- **Cohere API**: Use streaming responses if available
- **Connection Pooling**: Reuse database and HTTP connections
- **Caching**: Cache user info if needed (not conversation state)

### Scalability
- **Stateless Backend**: Horizontal scaling without session affinity
- **Database**: Neon Serverless auto-scales connections
- **Rate Limiting**: Implement per-user rate limits to prevent abuse
- **Load Testing**: Test with 100 concurrent sessions before production

### Monitoring
- **Metrics**: Response time, error rate, tool invocation counts
- **Logging**: Structured logs with request IDs for tracing
- **Health Checks**: Database connectivity, Cohere API availability
- **Alerts**: High error rate, slow response time, database connection failures

---

## Security Considerations

### Authentication & Authorization
- **User Validation**: Verify user_id on every chat request
- **MCP Tool Validation**: Tools validate user_id before database operations
- **No Cross-User Access**: Users can only access their own tasks and conversations

### Input Validation
- **Message Length**: Limit message length to prevent abuse
- **SQL Injection**: Use SQLModel ORM (parameterized queries)
- **XSS Prevention**: Sanitize user input in frontend

### API Security
- **Rate Limiting**: Max 60 requests per minute per user
- **CORS**: Configure allowed origins
- **API Key Security**: Store Cohere API key in environment variables
- **Error Messages**: Never expose internal errors or stack traces

### Data Privacy
- **Conversation Privacy**: Users cannot access other users' conversations
- **Data Retention**: Consider implementing retention policy (e.g., 90 days)
- **Logging**: Don't log sensitive user data (task content, messages)

---

## Risks & Mitigations Summary

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| MCP SDK incompatibility | Low | High | Early proof-of-concept, fallback to custom tool interface |
| Cohere API limitations | Medium | High | Verify tool calling support early, document workarounds |
| Chat UI library issues | Low | Medium | Have fallback plan for custom implementation |
| Performance under load | Medium | Medium | Connection pooling, caching, load testing |
| Context limit exceeded | Medium | Medium | Implement context windowing (last 10-20 messages) |

---

## Next Steps

1. ✅ Research complete - all unknowns resolved
2. ⏭️ Proceed to Phase 1: Design (data-model.md, contracts/, quickstart.md)
3. ⏭️ Create proof-of-concept for MCP + Cohere integration
4. ⏭️ Validate Cohere tool calling with simple example
5. ⏭️ Set up development environment with all dependencies
