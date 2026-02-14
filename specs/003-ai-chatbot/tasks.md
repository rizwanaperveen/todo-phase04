---
description: "Task list for Todo AI Chatbot (Phase III) implementation"
---

# Tasks: Todo AI Chatbot (Phase III)

**Input**: Design documents from `/specs/003-ai-chatbot/`
**Prerequisites**: plan.md (required), spec.md (required), data-model.md, contracts/chat-api.yaml, research.md

**Tests**: Tests are NOT explicitly requested in the specification, so test tasks are omitted. Focus on implementation tasks only.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

**Constitution Compliance**: All tasks must adhere to project constitution principles:
- [x] MCP-First Architecture: All task operations via MCP tools (Principle I)
- [x] Cohere API Exclusivity: All LLM logic uses Cohere API only (Principle II)
- [x] Agent Tool-Calling Discipline: Agents use MCP tools exclusively (Principle III)
- [x] Stateless Backend: No conversational state stored on server (Principle IV)
- [x] Natural Language Intent Mapping: Proper intent-to-tool mappings (Principle V)
- [x] Conversational UX Standards: Friendly confirmations and error handling (Principle VI)
- [x] Database Integrity: SQLModel ORM for all operations (Principle VII)
- [x] Technology stack constraints followed (Required Technologies section)
- [x] Security and data access rules implemented (Security section)

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- **Web app**: `backend/src/`, `frontend/src/`
- Paths shown below follow web application structure from plan.md

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and dependency installation

- [x] T001 Install backend dependencies (FastAPI, SQLModel, Cohere SDK, MCP SDK, pytest) in backend/requirements.txt
- [x] T002 [P] Install frontend dependencies (@chatscope/chat-ui-kit-react, axios, tailwindcss) in frontend/package.json
- [x] T003 [P] Configure backend environment variables (.env) for DATABASE_URL, COHERE_API_KEY, SECRET_KEY
- [x] T004 [P] Configure frontend environment variables (.env.local) for NEXT_PUBLIC_API_URL

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

### Database Models

- [x] T005 [P] Create Conversation SQLModel in backend/src/models/conversation.py with id, user_id, created_at fields
- [x] T006 [P] Create Message SQLModel in backend/src/models/message.py with id, conversation_id, role, content, created_at fields
- [x] T007 [P] Create or verify Task SQLModel in backend/src/models/task.py with id, user_id, title, description, completed, created_at, updated_at fields
- [x] T008 Create database migration script for conversations and messages tables in backend/alembic/versions/ (handled by SQLModel.metadata.create_all)
- [x] T009 Add database indexes for user_id (conversations, tasks) and conversation_id (messages) in migration script (defined in models with index=True)
- [x] T010 Run database migrations to create tables (alembic upgrade head) (handled automatically on app startup via create_db_and_tables)

### MCP Server Setup

- [x] T011 Create MCP server initialization in backend/src/mcp/server.py with FastAPI startup event integration
- [x] T012 Create MCP tools base structure in backend/src/mcp/tools.py with tool registration framework
- [x] T013 Add database session management in backend/src/database.py with connection pooling

### Cohere Agent Setup

- [x] T014 Create Cohere agent base class in backend/src/agent/cohere_agent.py with tool calling support
- [x] T015 Create agent runner/orchestrator in backend/src/agent/runner.py with conversation context management
- [x] T016 Define tool schemas for Cohere API in backend/src/agent/cohere_agent.py (5 tools: add_task, list_tasks, update_task, complete_task, delete_task)

### Chat API Endpoint

- [x] T017 Create chat endpoint in backend/src/api/chat.py with POST /api/{user_id}/chat route
- [x] T018 Add user authentication validation in backend/src/api/chat.py
- [x] T019 Implement conversation history loading from database in backend/src/api/chat.py
- [x] T020 Implement message persistence (save user and assistant messages) in backend/src/api/chat.py
- [x] T021 Add error handling with user-friendly messages in backend/src/api/chat.py

### Frontend Chat UI Base

- [x] T022 [P] Create ChatBot main component in frontend/src/components/ChatBot/ChatBot.tsx with state management
- [x] T023 [P] Create ChatIcon component in frontend/src/components/ChatBot/ChatIcon.tsx with fixed bottom-right positioning
- [x] T024 [P] Create ChatDrawer component in frontend/src/components/ChatBot/ChatDrawer.tsx with open/close animations
- [x] T025 [P] Create MessageBubble component in frontend/src/components/ChatBot/MessageBubble.tsx with user/assistant styling
- [x] T026 [P] Create TypingIndicator component in frontend/src/components/ChatBot/TypingIndicator.tsx with animation
- [x] T027 Create chat service API client in frontend/src/services/chatService.ts with POST /api/{user_id}/chat integration
- [x] T028 Add error handling and retry logic in frontend/src/services/chatService.ts

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - Add Tasks via Natural Language (Priority: P1) 🎯 MVP

