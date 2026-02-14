"""Message model for AI chatbot feature."""
from datetime import datetime
from uuid import UUID, uuid4
from typing import Optional
from enum import Enum
from sqlmodel import SQLModel, Field, Relationship


class MessageRole(str, Enum):
    """Message sender role."""
    USER = "user"
    ASSISTANT = "assistant"


class Message(SQLModel, table=True):
    """
    Represents a single message within a conversation (user or assistant).
    
    Attributes:
        id: Unique message identifier (UUID)
        conversation_id: Parent conversation reference
        role: Message sender role (user or assistant)
        content: Message text content
        created_at: Timestamp when message was created
    """
    __tablename__ = "messages"

    id: UUID = Field(default_factory=uuid4, primary_key=True)
    conversation_id: UUID = Field(foreign_key="conversations.id", index=True, nullable=False)
    role: MessageRole = Field(nullable=False)
    content: str = Field(max_length=10000, nullable=False)
    created_at: datetime = Field(default_factory=datetime.utcnow, nullable=False)

    # Relationships
    conversation: Optional["Conversation"] = Relationship(back_populates="messages")
