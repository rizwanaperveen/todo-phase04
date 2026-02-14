"""
Cohere Agent for Todo AI Chatbot
--------------------------------
- Uses Cohere Command model
- Supports MCP-style tool calling
- Async-safe (FastAPI compatible)
- Stateless (DB handles state)
"""

import os
import asyncio
import logging
from functools import partial
from typing import Dict, Any, List, Optional

import cohere

logger = logging.getLogger(__name__)


class CohereAgent:
    """
    Cohere-powered AI agent with MCP tool calling support.
    """

    def __init__(self, api_key: Optional[str] = None):
        self.api_key = api_key or os.getenv("COHERE_API_KEY")

        if not self.api_key:
            raise RuntimeError("COHERE_API_KEY not found in environment")

        self.client = cohere.Client(self.api_key)
        logger.info("✅ CohereAgent initialized")

    # ------------------------------------------------------------------
    # MAIN CHAT METHOD
    # ------------------------------------------------------------------
    async def chat(
        self,
        message: str,
        conversation_history: List[Dict[str, str]],
        tools: List[Dict[str, Any]],
        user_id: str
    ) -> Dict[str, Any]:
        """
        Process user message and return assistant response + tool calls.
        """
        try:
            chat_history = self._format_history(conversation_history)
            formatted_tools = self._format_tools(tools)

            loop = asyncio.get_event_loop()

            response = await loop.run_in_executor(
                None,
                partial(
                    self.client.chat,
                    model="command-a-03-2025",
                    message=message,
                    chat_history=chat_history,
                    tools=formatted_tools
                )
            )

            result = {
                "text": response.text,
                "tool_calls": []
            }

            # Extract tool calls (if any)
            if getattr(response, "tool_calls", None):
                for call in response.tool_calls:
                    params = call.parameters or {}
                    params["user_id"] = user_id

                    logger.info(f"🤖 Tool call from Cohere: {call.name}")
                    logger.info(f"📋 Original parameters: {call.parameters}")
                    logger.info(f"📋 After adding user_id: {params}")

                    result["tool_calls"].append({
                        "name": call.name,
                        "parameters": params
                    })

            logger.info(
                f"🧠 Chat processed | tools_called={len(result['tool_calls'])}"
            )
            return result

        except Exception as e:
            logger.exception("❌ Chat processing failed")
            return {
                "text": "⚠️ I had trouble processing that. Please try again.",
                "tool_calls": [],
                "error": str(e)
            }

    # ------------------------------------------------------------------
    # FORMAT CONVERSATION HISTORY
    # ------------------------------------------------------------------
    def _format_history(
        self,
        history: List[Dict[str, str]]
    ) -> List[Dict[str, str]]:
        """
        Convert DB messages into Cohere chat format.
        """
        formatted = []

        for msg in history[-20:]:  # keep last 20 messages
            formatted.append({
                "role": "USER" if msg["role"] == "user" else "CHATBOT",
                "message": msg["content"]
            })

        return formatted

    # ------------------------------------------------------------------
    # FORMAT MCP TOOLS FOR COHERE
    # ------------------------------------------------------------------
    def _format_tools(
        self,
        tools: List[Dict[str, Any]]
    ) -> List[Dict[str, Any]]:
        """
        Convert MCP tool schemas to Cohere-compatible format.

        Our tool schemas are already in Cohere format with parameter_definitions,
        so we just return them as-is.
        """
        return tools

    # ------------------------------------------------------------------
    # FRIENDLY CONFIRMATION MESSAGES
    # ------------------------------------------------------------------
    def generate_confirmation(
        self,
        action: str,
        details: Dict[str, Any]
    ) -> str:
        if action == "add":
            return f"✅ Added task: {details.get('title', 'task')}"
        if action == "complete":
            return f"✅ Completed: {details.get('title', 'task')}"
        if action == "update":
            return f"✏️ Updated task: {details.get('title', 'task')}"
        if action == "delete":
            return f"🗑️ Deleted task: {details.get('title', 'task')}"
        if action == "list":
            return self._format_task_list(details.get("tasks", []))
        return "✅ Done!"

    def _format_task_list(self, tasks: List[Dict[str, Any]]) -> str:
        if not tasks:
            return "You don’t have any tasks yet. Want to add one?"

        lines = ["📝 **Your tasks:**"]
        for i, task in enumerate(tasks, 1):
            status = "✔️" if task.get("completed") else "⭕"
            lines.append(f"{i}. {status} {task['title']}")

        return "\n".join(lines)