**Goal**: Enable users to create tasks using natural language commands like "Add buy groceries"

**Independent Test**: Open chat, type "Add buy groceries", verify task created in database and chatbot responds "✓ Added task: buy groceries"

### Implementation for User Story 1

- [ ] T029 [US1] Implement add_task MCP tool in backend/src/mcp/tools.py with title, description, user_id parameters
- [ ] T030 [US1] Add user_id validation to add_task tool to prevent cross-user access
- [ ] T031 [US1] Add error handling for database failures in add_task tool with structured error responses
- [ ] T032 [US1] Register add_task tool with MCP server in backend/src/mcp/server.py
- [ ] T033 [US1] Implement intent mapping for "add/create/remember" keywords in backend/src/agent/cohere_agent.py
- [ ] T034 [US1] Add clarification logic for ambiguous add requests (e.g., "Add" without task name) in backend/src/agent/cohere_agent.py
- [ ] T035 [US1] Implement confirmation message generation ("✓ Added task: {title}") in backend/src/agent/cohere_agent.py
- [ ] T036 [US1] Integrate add_task tool with chat endpoint in backend/src/api/chat.py
- [ ] T037 [US1] Add frontend message handling for add task confirmations in frontend/src/components/ChatBot/ChatBot.tsx

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently

---

## Phase 4: User Story 2 - List Tasks via Chat (Priority: P2)

**Goal**: Enable users to view their tasks using natural language commands like "Show my tasks"

**Independent Test**: Create 2-3 tasks via existing UI, open chat, type "Show my tasks", verify chatbot lists all tasks with completion status

### Implementation for User Story 2

- [ ] T038 [US2] Implement list_tasks MCP tool in backend/src/mcp/tools.py with user_id and optional completed filter
- [ ] T039 [US2] Add user_id validation to list_tasks tool to prevent cross-user access
- [ ] T040 [US2] Add error handling for database failures in list_tasks tool with structured error responses
- [ ] T041 [US2] Register list_tasks tool with MCP server in backend/src/mcp/server.py
- [ ] T042 [US2] Implement intent mapping for "show/list/what do I need to do" keywords in backend/src/agent/cohere_agent.py
- [ ] T043 [US2] Implement task list formatting logic (readable list, not raw JSON) in backend/src/agent/cohere_agent.py
- [ ] T044 [US2] Add empty task list handling ("You don't have any tasks yet") in backend/src/agent/cohere_agent.py
- [ ] T045 [US2] Integrate list_tasks tool with chat endpoint in backend/src/api/chat.py
- [ ] T046 [US2] Add frontend message handling for task list display in frontend/src/components/ChatBot/ChatBot.tsx

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently

---

## Phase 5: User Story 3 - Complete Tasks via Chat (Priority: P3)

**Goal**: Enable users to mark tasks as complete using natural language commands like "Mark buy groceries as done"

**Independent Test**: Create task "buy groceries", type "Mark buy groceries as done", verify task marked complete in database and chatbot confirms

### Implementation for User Story 3

- [ ] T047 [US3] Implement complete_task MCP tool in backend/src/mcp/tools.py with task_id and user_id parameters
- [ ] T048 [US3] Add user_id validation to complete_task tool to prevent cross-user access
- [ ] T049 [US3] Add error handling for task not found in complete_task tool
- [ ] T050 [US3] Add error handling for already completed tasks in complete_task tool
- [ ] T051 [US3] Register complete_task tool with MCP server in backend/src/mcp/server.py
- [ ] T052 [US3] Implement intent mapping for "done/complete/finished" keywords in backend/src/agent/cohere_agent.py
- [ ] T053 [US3] Implement task identification logic (match by title or ID) in backend/src/agent/cohere_agent.py
- [ ] T054 [US3] Add ambiguity handling ("Which task would you like to complete?") in backend/src/agent/cohere_agent.py
- [ ] T055 [US3] Implement confirmation message generation ("✓ Completed: {title}") in backend/src/agent/cohere_agent.py
- [ ] T056 [US3] Integrate complete_task tool with chat endpoint in backend/src/api/chat.py
- [ ] T057 [US3] Add frontend message handling for complete task confirmations in frontend/src/components/ChatBot/ChatBot.tsx

