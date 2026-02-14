# Data Model: Todo AI Chatbot (Phase III)

**Date**: 2026-02-04
**Feature**: 003-ai-chatbot
**Purpose**: Define database entities, relationships, and validation rules

## Overview

This document defines the data model for the AI chatbot feature. All entities use SQLModel ORM for type safety and database operations. The model supports stateless backend architecture with database-persisted conversations.

## Entity Definitions

### Conversation

Represents a chat session between a user and the AI chatbot.

**Fields**:
- `id` (UUID, primary key): Unique conversation identifier
- `user_id` (String, required, indexed): User who owns this conversation
- `created_at` (DateTime, required): Timestamp when conversation was created

**Relationships**:
- One-to-many with Message (one conversation has many messages)

**Validation Rules**:
- `user_id` must be non-empty string
- `created_at` defaults to current timestamp

**Indexes**:
- Index on `user_id` for efficient user conversation lookup

**SQLModel Schema**:
```python
from sqlmodel import SQLModel, Field, Relationship
from datetime import datetime
from uuid import UUID, uuid4
from typing import Optional, List

class Conversation(SQLModel, table=True):
    __tablename__ = "conversations"

    id: UUID = Field(default_factory=uuid4, primary_key=True)
    user_id: str = Field(index=True, nullable=False)
    created_at: datetime = Field(default_factory=datetime.utcnow, nullable=False)

    # Relationships
    messages: List["Message"] = Relationship(back_populates="conversation")
```

**Notes**:
- UUID used for conversation IDs to avoid enumeration attacks
- `user_id` is a string to support various authentication systems
- No explicit foreign key to users table (assumes external auth system)

---

### Message

Represents a single message within a conversation (user or assistant).

**Fields**:
- `id` (UUID, primary key): Unique message identifier
- `conversation_id` (UUID, foreign key, required, indexed): Parent conversation
- `role` (Enum: "user" | "assistant", required): Message sender role
- `content` (Text, required): Message text content
- `created_at` (DateTime, required): Timestamp when message was created

**Relationships**:
- Many-to-one with Conversation (many messages belong to one conversation)

**Validation Rules**:
- `role` must be either "user" or "assistant"
- `content` must be non-empty string (max 10,000 characters)
- `conversation_id` must reference existing conversation
- `created_at` defaults to current timestamp

**Indexes**:
- Index on `conversation_id` for efficient message retrieval
- Composite index on `(conversation_id, created_at)` for ordered message history

**SQLModel Schema**:
```python
from sqlmodel import SQLModel, Field, Relationship
from datetime import datetime
from uuid import UUID, uuid4
from typing import Optional
from enum import Enum

class MessageRole(str, Enum):
    USER = "user"
    ASSISTANT = "assistant"

class Message(SQLModel, table=True):
    __tablename__ = "messages"

    id: UUID = Field(default_factory=uuid4, primary_key=True)
    conversation_id: UUID = Field(foreign_key="conversations.id", index=True, nullable=False)
    role: MessageRole = Field(nullable=False)
    content: str = Field(max_length=10000, nullable=False)
    created_at: datetime = Field(default_factory=datetime.utcnow, nullable=False)

    # Relationships
    conversation: Optional[Conversation] = Relationship(back_populates="messages")
```

**Notes**:
- Messages ordered by `created_at` for conversation history
- 10,000 character limit prevents abuse while allowing detailed messages
- Role enum ensures type safety

---

### Task

Represents a todo item that can be managed via the chatbot.

**Fields**:
- `id` (Integer, primary key, auto-increment): Unique task identifier
- `user_id` (String, required, indexed): User who owns this task
- `title` (String, required): Task title/name
- `description` (Text, optional): Detailed task description
- `completed` (Boolean, required): Task completion status
- `created_at` (DateTime, required): Timestamp when task was created
- `updated_at` (DateTime, required): Timestamp when task was last modified

**Relationships**:
- None (tasks are independent entities)

**Validation Rules**:
- `user_id` must be non-empty string
- `title` must be non-empty string (max 200 characters per constitution)
- `description` optional (max 1000 characters per constitution)
- `completed` defaults to False
- `created_at` defaults to current timestamp
- `updated_at` auto-updates on modification

