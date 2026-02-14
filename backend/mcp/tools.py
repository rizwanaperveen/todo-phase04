"""
MCP Tools for task management operations.
Handles CRUD operations for tasks via MCP server.
"""

from typing import Dict, Any, Optional
from datetime import datetime
import logging

from sqlmodel import select

from models.task import Task
from core.database import get_session

logger = logging.getLogger(__name__)


# ------------------------
# Helper: get db session
# ------------------------
def get_db():
    return next(get_session())


# ------------------------
# ADD TASK
# ------------------------
async def add_task(
    user_id: str,
    title: str,
    description: Optional[str] = None,
) -> Dict[str, Any]:

    if not user_id.strip():
        return {"success": False, "error": "User ID is required"}

    if not title.strip():
        return {"success": False, "error": "Task title is required"}

    try:
        session = get_db()

        task = Task(
            user_id=user_id,
            title=title.strip(),
            description=description.strip() if description else None,
            completed=False,
        )

        session.add(task)
        session.commit()
        session.refresh(task)

        return {
            "success": True,
            "task": {
                "id": task.id,
                "title": task.title,
                "description": task.description,
                "completed": task.completed,
                "created_at": task.created_at.isoformat(),
            },
        }

    except Exception as e:
        logger.exception("Add task failed")
        return {"success": False, "error": str(e)}


# ------------------------
# LIST TASKS
# ------------------------
async def list_tasks(
    user_id: str,
    completed: Optional[bool] = None,
) -> Dict[str, Any]:

    if not user_id.strip():
        return {"success": False, "error": "User ID is required"}

    try:
        session = get_db()

        query = select(Task).where(Task.user_id == user_id)

        if completed is not None:
            query = query.where(Task.completed == completed)

        tasks = session.exec(query.order_by(Task.created_at.desc())).all()

        return {
            "success": True,
            "tasks": [
                {
                    "id": t.id,
                    "title": t.title,
                    "description": t.description,
                    "completed": t.completed,
                    "created_at": t.created_at.isoformat(),
                }
                for t in tasks
            ],
        }

    except Exception as e:
        logger.exception("List tasks failed")
        return {"success": False, "error": str(e)}


# ------------------------
# COMPLETE TASK
# ------------------------
async def complete_task(
    user_id: str,
    task_id: Optional[str] = None,
    title: Optional[str] = None,
) -> Dict[str, Any]:
    """Complete a task by ID or title."""

    try:
        session = get_db()

        # If title provided, find task by title
        if title and not task_id:
            task = session.exec(
                select(Task).where(
                    Task.user_id == user_id,
                    Task.title.ilike(f"%{title.strip()}%"),
                    Task.completed == False
                )
            ).first()

            if not task:
                return {"success": False, "error": f"Could not find incomplete task matching '{title}'"}
            task_id = task.id

        if not task_id:
            return {"success": False, "error": "Either task_id or title is required"}

        # Get task by ID
        task = session.exec(
            select(Task).where(
                Task.id == task_id,
                Task.user_id == user_id,
            )
        ).first()

        if not task:
            return {"success": False, "error": "Task not found"}

        if task.completed:
            return {"success": False, "error": "Task already completed"}

        task.completed = True
        task.updated_at = datetime.utcnow()

        session.add(task)
        session.commit()
        session.refresh(task)

        return {
            "success": True,
            "task": {
                "id": task.id,
                "title": task.title,
                "completed": task.completed,
            },
        }

    except Exception as e:
        logger.exception("Complete task failed")
        return {"success": False, "error": str(e)}


# ------------------------
# UPDATE TASK
# ------------------------
async def update_task(
    user_id: str,
    task_id: Optional[str] = None,
    title: Optional[str] = None,
    description: Optional[str] = None,
    old_title: Optional[str] = None,
) -> Dict[str, Any]:
    """Update a task by ID or old_title."""

    try:
        session = get_db()

        # If old_title provided, find task by title
        if old_title and not task_id:
            task = session.exec(
                select(Task).where(
                    Task.user_id == user_id,
                    Task.title.ilike(f"%{old_title.strip()}%")
                )
            ).first()

            if not task:
                return {"success": False, "error": f"Could not find task matching '{old_title}'"}
            task_id = task.id

        if not task_id:
            return {"success": False, "error": "Either task_id or old_title is required"}

        if not title and description is None:
            return {"success": False, "error": "Nothing to update"}

        # Get task by ID
        task = session.exec(
            select(Task).where(
                Task.id == task_id,
                Task.user_id == user_id,
            )
        ).first()

        if not task:
            return {"success": False, "error": "Task not found"}

        if title:
            task.title = title.strip()
        if description is not None:
            task.description = description.strip() if description else None

        task.updated_at = datetime.utcnow()

        session.add(task)
        session.commit()
        session.refresh(task)

        return {
            "success": True,
            "task": {
                "id": task.id,
                "title": task.title,
                "description": task.description,
            },
        }

    except Exception as e:
        logger.exception("Update task failed")
        return {"success": False, "error": str(e)}


