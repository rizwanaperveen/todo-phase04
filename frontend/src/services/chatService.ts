/**
 * Chat Service - API client for chatbot interactions
 *
 * Handles communication with the backend chat API including:
 * - Sending messages
 * - Managing conversations
 * - Error handling and retries
 */

const API_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000';
const MAX_RETRIES = 3;
const RETRY_DELAY = 1000; // 1 second

export interface ChatMessage {
  role: 'user' | 'assistant';
  content: string;
  timestamp?: string;
}

export interface ChatRequest {
  message: string;
  conversation_id?: string;
}

export interface ChatResponse {
  conversation_id: string;
  response: string;
  tool_calls?: Array<{
    tool_name: string;
    parameters: Record<string, any>;
    result: any;
  }>;
}

/**
 * Send a chat message to the backend
 *
 * @param userId - User ID for authentication
 * @param message - User's message
 * @param conversationId - Optional conversation ID for continuing a conversation
 * @returns Chat response with assistant's reply
 * @throws ChatError on failure
 */
export async function sendChatMessage(
  userId: string,
  message: string,
  conversationId?: string
): Promise<ChatResponse> {
  const request: ChatRequest = {
    message,
    ...(conversationId && { conversation_id: conversationId })
  };

  let lastError: Error | null = null;

  // Retry logic
  for (let attempt = 1; attempt <= MAX_RETRIES; attempt++) {
    try {
      const response = await fetch(`${API_URL}/api/${userId}/chat`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(request),
      });

      if (!response.ok) {
        const errorData = await response.json().catch(() => ({}));
        throw new ChatError(
          errorData.detail || `Request failed with status ${response.status}`,
          response.status.toString(),
          errorData
        );
      }

      const data: ChatResponse = await response.json();
      return data;

    } catch (error) {
      lastError = error as Error;

      // Don't retry on client errors (4xx)
      if (error instanceof ChatError && error.code?.startsWith('4')) {
        throw error;
      }

      // Wait before retrying (except on last attempt)
      if (attempt < MAX_RETRIES) {
        await sleep(RETRY_DELAY * attempt);
      }
    }
  }

  // All retries failed
  throw new ChatError(
    lastError?.message || 'Failed to send message after multiple attempts',
    'RETRY_EXHAUSTED',
    { attempts: MAX_RETRIES, lastError }
  );
}

/**
 * Custom error class for chat-related errors
 */
class ChatError extends Error {
  code?: string;
  details?: any;

  constructor(message: string, code?: string, details?: any) {
    super(message);
    this.name = 'ChatError';
    this.code = code;
    this.details = details;
  }
}

/**
 * Sleep utility for retry delays
 */
function sleep(ms: number): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, ms));
}

/**
 * Get user-friendly error message
 *
 * @param error - Error object
 * @returns User-friendly error message
 */
export function getErrorMessage(error: unknown): string {
  if (error instanceof ChatError) {
    return error.message;
  }

  if (error instanceof Error) {
    return error.message;
  }

  return 'An unexpected error occurred. Please try again.';
}
