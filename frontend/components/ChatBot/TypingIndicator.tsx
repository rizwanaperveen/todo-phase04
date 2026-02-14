"use client";

import React from 'react';

/**
 * TypingIndicator component - Animated typing indicator
 *
 * Displays three animated dots to indicate the assistant is typing.
 */
export default function TypingIndicator() {
  return (
    <div className="flex items-center space-x-2 p-3 bg-gray-100 rounded-lg w-fit">
      <div className="flex space-x-1">
        <div
          className="w-2 h-2 bg-gray-500 rounded-full animate-bounce"
          style={{ animationDelay: '0ms' }}
        />
        <div
          className="w-2 h-2 bg-gray-500 rounded-full animate-bounce"
          style={{ animationDelay: '150ms' }}
        />
        <div
          className="w-2 h-2 bg-gray-500 rounded-full animate-bounce"
          style={{ animationDelay: '300ms' }}
        />
      </div>
    </div>
  );
}
