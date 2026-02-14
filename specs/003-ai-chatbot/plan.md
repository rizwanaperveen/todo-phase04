# Implementation Plan: Todo AI Chatbot (Phase III)

**Branch**: `003-ai-chatbot` | **Date**: 2026-02-04 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/003-ai-chatbot/spec.md`

## Summary

Integrate an AI-powered chatbot into the existing Todo application that allows users to manage tasks through natural language. The chatbot uses MCP (Model Context Protocol) tools for all task operations, Cohere API for natural language understanding, and maintains stateless backend architecture with database-persisted conversations. Users interact via a chat interface that supports full CRUD operations on tasks through conversational commands.

## Technical Context

**Language/Version**: Python 3.11+ (backend), TypeScript/React 18+ (frontend)
**Primary Dependencies**: FastAPI, SQLModel, Cohere Python SDK, MCP SDK for Python, React, Tailwind CSS
**Storage**: Neon Serverless PostgreSQL with SQLModel ORM
**Testing**: pytest (backend), Jest/React Testing Library (frontend)
**Target Platform**: Web application (desktop, tablet, mobile browsers)
**Project Type**: Web application (backend + frontend)
**Performance Goals**: <3s chatbot response time (p95), 100 concurrent chat sessions, <2s conversation history load
**Constraints**: Stateless backend (no server-side sessions), MCP tools only for task operations, Cohere API only for LLM
**Scale/Scope**: Single-user chat sessions, conversation history per user, 5 MCP tools, 1 chat API endpoint

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### Compliance Verification:
- [x] MCP-First Architecture: All task operations via MCP tools (Principle I)
  - ✓ MCP tools defined: add_task, list_tasks, update_task, complete_task, delete_task
  - ✓ No direct database access from agent
- [x] Cohere API Exclusivity: All LLM logic uses Cohere API only (Principle II)
  - ✓ Cohere SDK for natural language understanding and response generation
  - ✓ No OpenAI or other LLM providers
- [x] Agent Tool-Calling Discipline: Agents use MCP tools exclusively (Principle III)
  - ✓ Agent invokes MCP tools for all task operations
  - ✓ Tool chaining supported within single turn
- [x] Stateless Backend: No conversational state stored on server (Principle IV)
  - ✓ Chat endpoint is stateless
  - ✓ Conversation history persisted in database
- [x] Natural Language Intent Mapping: Proper intent-to-tool mappings defined (Principle V)
  - ✓ Intent mappings specified in spec (AI-001)
  - ✓ Clarification questions for ambiguous intents
- [x] Conversational UX Standards: Friendly confirmations and error handling (Principle VI)
  - ✓ Confirmation messages for all actions
  - ✓ User-friendly error messages (no technical details)
- [x] Database Integrity: SQLModel ORM for all database operations (Principle VII)
  - ✓ SQLModel for conversations, messages, tasks
  - ✓ Referential integrity maintained
- [x] Technology stack complies with required technologies (Technology Constraints)
  - ✓ Python 3.11+, FastAPI, SQLModel, Neon PostgreSQL, Cohere API, MCP SDK
- [x] No prohibited technologies introduced (Technology Constraints)
  - ✓ No OpenAI API, no alternative ORMs, no alternative databases
- [x] User isolation and data access rules implemented (Security and Data Access Rules)
  - ✓ MCP tools validate user_id on every operation
  - ✓ No cross-user data access
- [x] MCP tool specifications followed (MCP Tool Specifications section)
  - ✓ All 5 tools defined with exact parameters
  - ✓ Stateless, database-persisted, user-validated

**Gate Status**: ✅ PASSED - All constitutional requirements satisfied

## Project Structure

### Documentation (this feature)

```text
specs/003-ai-chatbot/
├── plan.md              # This file (/sp.plan command output)
├── research.md          # Phase 0 output (/sp.plan command)
├── data-model.md        # Phase 1 output (/sp.plan command)
├── quickstart.md        # Phase 1 output (/sp.plan command)
├── contracts/           # Phase 1 output (/sp.plan command)
│   └── chat-api.yaml    # OpenAPI spec for chat endpoint
└── tasks.md             # Phase 2 output (/sp.tasks command - NOT created by /sp.plan)
```

### Source Code (repository root)

```text
backend/
├── src/
│   ├── models/
│   │   ├── conversation.py      # Conversation SQLModel
│   │   ├── message.py           # Message SQLModel
│   │   └── task.py              # Task SQLModel (existing or new)
│   ├── mcp/
│   │   ├── server.py            # MCP server implementation
│   │   └── tools.py             # MCP tool definitions (add_task, list_tasks, etc.)
│   ├── agent/
│   │   ├── cohere_agent.py      # Cohere agent with tool calling
│   │   └── runner.py            # Agent runner/orchestrator
│   ├── api/
│   │   └── chat.py              # Chat endpoint (POST /api/{user_id}/chat)
│   └── database.py              # Database connection and session management
└── tests/
    ├── test_mcp_tools.py        # MCP tool tests
    ├── test_agent.py            # Agent behavior tests
    └── test_chat_api.py         # Chat API integration tests

