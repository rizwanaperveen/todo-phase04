---
id: 0002
title: Create AI chatbot implementation plan
stage: plan
date: 2026-02-04
surface: agent
model: claude-sonnet-4-5-20250929
feature: 003-ai-chatbot
branch: 003-ai-chatbot
user: USER
command: /sp.plan
labels: ["plan", "ai-chatbot", "mcp", "cohere", "implementation", "error-handling"]
links:
  spec: ../spec.md
  ticket: null
  adr: null
  pr: null
files:
  - specs/003-ai-chatbot/plan.md
  - specs/003-ai-chatbot/research.md
  - specs/003-ai-chatbot/data-model.md
  - specs/003-ai-chatbot/quickstart.md
  - specs/003-ai-chatbot/contracts/chat-api.yaml
  - CLAUDE.md (agent context updated)
tests:
  - N/A
---

## Prompt

The plan must describe:
- Handling tool failures
- Handling missing tasks
- Handling invalid user input
- Recovery after server restart

────────────────────────────────────────
9. FINAL OUTPUT REQUIREMENT
────────────────────────────────────────

The final output MUST be:
- A complete execution roadmap
- Immediately usable by Claude Code
- Free of ambiguity
- Fully aligned with sp.constitution and sp.specify

If any requirement is unclear,
explicitly list clarification questions at the end.
Do NOT make assumptions.

## Response snapshot

Created comprehensive implementation plan for Todo AI Chatbot (Phase III) with complete error handling strategy and recovery procedures.

**Plan Structure**:
- Technical context defined (Python 3.11+, FastAPI, SQLModel, Cohere, MCP SDK, React, Tailwind CSS)
- Constitution check passed (all 11 compliance items verified)
- Project structure documented (backend + frontend web application)
- 7 implementation phases defined (Foundation → MCP → Agent → API → UI → Integration → Testing)

**Phase 0: Research** (research.md):
- 5 research questions answered with detailed findings
- MCP SDK integration pattern: Embed in FastAPI with startup events
- Cohere API tool calling: Native function calling support verified
- Chat UI library: @chatscope/chat-ui-kit-react selected
- Error handling patterns: Three-tier (tool, agent, API)
- Server restart recovery: Stateless architecture enables natural recovery

**Phase 1: Design** (data-model.md, contracts/, quickstart.md):
- 3 entities defined: Conversation (UUID, user_id, created_at), Message (UUID, conversation_id, role, content, created_at), Task (int, user_id, title, description, completed, timestamps)
- Database migrations specified with indexes and triggers
- API contract: POST /api/{user_id}/chat with OpenAPI 3.0 spec
- Quickstart guide: Setup, testing, troubleshooting, deployment

**Error Handling Strategy** (comprehensive):
- **Tool failures**: Structured error responses, user-friendly messages, logging
- **Missing tasks**: "Task not found" → offer to list tasks, handle ambiguous references
- **Invalid input**: Empty/nonsensical → clarification, off-topic → redirect, incomplete → ask questions
- **Server restart**: Stateless design enables natural recovery, frontend retry for in-flight requests, database connection pooling, MCP initialization on startup

**Implementation Phases**:
1. Phase 2: Foundation (Database & Models)
2. Phase 3: MCP Server & Tools (5 tools with validation)
3. Phase 4: Cohere Agent (Function calling, intent mapping)
4. Phase 5: Chat API Endpoint (Stateless, authenticated)
5. Phase 6: Frontend Chat UI (Responsive, animated)
6. Phase 7: Integration & Testing (E2E, performance, security)

**Risks & Mitigations**:
- MCP SDK compatibility: Early proof-of-concept, fallback plan
- Cohere API limitations: Verify tool calling early, document workarounds
- Chat UI library: Multiple options researched, custom fallback
- Performance: Connection pooling, caching, load testing
- Context limits: Windowing (last 10-20 messages)

**Agent Context Updated**:
- Added Python 3.11+ (backend), TypeScript/React 18+ (frontend)
- Added FastAPI, SQLModel, Cohere Python SDK, MCP SDK, React, Tailwind CSS
- Added Neon Serverless PostgreSQL with SQLModel ORM

## Outcome

- ✅ Impact: Complete implementation plan with 7 phases, comprehensive error handling strategy, and recovery procedures for all failure scenarios
- 🧪 Tests: N/A (planning phase - test strategy defined in plan)
- 📁 Files: 5 files created (plan.md, research.md, data-model.md, quickstart.md, contracts/chat-api.yaml) + agent context updated
- 🔁 Next prompts: Run /sp.tasks to generate implementation tasks from plan; Begin Phase 2 implementation (Foundation); Create proof-of-concept for MCP + Cohere integration
- 🧠 Reflection: Successfully created detailed implementation plan addressing all user requirements for error handling and recovery. Research phase resolved all technical unknowns (MCP integration, Cohere tool calling, chat UI library). Data model defines 3 entities with proper relationships and validation. Error handling strategy covers 4 scenarios (tool failures, missing tasks, invalid input, server restart) with specific user-facing messages and recovery procedures. Stateless architecture naturally supports server restart recovery. Plan is immediately actionable with clear phases and deliverables.

## Evaluation notes (flywheel)

- Failure modes observed: None
- Graders run and results (PASS/FAIL): Constitution check - PASS (11/11 items)
- Prompt variant (if applicable): N/A
- Next experiment (smallest change to try): N/A