**Indexes**:
- Index on `user_id` for efficient user task lookup
- Composite index on `(user_id, completed)` for filtered task queries

**SQLModel Schema**:
```python
from sqlmodel import SQLModel, Field
from datetime import datetime
from typing import Optional

class Task(SQLModel, table=True):
    __tablename__ = "tasks"

    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: str = Field(index=True, nullable=False)
    title: str = Field(max_length=200, nullable=False)
    description: Optional[str] = Field(default=None, max_length=1000)
    completed: bool = Field(default=False, nullable=False)
    created_at: datetime = Field(default_factory=datetime.utcnow, nullable=False)
    updated_at: datetime = Field(default_factory=datetime.utcnow, nullable=False)
```

**Notes**:
- Integer ID used for tasks (simpler for user reference: "task 5")
- `updated_at` should be updated automatically on save (requires database trigger or ORM hook)
- Title and description limits enforce constitution data validation rules

---

## Entity Relationships

```
User (external auth system)
  |
  +-- 1:N --> Conversation
  |              |
  |              +-- 1:N --> Message
  |
  +-- 1:N --> Task
```

**Relationship Rules**:
- One user can have multiple conversations
- One conversation can have multiple messages
- One user can have multiple tasks
- Tasks are independent of conversations (no direct relationship)
- Messages reference conversations via foreign key
- All entities reference users via `user_id` string (no foreign key constraint)

---

## Database Migrations

### Initial Migration: Create Tables

**Migration Name**: `001_create_chatbot_tables`

**Up Migration**:
```sql
-- Create conversations table
CREATE TABLE conversations (
    id UUID PRIMARY KEY,
    user_id VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_conversations_user_id ON conversations(user_id);

-- Create messages table
CREATE TABLE messages (
    id UUID PRIMARY KEY,
    conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    role VARCHAR(20) NOT NULL CHECK (role IN ('user', 'assistant')),
    content TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_messages_conversation_id ON messages(conversation_id);
CREATE INDEX idx_messages_conversation_created ON messages(conversation_id, created_at);

-- Create tasks table (if not exists)
CREATE TABLE IF NOT EXISTS tasks (
    id SERIAL PRIMARY KEY,
    user_id VARCHAR(255) NOT NULL,
    title VARCHAR(200) NOT NULL,
    description VARCHAR(1000),
    completed BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_tasks_user_id ON tasks(user_id);
CREATE INDEX idx_tasks_user_completed ON tasks(user_id, completed);

-- Create trigger to auto-update updated_at on tasks
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_tasks_updated_at BEFORE UPDATE ON tasks
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
```

**Down Migration**:
```sql
DROP TRIGGER IF EXISTS update_tasks_updated_at ON tasks;
DROP FUNCTION IF EXISTS update_updated_at_column();
DROP TABLE IF EXISTS messages CASCADE;
DROP TABLE IF EXISTS conversations CASCADE;
-- Note: Don't drop tasks table if it existed before this migration
```

---

## Data Access Patterns

### Conversation Queries

**Load Conversation History**:
```python
# Pseudocode
def get_conversation_with_messages(conversation_id: UUID, user_id: str) -> Conversation:
    conversation = session.query(Conversation).filter(
        Conversation.id == conversation_id,
        Conversation.user_id == user_id
    ).first()

    if not conversation:
        raise NotFoundError("Conversation not found")

    # Messages loaded via relationship, ordered by created_at
    messages = sorted(conversation.messages, key=lambda m: m.created_at)
    return conversation, messages
```

**Create New Conversation**:
```python
# Pseudocode
def create_conversation(user_id: str) -> Conversation:
    conversation = Conversation(user_id=user_id)
    session.add(conversation)
    session.commit()
    return conversation
```

**List User Conversations**:
```python
# Pseudocode
def list_user_conversations(user_id: str, limit: int = 20) -> List[Conversation]:
    conversations = session.query(Conversation).filter(
        Conversation.user_id == user_id
    ).order_by(Conversation.created_at.desc()).limit(limit).all()
    return conversations
```

### Message Queries

**Add Message to Conversation**:
```python
# Pseudocode
def add_message(conversation_id: UUID, role: MessageRole, content: str) -> Message:
    message = Message(
        conversation_id=conversation_id,
        role=role,
        content=content
    )
    session.add(message)
    session.commit()
    return message
```

