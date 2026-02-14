---
id: 0002
title: Update constitution Phase III AI chatbot
stage: constitution
date: 2026-02-04
surface: agent
model: claude-sonnet-4-5-20250929
feature: none
branch: 002-todo-backend
user: USER
command: /sp.constitution
labels: ["constitution", "phase-iii", "mcp", "cohere", "architecture"]
links:
  spec: null
  ticket: null
  adr: null
  pr: null
files:
  - .specify/memory/constitution.md
  - .specify/templates/tasks-template.md
  - .specify/templates/plan-template.md
tests:
  - N/A
---

## Prompt

You are operating under the Spec-Kit Plus Constitution for the Todo AI Chatbot project.

This constitution defines non-negotiable architectural, behavioral, and development rules.
All agents MUST comply with this constitution at all times.
Violations are not allowed.

────────────────────────────────────────
1. PROJECT IDENTITY
────────────────────────────────────────

Project Name: Todo AI Chatbot (Phase III – Basic Level)

Objective:
Build a fully functional AI-powered Todo chatbot that manages tasks through natural language using:
- MCP (Model Context Protocol)
- Agentic Dev Stack workflow
- Cohere API for all LLM and agent logic

The chatbot must support:
- Add, list, update, complete, and delete tasks
- Conversational interaction
- Stateless backend with persistent database state

────────────────────────────────────────
2. CORE PRINCIPLES
────────────────────────────────────────

I. MCP-First Architecture
All task operations MUST be performed through MCP tools.
Direct database manipulation by agents is strictly prohibited.

II. Cohere API Exclusivity
All LLM reasoning MUST use Cohere API exclusively.
No OpenAI or other LLM provider APIs are allowed.

III. Agent Tool-Calling Discipline
Agents MUST use MCP tools exclusively for task operations.
Agents must never fabricate task IDs.

IV. Stateless Backend with Persistent State
Backend API must be stateless—no conversational state stored on server.
All persistent state must be in Neon PostgreSQL via SQLModel ORM.

V. Natural Language Intent Mapping
Agents MUST map user intents to specific MCP tool invocations.

VI. Conversational UX Standards
Agents MUST confirm actions in natural language.
Be friendly, concise, and helpful.
Handle errors gracefully.

VII. Database Integrity
All database operations must use SQLModel ORM.

────────────────────────────────────────
4. ARCHITECTURE RULES
────────────────────────────────────────

The system MUST follow this architecture:

Frontend:
- OpenAI ChatKit UI (or compatible Chat UI)
- Stateless requests

Backend:
- Python FastAPI
- Single chat endpoint:
  POST /api/{user_id}/chat

AI Layer:
- Agent + Runner abstraction
- Uses MCP tools for task management
- Uses Cohere API for reasoning and responses

MCP Server:
- Built using Official MCP SDK
- Exposes task tools only
- Stateless by design

Database:
- Neon Serverless PostgreSQL
- SQLModel ORM
- Persistent storage for:
  - tasks
  - conversations
  - messages

The server must NEVER store conversational state.

────────────────────────────────────────
5. MCP TOOL SPECIFICATIONS
────────────────────────────────────────

Tools:
- add_task
- list_tasks
- update_task
- complete_task
- delete_task

Rules:
- Tools must be stateless
- Tools must persist state via database
- Agents may chain multiple tools in one turn
- Agents must never fabricate task IDs

────────────────────────────────────────
7. AGENT BEHAVIOR RULES
────────────────────────────────────────

Agents MUST follow these mappings:

User intent → Tool usage:

- Add / create / remember → add_task
- Show / list / see → list_tasks
- Done / complete / finished → complete_task
- Delete / remove / cancel → delete_task
- Change / update / rename → update_task

Behavioral constraints:
- Always confirm actions in natural language
- Be friendly, concise, and helpful
- If task ambiguity exists, ask a clarification question
- Handle errors gracefully (task not found, invalid ID)

## Response snapshot

Updated the Todo AI Chatbot project constitution from v1.0.0 (Phase II) to v2.0.0 (Phase III).

**Major Changes (MAJOR version bump)**:
- Removed Phase II multi-agent workflow principles (6 specialized agents)
- Removed Next.js/Better Auth/JWT authentication stack
- Added MCP-First Architecture principle
- Added Cohere API Exclusivity principle
- Added Agent Tool-Calling Discipline principle
- Added Stateless Backend with Persistent State principle
- Added Natural Language Intent Mapping principle
- Added Conversational UX Standards principle
- Added Database Integrity principle
- Added comprehensive MCP Tool Specifications section
- Added Agent Behavior Rules with intent-to-tool mappings
- Updated Technology Constraints to Phase III stack (FastAPI, Cohere, MCP SDK)
- Updated Security rules for user isolation via MCP tools

**Files Modified**:
1. `.specify/memory/constitution.md` - Complete rewrite for Phase III architecture
2. `.specify/templates/tasks-template.md` - Updated Constitution Compliance checklist
3. `.specify/templates/plan-template.md` - Updated Constitution Check section

**Sync Impact Report** (prepended to constitution):
- Documents all principle changes (6 removed, 7 added)
- Lists templates requiring updates (spec, plan, tasks, commands)
- Identifies runtime docs needing updates (README, SETUP)
- Includes follow-up TODOs for MCP/Cohere documentation

**Version Rationale**:
MAJOR bump (1.0.0 → 2.0.0) justified because:
- Backward incompatible architectural changes (Phase II → Phase III)
- Complete technology stack replacement
- Removed core principles (multi-agent workflow, JWT auth)
- Added fundamentally different principles (MCP-first, Cohere-only)

## Outcome

- ✅ Impact: Constitution updated from v1.0.0 to v2.0.0 with Phase III AI Chatbot architecture principles
- 🧪 Tests: N/A (documentation update)
- 📁 Files: 3 files modified (constitution.md, tasks-template.md, plan-template.md)
- 🔁 Next prompts: Update spec-template.md for AI chatbot requirements structure; Update command files in .claude/commands/ for Phase III context; Update README.md and SETUP.md with Phase III architecture; Create MCP server implementation guide; Document Cohere API setup
- 🧠 Reflection: Successfully migrated constitution from Phase II (multi-agent, Next.js/Better Auth) to Phase III (MCP/Cohere AI chatbot). The MAJOR version bump appropriately reflects the architectural paradigm shift. Template updates ensure consistency across planning artifacts.

## Evaluation notes (flywheel)

- Failure modes observed: None
- Graders run and results (PASS/FAIL): N/A
- Prompt variant (if applicable): N/A
- Next experiment (smallest change to try): N/A