**Checkpoint**: At this point, User Stories 1, 2, AND 3 should all work independently

---

## Phase 6: User Story 4 - Update Tasks via Chat (Priority: P4)

**Goal**: Enable users to modify task titles using natural language commands like "Change buy groceries to buy groceries and milk"

**Independent Test**: Create task "buy groceries", type "Change buy groceries to buy groceries and milk", verify task title updated in database and chatbot confirms

### Implementation for User Story 4

- [ ] T058 [US4] Implement update_task MCP tool in backend/src/mcp/tools.py with task_id, user_id, title, description parameters
- [ ] T059 [US4] Add user_id validation to update_task tool to prevent cross-user access
- [ ] T060 [US4] Add error handling for task not found in update_task tool
- [ ] T061 [US4] Register update_task tool with MCP server in backend/src/mcp/server.py
- [ ] T062 [US4] Implement intent mapping for "change/update/rename" keywords in backend/src/agent/cohere_agent.py
- [ ] T063 [US4] Implement task identification and new value extraction logic in backend/src/agent/cohere_agent.py
- [ ] T064 [US4] Add ambiguity handling for incomplete update requests in backend/src/agent/cohere_agent.py
- [ ] T065 [US4] Implement confirmation message generation ("✓ Updated task: {new_title}") in backend/src/agent/cohere_agent.py
- [ ] T066 [US4] Integrate update_task tool with chat endpoint in backend/src/api/chat.py
- [ ] T067 [US4] Add frontend message handling for update task confirmations in frontend/src/components/ChatBot/ChatBot.tsx

**Checkpoint**: At this point, User Stories 1-4 should all work independently

---

## Phase 7: User Story 5 - Delete Tasks via Chat (Priority: P5)

**Goal**: Enable users to delete tasks using natural language commands like "Delete buy groceries"

**Independent Test**: Create task "test task", type "Delete test task", verify task removed from database and chatbot confirms

### Implementation for User Story 5

- [ ] T068 [US5] Implement delete_task MCP tool in backend/src/mcp/tools.py with task_id and user_id parameters
- [ ] T069 [US5] Add user_id validation to delete_task tool to prevent cross-user access
- [ ] T070 [US5] Add error handling for task not found in delete_task tool
- [ ] T071 [US5] Register delete_task tool with MCP server in backend/src/mcp/server.py
- [ ] T072 [US5] Implement intent mapping for "delete/remove/cancel" keywords in backend/src/agent/cohere_agent.py
- [ ] T073 [US5] Implement task identification logic for delete operations in backend/src/agent/cohere_agent.py
- [ ] T074 [US5] Add ambiguity handling ("Which task would you like to delete?") in backend/src/agent/cohere_agent.py
- [ ] T075 [US5] Implement confirmation message generation ("✓ Deleted task: {title}") in backend/src/agent/cohere_agent.py
- [ ] T076 [US5] Integrate delete_task tool with chat endpoint in backend/src/api/chat.py
- [ ] T077 [US5] Add frontend message handling for delete task confirmations in frontend/src/components/ChatBot/ChatBot.tsx

**Checkpoint**: All user stories should now be independently functional

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [ ] T078 [P] Add off-topic input handling ("I'm here to help you manage your tasks...") in backend/src/agent/cohere_agent.py
- [ ] T079 [P] Add Cohere API error handling with user-friendly messages in backend/src/agent/cohere_agent.py
- [ ] T080 [P] Add database connection failure handling in backend/src/database.py
- [ ] T081 [P] Add conversation context windowing (last 10-20 messages) in backend/src/agent/runner.py
- [ ] T082 [P] Add rate limiting (60 requests/minute per user) in backend/src/api/chat.py
- [ ] T083 [P] Add logging for all MCP tool invocations in backend/src/mcp/tools.py
- [ ] T084 [P] Add responsive design breakpoints for mobile/tablet in frontend/src/components/ChatBot/ChatDrawer.tsx
- [ ] T085 [P] Add keyboard navigation (Enter to send, Escape to close) in frontend/src/components/ChatBot/ChatBot.tsx
- [ ] T086 [P] Optimize database queries with proper indexes verification
- [ ] T087 [P] Add health check endpoint in backend/src/api/health.py
- [ ] T088 Verify all error messages are user-friendly (no technical details exposed)
- [ ] T089 Run end-to-end test of all 5 user stories in sequence
- [ ] T090 Verify constitution compliance across all implemented features

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3-7)**: All depend on Foundational phase completion
  - User stories can then proceed in parallel (if staffed)
  - Or sequentially in priority order (P1 → P2 → P3 → P4 → P5)
