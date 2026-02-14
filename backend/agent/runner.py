"""
Agent runner/orchestrator for managing conversation context and tool execution.

This module provides a higher-level interface for running the Cohere agent
with proper conversation context management and tool execution orchestration.
"""
from typing import Dict, Any, List, Optional
from uuid import UUID
import logging

from agent import CohereAgent
from mcp.server import mcp_server
from models.message import Message
from sqlmodel import Session, select

logger = logging.getLogger(__name__)


class AgentRunner:
    """
    Orchestrates agent execution with conversation context management.

    This class handles:
    - Loading conversation history with windowing
    - Executing the agent with proper context
    - Managing tool execution flow
    - Generating user-friendly responses
    """

    def __init__(self, max_context_messages: int = 20):
        """
        Initialize the agent runner.

        Args:
            max_context_messages: Maximum number of messages to include in context
        """
        self.agent = CohereAgent()
        self.max_context_messages = max_context_messages
        logger.info(f"Agent runner initialized with max context: {max_context_messages}")

    async def run(
        self,
        message: str,
        user_id: str,
        conversation_id: UUID,
        session: Session
    ) -> Dict[str, Any]:
        """
        Run the agent with full conversation context.

        Args:
            message: User's message
            user_id: User ID for tool calls
            conversation_id: Conversation ID for context
            session: Database session

        Returns:
            Response dict with text, tool_calls, and metadata
        """
        try:
            # Load conversation history with windowing
            history = await self._load_conversation_history(
                session, conversation_id
            )

            # Get available tools from MCP server
            tools = mcp_server.get_tool_schemas()

            # Execute agent
            agent_response = await self.agent.chat(
                message=message,
                conversation_history=history,
                tools=tools,
                user_id=user_id
            )

            # Execute tool calls if any
            tool_results = []
            final_response = agent_response["text"]

            if agent_response.get("tool_calls"):
                tool_results = await self._execute_tools(
                    agent_response["tool_calls"]
                )

                # Generate confirmation message based on tool results
                if tool_results:
                    final_response = self._generate_response_from_tools(
                        tool_results
                    )

            logger.info(
                f"Agent run complete: {len(tool_results)} tools executed"
            )

            return {
                "text": final_response,
                "tool_calls": tool_results,
                "success": True
            }

        except Exception as e:
            logger.error(f"Agent run failed: {str(e)}")
            return {
                "text": "I'm having trouble processing your request right now. Please try again in a moment.",
                "tool_calls": [],
                "success": False,
                "error": str(e)
            }

    async def _load_conversation_history(
        self,
        session: Session,
        conversation_id: UUID
    ) -> List[Dict[str, str]]:
        """
        Load conversation history with context windowing.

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

        # Apply context windowing - last N messages
        windowed_messages = messages[-self.max_context_messages:]

        return [
            {
                "role": msg.role.value,
                "content": msg.content
            }
            for msg in windowed_messages
        ]

    async def _execute_tools(
        self,
        tool_calls: List[Dict[str, Any]]
    ) -> List[Dict[str, Any]]:
        """
        Execute all tool calls and collect results.

        Args:
            tool_calls: List of tool call dicts with name and parameters

        Returns:
            List of tool result dicts
        """
        results = []

        for tool_call in tool_calls:
            try:
                result = await mcp_server.execute_tool(
                    tool_call["name"],
                    tool_call["parameters"]
                )

                results.append({
                    "tool_name": tool_call["name"],
                    "parameters": tool_call["parameters"],
                    "result": result,
                    "success": result.get("success", False)
                })

                logger.info(
                    f"Tool executed: {tool_call['name']} - "
                    f"Success: {result.get('success', False)}"
                )

            except Exception as e:
                logger.error(
                    f"Tool execution failed: {tool_call['name']} - {str(e)}"
                )
                results.append({
                    "tool_name": tool_call["name"],
                    "parameters": tool_call["parameters"],
                    "result": {"success": False, "error": str(e)},
                    "success": False
                })

        return results

    def _generate_response_from_tools(
        self,
        tool_results: List[Dict[str, Any]]
    ) -> str:
        """
        Generate user-friendly response from tool execution results.

        Args:
            tool_results: List of tool result dicts

        Returns:
            User-friendly response message
        """
        # Get the first successful tool result
        for tool_result in tool_results:
            if tool_result.get("success"):
                tool_name = tool_result["tool_name"]
                result_data = tool_result["result"]

                # Extract action from tool name (e.g., "add_task" -> "add")
                action = tool_name.replace("_task", "")

                # Generate confirmation using agent's method
                return self.agent.generate_confirmation(action, result_data)

        # If no successful tools, return error message
        return "I wasn't able to complete that action. Please try again."


# Global runner instance
agent_runner = AgentRunner()
