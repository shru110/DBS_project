import React from 'react';
import { BrowserRouter, Routes, Route } from 'react-router-dom';

// Your existing page imports
import SignUp from './SignUp.jsx';
import Login from './Login.jsx';
import HomePage from './HomePage.jsx'; 

// 1. Import the new components we created
import PortfolioPage from './PortfolioPage.jsx';
import ProtectedRoute from './ProtectedRoute.jsx';

// You also have a Dashboard.jsx, so you can import it
// import Dashboard from './Dashboard.jsx';

function App() {
  return (
    <BrowserRouter>
      <Routes>
        {/* --- PUBLIC ROUTES --- */}
        {/* Anyone can see these pages */}
        <Route path="/" element={<HomePage />} /> 
        <Route path="/signup" element={<SignUp />} />
        <Route path="/login" element={<Login />} />
        
        {/* --- PROTECTED ROUTES --- */}
        {/* Only logged-in users can see this page */}
        <Route 
          path="/portfolio" 
          element={
            <ProtectedRoute>
              <PortfolioPage />
            </ProtectedRoute>
          } 
        />
        
        {/* You can add your dashboard route the same way
        <Route 
          path="/dashboard" 
          element={
            <ProtectedRoute>
              <Dashboard />
            </ProtectedRoute>
          } 
        /> 
        */}
      </Routes>
    </BrowserRouter>
  );
}

export default App;