# ------------------------
# DELETE TASK
# ------------------------
async def delete_task(
    user_id: str,
    task_id: Optional[str] = None,
    title: Optional[str] = None,
) -> Dict[str, Any]:
    """Delete a task by ID or title."""

    try:
        session = get_db()

        # If title provided, find task by title
        if title and not task_id:
            task = session.exec(
                select(Task).where(
                    Task.user_id == user_id,
                    Task.title.ilike(f"%{title.strip()}%")
                )
            ).first()

            if not task:
                return {"success": False, "error": f"Could not find task matching '{title}'"}
            task_id = task.id

        if not task_id:
            return {"success": False, "error": "Either task_id or title is required"}

        # Get task by ID
        task = session.exec(
            select(Task).where(
                Task.id == task_id,
                Task.user_id == user_id,
            )
        ).first()

        if not task:
            return {"success": False, "error": "Task not found"}

        session.delete(task)
        session.commit()

        return {"success": True, "task_id": task_id, "title": task.title}

    except Exception as e:
        logger.exception("Delete task failed")
        return {"success": False, "error": str(e)}


# ------------------------
# TOOL SCHEMAS FOR COHERE
# ------------------------
TOOL_SCHEMAS = [
    {
        "name": "add_task",
        "description": "Create a new task for the user. Use this when the user wants to add, create, or make a new task.",
        "parameter_definitions": {
            "title": {
                "type": "string",
                "description": "The task title or description of what needs to be done",
                "required": True
            },
            "description": {
                "type": "string",
                "description": "Optional additional details about the task",
                "required": False
            }
        }
    },
    {
        "name": "list_tasks",
        "description": "List all tasks for the user. Use this when the user wants to see, show, list, or view their tasks.",
        "parameter_definitions": {
            "completed": {
                "type": "boolean",
                "description": "Filter by completion status: true for completed tasks only, false for incomplete tasks only, omit to show all tasks",
                "required": False
            }
        }
    },
    {
        "name": "complete_task",
        "description": "Mark a task as completed or done. Use this when the user wants to complete, finish, mark as done, or check off a task. You can identify the task by its UUID or by its title.",
        "parameter_definitions": {
            "task_id": {
                "type": "string",
                "description": "The UUID of the task to mark as completed (optional if title is provided)",
                "required": False
            },
            "title": {
                "type": "string",
                "description": "The title or partial title of the task to complete (optional if task_id is provided). Extract from phrases like 'complete buy groceries' or 'mark buy milk as done'.",
                "required": False
            }
        }
    },
    {
        "name": "update_task",
        "description": "Update a task's title or description. Use this when the user wants to change, edit, modify, rename, or update a task. You can identify the task by its UUID or by its current title.",
        "parameter_definitions": {
            "task_id": {
                "type": "string",
                "description": "The UUID of the task to update (optional if old_title is provided)",
                "required": False
            },
            "old_title": {
                "type": "string",
                "description": "The current title or partial title of the task to find (optional if task_id is provided). Extract from phrases like 'change buy groceries' or 'update the milk task'.",
                "required": False
            },
            "title": {
                "type": "string",
                "description": "New task title to set. Extract from phrases like 'to buy milk' or 'change to call mom'.",
                "required": False
            },
            "description": {
                "type": "string",
                "description": "New task description to set",
                "required": False
            }
        }
    },
    {
        "name": "delete_task",
        "description": "Delete or remove a task permanently. Use this when the user wants to delete, remove, or get rid of a task. You can identify the task by its UUID or by its title.",
        "parameter_definitions": {
            "task_id": {
                "type": "string",
                "description": "The UUID of the task to delete (optional if title is provided)",
                "required": False
            },
            "title": {
                "type": "string",
                "description": "The title or partial title of the task to delete (optional if task_id is provided). Extract from phrases like 'delete buy groceries' or 'remove the milk task'.",
                "required": False
            }
        }
    }
]


# ------------------------
# REGISTER TOOLS
# ------------------------
def register_tools(mcp_server):
    mcp_server.register_tool("add_task", add_task, TOOL_SCHEMAS[0])
    mcp_server.register_tool("list_tasks", list_tasks, TOOL_SCHEMAS[1])
    mcp_server.register_tool("complete_task", complete_task, TOOL_SCHEMAS[2])
    mcp_server.register_tool("update_task", update_task, TOOL_SCHEMAS[3])
    mcp_server.register_tool("delete_task", delete_task, TOOL_SCHEMAS[4])

    logger.info("✅ MCP tools registered (5 tools)")
