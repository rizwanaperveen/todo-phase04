'use client';

import React, { createContext, useContext, ReactNode } from 'react';
import useTodos from '@/hooks/useTodos';

interface Todo {
  id: string;
  title: string;
  description?: string;
  completed: boolean;
  created_at: string;
  updated_at: string;
  user_id: string;
}

interface TodoContextType {
  todos: Todo[];
  loading: boolean;
  error: string | null;
  fetchTodos: () => Promise<void>;
  createTodo: (title: string) => Promise<any>;
  updateTodo: (id: string, updates: Partial<Todo>) => Promise<any>;
  deleteTodo: (id: string) => Promise<any>;
}

const TodoContext = createContext<TodoContextType | undefined>(undefined);

export function TodoProvider({ children }: { children: ReactNode }) {
  const todoHook = useTodos();

  return (
    <TodoContext.Provider value={todoHook}>
      {children}
    </TodoContext.Provider>
  );
}

export function useTodoContext() {
  const context = useContext(TodoContext);
  if (context === undefined) {
    throw new Error('useTodoContext must be used within a TodoProvider');
  }
  return context;
}
