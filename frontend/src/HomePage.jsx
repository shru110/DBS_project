// src/components/HomePage.jsx
import React from 'react';
import { Link } from 'react-router-dom';

function HomePage() {
  return (
    <div>
      <h1>Welcome to the Portfolio Project</h1>
      <p>Please <Link to="/login">Log In</Link> or <Link to="/signup">Sign Up</Link>.</p>
    </div>
  );
}
export default HomePage;