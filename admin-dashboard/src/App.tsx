import React from 'react';
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { AdminLayout } from './layouts/AdminLayout';
import { AdminLoginPage } from './pages/AdminLoginPage';
import { AdminOverviewPage } from './pages/AdminOverviewPage';
import { OrganizationsPage } from './pages/OrganizationsPage';
import { VerificationPage } from './pages/VerificationPage';
import { UsersPage } from './pages/UsersPage';
import { PlatformAnalyticsPage } from './pages/PlatformAnalyticsPage';
import { AuditLogsPage } from './pages/AuditLogsPage';
import { PlatformSettingsPage } from './pages/PlatformSettingsPage';

const queryClient = new QueryClient();

export const App: React.FC = () => {
  return (
    <QueryClientProvider client={queryClient}>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<AdminLoginPage />} />
          <Route path="/" element={<AdminLayout />}>
            <Route index element={<AdminOverviewPage />} />
            <Route path="organizations" element={<OrganizationsPage />} />
            <Route path="verifications" element={<VerificationPage />} />
            <Route path="users" element={<UsersPage />} />
            <Route path="analytics" element={<PlatformAnalyticsPage />} />
            <Route path="audit-logs" element={<AuditLogsPage />} />
            <Route path="settings" element={<PlatformSettingsPage />} />
          </Route>
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </BrowserRouter>
    </QueryClientProvider>
  );
};
export default App;