**Get Recent Messages**:
```python
# Pseudocode
def get_recent_messages(conversation_id: UUID, limit: int = 20) -> List[Message]:
    messages = session.query(Message).filter(
        Message.conversation_id == conversation_id
    ).order_by(Message.created_at.desc()).limit(limit).all()
    return list(reversed(messages))  # Return in chronological order
```

### Task Queries

**List User Tasks**:
```python
# Pseudocode
def list_tasks(user_id: str, completed: Optional[bool] = None) -> List[Task]:
    query = session.query(Task).filter(Task.user_id == user_id)
    if completed is not None:
        query = query.filter(Task.completed == completed)
    return query.order_by(Task.created_at.desc()).all()
```

**Create Task**:
```python
# Pseudocode
def create_task(user_id: str, title: str, description: Optional[str] = None) -> Task:
    task = Task(user_id=user_id, title=title, description=description)
    session.add(task)
    session.commit()
    return task
```

**Update Task**:
```python
# Pseudocode
def update_task(task_id: int, user_id: str, title: Optional[str] = None,
                description: Optional[str] = None) -> Task:
    task = session.query(Task).filter(
        Task.id == task_id,
        Task.user_id == user_id
    ).first()

    if not task:
        raise NotFoundError("Task not found")

    if title is not None:
        task.title = title
    if description is not None:
        task.description = description

    session.commit()
    return task
```

**Complete Task**:
```python
# Pseudocode
def complete_task(task_id: int, user_id: str) -> Task:
    task = session.query(Task).filter(
        Task.id == task_id,
        Task.user_id == user_id
    ).first()

    if not task:
        raise NotFoundError("Task not found")

    task.completed = True
    session.commit()
    return task
```

**Delete Task**:
```python
# Pseudocode
def delete_task(task_id: int, user_id: str) -> None:
    task = session.query(Task).filter(
        Task.id == task_id,
        Task.user_id == user_id
    ).first()

    if not task:
        raise NotFoundError("Task not found")

    session.delete(task)
    session.commit()
```

---

## Performance Considerations

### Indexing Strategy
- **user_id indexes**: Enable fast filtering by user (all entities)
- **conversation_id index**: Enable fast message lookup
- **Composite indexes**: Optimize common query patterns (user + completed, conversation + created_at)

### Query Optimization
- **Limit conversation history**: Load only last 20 messages for context
- **Pagination**: Implement pagination for conversation lists
- **Eager loading**: Use SQLModel relationships to avoid N+1 queries
- **Connection pooling**: Reuse database connections

### Data Growth Management
- **Conversation retention**: Consider archiving old conversations (>90 days)
- **Message cleanup**: Delete messages when parent conversation deleted (CASCADE)
- **Task cleanup**: Optional: Archive completed tasks after retention period

---

## Security Considerations

### User Isolation
- **All queries filter by user_id**: Prevent cross-user data access
- **No user enumeration**: Use UUIDs for conversations to prevent ID guessing
- **Validation**: Always validate user_id matches authenticated user

### Data Validation
- **Length limits**: Enforce max lengths on title, description, content
- **Required fields**: Enforce non-null constraints at database level
- **Enum validation**: Use database CHECK constraints for role field

### Referential Integrity
- **Foreign keys**: Enforce conversation-message relationship
- **Cascade deletes**: Delete messages when conversation deleted
- **No orphaned data**: Ensure all entities have valid user_id

---

## Testing Strategy

### Unit Tests
- Test entity creation with valid data
- Test validation rules (max lengths, required fields)
- Test default values (created_at, completed)
- Test enum validation (MessageRole)

### Integration Tests
- Test conversation creation and message addition
- Test task CRUD operations with user isolation
- Test cascade deletes (conversation → messages)
- Test query performance with indexes

### Data Integrity Tests
- Test foreign key constraints
- Test user_id validation
- Test concurrent updates (optimistic locking if needed)

---

## Next Steps

1. ✅ Data model defined with SQLModel schemas
2. ⏭️ Create database migration scripts
3. ⏭️ Implement data access layer with SQLModel
4. ⏭️ Write unit tests for entity validation
5. ⏭️ Create API contracts (contracts/chat-api.yaml)
