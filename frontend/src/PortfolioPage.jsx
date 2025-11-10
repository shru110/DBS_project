import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import api from './api'; // Import your api helper

// --- ADD THIS LINE TO IMPORT THE CSS ---
import './PortfolioPage.css'; 

function PortfolioPage() {
    const [projects, setProjects] = useState([]);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState('');
    const navigate = useNavigate();

    // Get the user's name from local storage to say "Welcome"
    const user = JSON.parse(localStorage.getItem('user'));

    // This runs once when the page loads
    useEffect(() => {
        const fetchProjects = async () => {
            try {
                // Use the 'api' helper. It will automatically add the token.
                const response = await api.get('/projects');
                setProjects(response.data);
            } catch (err) {
                // If the token is invalid or expired, the server sends a 401/422 error
                setError('Failed to fetch projects. You may be logged out.');
                console.error(err);
            } finally {
                setLoading(false);
            }
        };

        fetchProjects();
    }, []); // The empty array means this runs only once

    const handleLogout = () => {
        // 1. Clear the user's "passport"
        localStorage.removeItem('token');
        localStorage.removeItem('user');
        
        // 2. Redirect to the login page
        navigate('/login');
    };

    if (loading) {
        return <div>Loading projects...</div>;
    }

    if (error) {
        return <div style={{ color: 'red' }}>{error}</div>;
    }

    return (
        <div className="portfolio-container">
            <header className="portfolio-header">
                <h2>Welcome, {user ? user.first_name : 'User'}!</h2>
                <button onClick={handleLogout} className="logout-button">
                    Logout
                </button>
            </header>

            <h1>My Projects</h1>
            <div className="project-list">
                {projects.map((project, index) => (
                    <div className="project-card" key={index}>
                        <h3>{project.title}</h3>
                        <p><strong>Client:</strong> {project.client_name}</p>
                        <p><strong>Status:</strong> {project.status === 1 ? 'Completed' : 'In Progress'}</p>
                        <p>{project.description}</p>
                    </div>
                ))}
            </div>
        </div>
    );
}

export default PortfolioPage;