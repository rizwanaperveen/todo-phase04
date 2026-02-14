"""
MCP Server implementation for AI chatbot.

This module provides the MCP (Model Context Protocol) server that manages
tool registration and execution for the AI chatbot.
"""
from typing import Dict, Callable, Any, List
from fastapi import FastAPI
from mcp.tools import register_tools
import logging

logger = logging.getLogger(__name__)


class MCPServer:
    """
    MCP Server for managing and executing tools.
    
    The server maintains a registry of tools that can be invoked by the
    Cohere agent to perform task operations.
    """
    
    def __init__(self):
        """Initialize the MCP server with an empty tool registry."""
        self.tools: Dict[str, Callable] = {}
        self.tool_schemas: List[Dict[str, Any]] = []
        logger.info("MCP Server initialized")
    
    def register_tool(
        self,
        name: str,
        handler: Callable,
        schema: Dict[str, Any]
    ) -> None:
        """
        Register a tool with the MCP server.
        
        Args:
            name: Tool name (e.g., "add_task")
            handler: Function to execute when tool is called
            schema: Tool schema for Cohere API (name, description, parameters)
        """
        self.tools[name] = handler
        self.tool_schemas.append(schema)
        logger.info(f"Registered tool: {name}")
    
    async def execute_tool(
        self,
        tool_name: str,
        parameters: Dict[str, Any]
    ) -> Dict[str, Any]:
        """
        Execute a registered tool with given parameters.

        Args:
            tool_name: Name of the tool to execute
            parameters: Tool parameters

        Returns:
            Tool execution result with success status and data/error
        """
        if tool_name not in self.tools:
            logger.error(f"Tool not found: {tool_name}")
            return {
                "success": False,
                "error": f"Tool '{tool_name}' not found"
            }

        try:
            # Log parameters for debugging
            logger.info(f"🔧 Executing tool: {tool_name}")
            logger.info(f"📦 Parameters received: {parameters}")

            handler = self.tools[tool_name]
            result = await handler(**parameters)
            logger.info(f"✅ Tool executed successfully: {tool_name}")
            return result
        except Exception as e:
            logger.error(f"❌ Tool execution failed: {tool_name}, error: {str(e)}")
            logger.exception("Full traceback:")
            return {
                "success": False,
                "error": str(e)
            }
    
    def get_tool_schemas(self) -> List[Dict[str, Any]]:
        """
        Get all registered tool schemas for Cohere API.
        
        Returns:
            List of tool schemas
        """
        return self.tool_schemas


# Global MCP server instance
mcp_server = MCPServer()


def setup_mcp_server(app: FastAPI) -> None:
    """
    Setup MCP server with FastAPI application lifecycle.
    
    Args:
        app: FastAPI application instance
    """
    @app.on_event("startup")
    async def startup_mcp():
        """Initialize MCP server on application startup."""
        logger.info("MCP Server starting up...")
        # Tools will be registered in tools.py
        register_tools(mcp_server)
        logger.info("MCP Server ready")
    
    @app.on_event("shutdown")
    async def shutdown_mcp():
        """Cleanup MCP server on application shutdown."""
        logger.info("MCP Server shutting down...")
        mcp_server.tools.clear()
        mcp_server.tool_schemas.clear()
        logger.info("MCP Server shutdown complete")
