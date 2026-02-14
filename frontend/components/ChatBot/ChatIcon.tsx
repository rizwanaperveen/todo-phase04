"use client";

import React from 'react';

interface ChatIconProps {
  onClick: () => void;
  isOpen: boolean;
}

/**
 * ChatIcon component - Fixed bottom-right chat button
 *
 * Displays a floating action button in the bottom-right corner
 * that opens/closes the chat drawer.
 */
export default function ChatIcon({ onClick, isOpen }: ChatIconProps) {
  return (
    <button
      onClick={onClick}
      className={`
        fixed bottom-6 right-6 z-50
        w-14 h-14 rounded-full
        bg-blue-600 hover:bg-blue-700
        text-white shadow-lg
        flex items-center justify-center
        transition-all duration-300
        ${isOpen ? 'scale-0' : 'scale-100'}
      `}
      aria-label="Open chat"
    >
      <svg
        xmlns="http://www.w3.org/2000/svg"
        className="h-6 w-6"
        fill="none"
        viewBox="0 0 24 24"
        stroke="currentColor"
      >
        <path
          strokeLinecap="round"
          strokeLinejoin="round"
          strokeWidth={2}
          d="M8 10h.01M12 10h.01M16 10h.01M9 16H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-5l-5 5v-5z"
        />
      </svg>
    </button>
  );
}
