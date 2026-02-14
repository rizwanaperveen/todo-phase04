'use client';

import React from 'react';
import Navbar from '@/components/Navbar';
import ChatBot from '@/components/ChatBot/ChatBot';
import { TodoProvider } from '@/contexts/TodoContext';
import useAuth from '@/hooks/useAuth';

const DashboardLayout = ({ children }: { children: React.ReactNode }) => {
  const { user } = useAuth();

  return (
    <TodoProvider>
      <div className="min-h-screen bg-gray-50">
        <Navbar />
        <main className="py-6">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 md:px-8">
            {children}
          </div>
        </main>

        {/* AI Chatbot - Fixed position, available throughout dashboard */}
        {user?.id && <ChatBot userId={user.id} />}
      </div>
    </TodoProvider>
  );
};

export default DashboardLayout;