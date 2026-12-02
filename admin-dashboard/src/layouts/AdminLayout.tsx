import React, { useEffect, useState } from 'react';
import { Outlet, Navigate } from 'react-router-dom';
import { AdminSidebar } from '../components/AdminSidebar';
import { AdminHeader } from '../components/AdminHeader';
import { adminApi } from '../services/adminApi';

export const AdminLayout: React.FC = () => {
  const [checking, setChecking] = useState(true);
  const [authorized, setAuthorized] = useState(false);

  useEffect(() => {
    let active = true;
    adminApi
      .verifyAdminSession()
      .then((user) => {
        if (active) {
          setAuthorized(Boolean(user));
          setChecking(false);
        }
      })
      .catch(() => {
        if (active) {
          setAuthorized(false);
          setChecking(false);
        }
      });
    return () => {
      active = false;
    };
  }, []);

  if (checking) {
    return (
      <div className="min-h-screen bg-slate-950 flex items-center justify-center text-slate-400 text-sm">
        Verifying Platform Administrator clearance...
      </div>
    );
  }

  if (!authorized) {
    return <Navigate to="/login" replace />;
  }

  return (
    <div className="min-h-screen bg-slate-950 flex">
      <AdminSidebar />
      <div className="flex-1 ml-64 flex flex-col min-h-screen">
        <AdminHeader />
        <main className="flex-1 p-8">
          <Outlet />
        </main>
      </div>
    </div>
  );
};
