import { useState } from 'react';
import { AuthProvider, useAuth } from './contexts/AuthContext';

import Navbar from './components/public/Navbar';
import HomePage from './components/public/HomePage';
import BranchesPage from './components/public/BranchesPage';
import ContactPage from './components/public/ContactPage';
import GamePage from './components/public/GamePage';
import LoginPage from './components/employee/LoginPage';
import EmployeeNavbar from './components/employee/EmployeeNavbar';


function AppContent() {
  const { user, employee, loading } = useAuth();
  const [currentPage, setCurrentPage] = useState('home');

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gray-100">
        <div className="text-xl text-gray-700">Cargando...</div>
      </div>
    );
  }

  if (currentPage === 'login' && !user) {
    return <LoginPage onNavigate={setCurrentPage} />;
  }

  if (user && employee) {
    const getEmployeePage = () => {
      if (employee.role === 'admin' || employee.role === 'manager') {
        switch (currentPage) {
          case 'inventory':
            return <InventoryPage />;
          case 'routes':
            return <RoutesPage />;
          case 'sales':
            return <SalesPage />;
          default:
            return <InventoryPage />;
        }
      } else if (employee.role === 'cashier') {
        switch (currentPage) {
          case 'pos':
            return <POSPage />;
          case 'sales':
            return <SalesPage />;
          default:
            return <POSPage />;
        }
      } else if (employee.role === 'delivery') {
        return <RoutesPage />;
      }
      return <InventoryPage />;
    };

    return (
      <div>
        <EmployeeNavbar onNavigate={setCurrentPage} currentPage={currentPage} />
        {getEmployeePage()}
      </div>
    );
  }

  const renderPublicPage = () => {
    switch (currentPage) {
      case 'home':
        return <HomePage />;
      case 'branches':
        return <BranchesPage />;
      case 'contact':
        return <ContactPage />;
      case 'game':
        return <GamePage />;
      case 'login':
        return <LoginPage />;
      default:
        return <HomePage />;
    }
  };

  return (
    <div>
      <Navbar onNavigate={setCurrentPage} currentPage={currentPage} />
      {renderPublicPage()}
    </div>
  );
}

function App() {
  return (
    <AuthProvider>
      <AppContent />
    </AuthProvider>
  );
}

export default App;
