"""Chat API endpoint for AI chatbot."""
from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from typing import Optional, List, Dict, Any
from uuid import UUID, uuid4
from datetime import datetime
import logging

from models.conversation import Conversation
from models.message import Message, MessageRole
from agent import CohereAgent
from mcp.server import mcp_server
from core.database import get_session
from sqlmodel import Session, select

logger = logging.getLogger(__name__)

router = APIRouter()


class ChatRequest(BaseModel):
    """Chat request model."""
    conversation_id: Optional[str] = None
    message: str


class ChatResponse(BaseModel):
    """Chat response model."""
    conversation_id: str
    response: str
    tool_calls: List[Dict[str, Any]] = []


@router.post("/api/{user_id}/chat", response_model=ChatResponse)
async def chat(
    user_id: str,
    request: ChatRequest,
    session: Session = Depends(get_session)
):
    """
    Process a chat message and return AI response.

    Args:
        user_id: Authenticated user ID
        request: Chat request with message and optional conversation_id
        session: Database session

    Returns:
        Chat response with conversation_id, response text, and tool calls
    """
    try:
        # Validate user_id
        if not user_id or not user_id.strip():
            raise HTTPException(status_code=400, detail="User ID is required")

        # Validate message
        if not request.message or not request.message.strip():
            raise HTTPException(status_code=400, detail="Message cannot be empty")

        # Get or create conversation
        conversation = await _get_or_create_conversation(
            session, user_id, request.conversation_id
        )

        # Load conversation history
        history = await _load_conversation_history(session, conversation.id)

        # Save user message
        user_message = Message(
            conversation_id=conversation.id,
            role=MessageRole.USER,
            content=request.message.strip()
        )
        session.add(user_message)
        session.commit()

        # Initialize Cohere agent
        agent = CohereAgent()

        # Get tool schemas from MCP server
        tools = mcp_server.get_tool_schemas()

        # Process message with agent
        agent_response = await agent.chat(
            message=request.message,
            conversation_history=history,
            tools=tools,
            user_id=user_id
        )

        logger.info(f"📨 Agent response received")
        logger.info(f"📝 Response text: {agent_response.get('text', '')[:100]}")
        logger.info(f"🔧 Tool calls: {len(agent_response.get('tool_calls', []))} tools")
        if agent_response.get('tool_calls'):
            for tc in agent_response['tool_calls']:
                logger.info(f"   - Tool: {tc['name']}, Params: {tc['parameters']}")

        # Execute tool calls if any
        tool_results = []
        if agent_response.get("tool_calls"):
            for tool_call in agent_response["tool_calls"]:
                result = await mcp_server.execute_tool(
                    tool_call["name"],
                    tool_call["parameters"]
                )
                tool_results.append({
                    "tool_name": tool_call["name"],
                    "parameters": tool_call["parameters"],
                    "result": result
                })

                # Generate confirmation message based on tool result
                if result.get("success"):
                    action = tool_call["name"].replace("_task", "")
                    confirmation = agent.generate_confirmation(action, result)
                    agent_response["text"] = confirmation

        # Save assistant message
        assistant_message = Message(
            conversation_id=conversation.id,
            role=MessageRole.ASSISTANT,
            content=agent_response["text"]
        )
        session.add(assistant_message)
        session.commit()

        logger.info(f"Chat processed for user {user_id}, conversation {conversation.id}")

        return ChatResponse(
            conversation_id=str(conversation.id),
            response=agent_response["text"],
            tool_calls=tool_results
        )

    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Chat processing failed: {str(e)}")
        raise HTTPException(
            status_code=500,
            detail="An unexpected error occurred. Please try again."
        )


async def _get_or_create_conversation(
    session: Session,
    user_id: str,
    conversation_id: Optional[str]
) -> Conversation:
    """
    Get existing conversation or create new one.

    Args:
        session: Database session
        user_id: User ID
        conversation_id: Optional existing conversation ID

    Returns:
        Conversation instance
    """
    if conversation_id:
        # Try to get existing conversation
        try:
            conv_uuid = UUID(conversation_id)
            conversation = session.exec(
                select(Conversation).where(
                    Conversation.id == conv_uuid,
                    Conversation.user_id == user_id
                )
            ).first()

            if conversation:
                return conversation
        except ValueError:
            pass  # Invalid UUID, create new conversation

    # Create new conversation
    conversation = Conversation(user_id=user_id)
    session.add(conversation)
    session.commit()
    session.refresh(conversation)
    logger.info(f"Created new conversation: {conversation.id}")
    return conversation


async def _load_conversation_history(
    session: Session,
    conversation_id: UUID
) -> List[Dict[str, str]]:
    """
    Load conversation history from database.

    Args:
        session: Database session
        conversation_id: Conversation ID

    Returns:
        List of message dicts with role and content
    """
    messages = session.exec(
        select(Message)
        .where(Message.conversation_id == conversation_id)
        .order_by(Message.created_at)
    ).all()

    return [
        {
            "role": msg.role.value,
            "content": msg.content
        }
        for msg in messages[-20:]  # Last 20 messages for context
    ]