- **Polish (Phase 8)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 3 (P3)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 4 (P4)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 5 (P5)**: Can start after Foundational (Phase 2) - No dependencies on other stories

**Key Insight**: All user stories are independent after foundational phase completes. This enables parallel development.

### Within Each User Story

- MCP tool implementation before agent integration
- Agent intent mapping before chat endpoint integration
- Backend complete before frontend message handling
- Story complete before moving to next priority

### Parallel Opportunities

- **Setup (Phase 1)**: All 4 tasks can run in parallel (T001-T004)
- **Foundational - Database Models (Phase 2)**: T005, T006, T007 can run in parallel
- **Foundational - Frontend UI Base (Phase 2)**: T022-T026 can run in parallel
- **Polish (Phase 8)**: T078-T087 can run in parallel
- **User Stories (Phase 3-7)**: All 5 user stories can be developed in parallel by different team members after Phase 2 completes

---

## Parallel Example: Foundational Phase

```bash
# Launch all database models together:
Task: "Create Conversation SQLModel in backend/src/models/conversation.py"
Task: "Create Message SQLModel in backend/src/models/message.py"
Task: "Create or verify Task SQLModel in backend/src/models/task.py"

# Launch all frontend UI components together:
Task: "Create ChatBot main component in frontend/src/components/ChatBot/ChatBot.tsx"
Task: "Create ChatIcon component in frontend/src/components/ChatBot/ChatIcon.tsx"
Task: "Create ChatDrawer component in frontend/src/components/ChatBot/ChatDrawer.tsx"
Task: "Create MessageBubble component in frontend/src/components/ChatBot/MessageBubble.tsx"
Task: "Create TypingIndicator component in frontend/src/components/ChatBot/TypingIndicator.tsx"
```

---

## Parallel Example: User Stories (After Foundational Complete)

```bash
# With 5 developers, all user stories can proceed in parallel:
Developer A: User Story 1 (T029-T037) - Add tasks
Developer B: User Story 2 (T038-T046) - List tasks
Developer C: User Story 3 (T047-T057) - Complete tasks
Developer D: User Story 4 (T058-T067) - Update tasks
Developer E: User Story 5 (T068-T077) - Delete tasks

# Each developer works independently on their story
# Stories integrate seamlessly because they share the same foundation
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup (T001-T004)
2. Complete Phase 2: Foundational (T005-T028) - CRITICAL
3. Complete Phase 3: User Story 1 (T029-T037)
4. **STOP and VALIDATE**: Test User Story 1 independently
5. Deploy/demo if ready

**MVP Deliverable**: Users can add tasks via natural language chat. This alone provides value.

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy/Demo (MVP!)
3. Add User Story 2 → Test independently → Deploy/Demo
4. Add User Story 3 → Test independently → Deploy/Demo
5. Add User Story 4 → Test independently → Deploy/Demo
6. Add User Story 5 → Test independently → Deploy/Demo
7. Add Polish → Final release

Each story adds value without breaking previous stories.

### Parallel Team Strategy

With multiple developers:

1. Team completes Setup + Foundational together (T001-T028)
2. Once Foundational is done:
   - Developer A: User Story 1 (T029-T037)
   - Developer B: User Story 2 (T038-T046)
   - Developer C: User Story 3 (T047-T057)
   - Developer D: User Story 4 (T058-T067)
   - Developer E: User Story 5 (T068-T077)
3. Stories complete and integrate independently
4. Team completes Polish together (T078-T090)

---

## Task Summary

**Total Tasks**: 90

**By Phase**:
- Phase 1 (Setup): 4 tasks
- Phase 2 (Foundational): 24 tasks
- Phase 3 (User Story 1 - P1): 9 tasks
- Phase 4 (User Story 2 - P2): 9 tasks
- Phase 5 (User Story 3 - P3): 11 tasks
- Phase 6 (User Story 4 - P4): 10 tasks
- Phase 7 (User Story 5 - P5): 10 tasks
- Phase 8 (Polish): 13 tasks

**Parallel Opportunities**: 23 tasks marked [P] can run in parallel within their phase

**Independent Stories**: All 5 user stories are independently testable after foundational phase

**MVP Scope**: Phase 1 + Phase 2 + Phase 3 = 37 tasks (41% of total)

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- Avoid: vague tasks, same file conflicts, cross-story dependencies that break independence
- All tasks follow strict checklist format: `- [ ] TaskID [P?] [Story?] Description with file path`
