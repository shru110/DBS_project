import React, { useState, useEffect } from 'react';
import { MOCK_PROJECTS } from './mockData.js'; // <-- Import the fake data

// 'user' will be the logged-in user object from App.jsx
function Dashboard({ user }) {
  const [projects, setProjects] = useState([]);
  const [loading, setLoading] = useState(true);

  // 1. "Fetch" the user's projects from the mock data
  useEffect(() => {
    setLoading(true);
    // Filter all projects to find ones that match the user's ID
    const userProjects = MOCK_PROJECTS.filter(
      project => project.user_id === user.user_id
    );
    
    setProjects(userProjects);
    setLoading(false);
  }, [user]); // This effect re-runs if the user changes

  return (
    <div className="dashboard-container">
      <h2>Welcome, {user.first_name}!</h2>
      <p>Here are your projects:</p>
      <div className="project-list">
        {loading ? (
          <p>Loading projects...</p>
        ) : (
          projects.map(project => (
            // This is your "rectangular box"
            <div key={project.project_id} className="project-card">
              <h3>{project.title}</h3>
              <p>{project.description}</p>
              <strong>Status: {project.status === 1 ? 'Completed' : 'In Progress'}</strong>
            </div>
          ))
        )}
      </div>
    </div>
  );
}

export default Dashboard;