frontend/
├── src/
│   ├── components/
│   │   ├── ChatBot/
│   │   │   ├── ChatBot.tsx      # Main chat component
│   │   │   ├── ChatIcon.tsx     # Fixed bottom-right icon
│   │   │   ├── ChatDrawer.tsx   # Chat drawer/modal
│   │   │   ├── MessageBubble.tsx # User/assistant message bubbles
│   │   │   └── TypingIndicator.tsx # Typing animation
│   │   └── ...
│   ├── services/
│   │   └── chatService.ts       # API client for chat endpoint
│   └── ...
└── tests/
    └── ChatBot.test.tsx         # Chat UI component tests
```

**Structure Decision**: Web application structure selected. Backend uses FastAPI with MCP server integration. Frontend uses React with chat UI components. Existing task models may be reused or extended. MCP server runs as part of the FastAPI application, not as a separate process.

## Complexity Tracking

> No constitutional violations - this section is empty.

## Phase 0: Research

### Research Questions

1. **MCP SDK Integration with FastAPI**
   - How to integrate MCP server with FastAPI application lifecycle?
   - Can MCP server run in-process or requires separate service?
   - How to expose MCP tools to Cohere agent?

2. **Cohere API Function Calling**
   - Does Cohere API support function/tool calling?
   - What is the API format for defining tools?
   - How to handle multi-turn conversations with tool results?

3. **Chat UI Library Selection**
   - Is OpenAI ChatKit available and suitable?
   - What are alternative React chat UI libraries?
   - What features are needed (typing indicator, message bubbles, etc.)?

4. **Error Handling Patterns**
   - How to handle MCP tool failures gracefully?
   - How to recover from Cohere API errors?
   - How to handle database connection failures?

5. **Server Restart Recovery**
   - How to ensure conversation continuity after server restart?
   - How to handle in-flight requests during restart?
   - What state needs to be persisted vs. can be lost?

### Research Findings

See [research.md](./research.md) for detailed findings.

## Phase 1: Design

### Data Model

See [data-model.md](./data-model.md) for complete entity definitions.

**Key Entities**:
- **Conversation**: id, user_id, created_at
- **Message**: id, conversation_id, role (user/assistant), content, created_at
- **Task**: id, user_id, title, description, completed, created_at, updated_at

### API Contracts

See [contracts/chat-api.yaml](./contracts/chat-api.yaml) for OpenAPI specification.

**Chat Endpoint**: POST /api/{user_id}/chat
- Request: { conversation_id?: string, message: string }
- Response: { conversation_id: string, response: string, tool_calls: ToolCall[] }

### Quickstart Guide

See [quickstart.md](./quickstart.md) for setup and testing instructions.

## Error Handling Strategy

### Tool Failure Handling

**MCP Tool Failures**:
- **add_task failure**: Return error to agent → Agent responds "I couldn't create that task. Please try again."
- **list_tasks failure**: Return error to agent → Agent responds "I'm having trouble retrieving your tasks right now."
- **update_task failure**: Return error to agent → Agent responds "I couldn't update that task. Please try again."
- **complete_task failure**: Return error to agent → Agent responds "I couldn't mark that task as complete. Please try again."
- **delete_task failure**: Return error to agent → Agent responds "I couldn't delete that task. Please try again."

**Implementation**:
- MCP tools catch database exceptions and return structured error responses
- Agent checks tool result status before generating user-facing message
- All errors logged for debugging but never exposed to user

### Missing Task Handling

**Task Not Found**:
- MCP tool returns error: { success: false, error: "Task not found" }
- Agent detects error and responds: "I couldn't find that task. Would you like to see your current tasks?"
- Agent may proactively call list_tasks to show available tasks

**Ambiguous Task Reference**:
- Agent detects multiple matching tasks (e.g., "meeting" matches 3 tasks)
- Agent responds: "I found 3 tasks matching 'meeting'. Which one did you mean?" and lists options
- User clarifies, agent proceeds with correct task

### Invalid User Input Handling

**Empty or Nonsensical Input**:
- Agent detects no clear intent
- Agent responds: "I didn't understand that. Can you try rephrasing?"
- Agent may suggest: "You can ask me to add, list, update, complete, or delete tasks."

**Off-Topic Input**:
- Agent detects non-task-related conversation
- Agent responds: "I'm here to help you manage your tasks. You can ask me to add, list, update, complete, or delete tasks. What would you like to do?"

**Incomplete Intent**:
- User says "Add" without specifying task
- Agent responds: "What task would you like to add?"
- User provides task name, agent proceeds

### Server Restart Recovery

**Conversation Continuity**:
- All conversation history persisted in database before server shutdown
- On restart, chat endpoint loads conversation history from database
- No in-memory state lost because backend is stateless

**In-Flight Requests**:
- Requests in progress during shutdown will fail with 503 Service Unavailable
- Frontend should retry failed requests automatically (with exponential backoff)
- User sees temporary error message: "Connection lost. Retrying..."

**Database Connection Recovery**:
- FastAPI uses connection pooling with automatic reconnection
- If database unavailable on startup, server logs error and retries connection
- Health check endpoint reports database status

**MCP Server Initialization**:
- MCP server initialized on FastAPI startup event
- Tools registered and validated before accepting requests
- If MCP initialization fails, server refuses to start (fail-fast)

**Cohere API Availability**:
- Cohere API key validated on startup
- If API unavailable, requests fail gracefully with user-friendly message
- No cached state to recover (stateless agent)

## Implementation Phases

### Phase 2: Foundation (Database & Models)

**Tasks**:
1. Create Conversation and Message SQLModel models
2. Create or extend Task SQLModel model
3. Create database migrations for new tables
4. Add indexes for user_id and conversation_id

**Deliverables**:
- `backend/src/models/conversation.py`
- `backend/src/models/message.py`
- `backend/src/models/task.py` (if new)
- Database migration scripts

### Phase 3: MCP Server & Tools

**Tasks**:
1. Implement MCP server using Official MCP SDK
2. Implement 5 MCP tools (add_task, list_tasks, update_task, complete_task, delete_task)
3. Add user_id validation to all tools
4. Add error handling and structured error responses
5. Write unit tests for each tool

**Deliverables**:
- `backend/src/mcp/server.py`
- `backend/src/mcp/tools.py`
- `backend/tests/test_mcp_tools.py`

### Phase 4: Cohere Agent

**Tasks**:
1. Implement Cohere agent with function calling
2. Define tool schemas for Cohere API
3. Implement intent mapping logic
4. Add conversation context management
5. Add error handling for API failures
6. Write agent behavior tests

**Deliverables**:
- `backend/src/agent/cohere_agent.py`
- `backend/src/agent/runner.py`
- `backend/tests/test_agent.py`

### Phase 5: Chat API Endpoint

**Tasks**:
1. Implement POST /api/{user_id}/chat endpoint
2. Add user authentication validation
3. Load conversation history from database
4. Invoke Cohere agent with MCP tools
5. Save messages to database
6. Add error handling and status codes
7. Write integration tests

**Deliverables**:
- `backend/src/api/chat.py`
- `backend/tests/test_chat_api.py`

### Phase 6: Frontend Chat UI

**Tasks**:
1. Create ChatBot component structure
2. Implement fixed bottom-right chat icon
3. Implement chat drawer/modal with animations
4. Implement message bubbles (user vs assistant)
5. Implement typing indicator
6. Implement chat service API client
7. Add error handling and retry logic
8. Write component tests

**Deliverables**:
- `frontend/src/components/ChatBot/*`
- `frontend/src/services/chatService.ts`
- `frontend/tests/ChatBot.test.tsx`

### Phase 7: Integration & Testing

**Tasks**:
1. End-to-end testing of all user stories
2. Test error handling scenarios
3. Test server restart recovery
4. Performance testing (response time, concurrent sessions)
5. Mobile responsiveness testing
6. Security testing (user isolation, input validation)

**Deliverables**:
- Integration test suite
- Performance test results
- Security audit report

## Risks & Mitigations

### Risk 1: MCP SDK Compatibility with FastAPI
**Impact**: High - Core architecture depends on MCP integration
**Mitigation**: Research MCP SDK early in Phase 0, create proof-of-concept integration, have fallback plan to implement custom tool interface if SDK incompatible

### Risk 2: Cohere API Function Calling Limitations
**Impact**: High - Agent depends on Cohere's tool calling capabilities
**Mitigation**: Verify Cohere API supports function calling in Phase 0, test with simple examples, document any limitations or workarounds needed

### Risk 3: Chat UI Library Availability
**Impact**: Medium - May need to build custom chat UI if no suitable library
**Mitigation**: Research multiple chat UI libraries in Phase 0, evaluate OpenAI ChatKit and alternatives, budget time for custom implementation if needed

### Risk 4: Performance Under Load
**Impact**: Medium - May not meet <3s response time goal under concurrent load
**Mitigation**: Implement connection pooling, optimize database queries, add caching where appropriate, load test early and iterate

### Risk 5: Conversation Context Management
**Impact**: Medium - Long conversations may exceed Cohere API context limits
**Mitigation**: Implement conversation summarization or context windowing (last 10-20 messages), test with long conversation scenarios

## Next Steps

1. ✅ Complete Phase 0: Research (create research.md)
2. ✅ Complete Phase 1: Design (create data-model.md, contracts/, quickstart.md)
3. ⏭️ Run `/sp.tasks` to generate implementation tasks from this plan
4. ⏭️ Execute tasks in priority order (P1 → P2 → P3 → P4 → P5)
5. ⏭️ Test each user story independently as completed
6. ⏭️ Perform integration testing and security audit

## Clarification Questions

None - all requirements are clear and actionable based on the specification.
