import React, { useState } from 'react';
import axios from 'axios';
import { useNavigate, Link } from 'react-router-dom';
//import './AuthForm.css'; // Optional: for styling
import './SignUp.css';


function SignUp() {
    // State for form inputs
    const [firstName, setFirstName] = useState('');
    const [lastName, setLastName] = useState('');
    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');
    
    // Set 'Guest' as the default, most restrictive role
    const [role, setRole] = useState('Guest'); 

    // State for error messages from the server
    const [error, setError] = useState('');
    
    // Hook to redirect the user after signup
    const navigate = useNavigate();

    /**
     * Handles the form submission event.
     */
    const handleSubmit = async (e) => {
        e.preventDefault(); // Prevent default form refresh
        setError(''); // Clear any previous errors

        try {
            // 1. Send the POST request to your Flask backend
            const response = await axios.post('http://127.0.0.1:5000/signup', {
                first_name: firstName,
                last_name: lastName,
                email: email,
                password: password,
                role: role // Send the selected role
            });

            // 2. If successful, get the token and user data from the response
            const { access_token, user } = response.data;

            // 3. Save the token and user info in the browser's local storage
            localStorage.setItem('token', access_token);
            localStorage.setItem('user', JSON.stringify(user));

            // 4. Redirect the user to the main portfolio page (or a dashboard)
            navigate('/portfolio'); 
            
        } catch (err) {
            // 5. If there's an error, display it
            if (err.response && err.response.data && err.response.data.error) {
                setError(err.response.data.error);
            } else {
                setError('An unknown error occurred. Please try again.');
            }
        }
    };

    return (
  <div className="auth-page">
    <div className="left-panel">
      <form className="auth-form" onSubmit={handleSubmit}>
        <h2>Create Your Account</h2>

        {error && <p className="auth-error">{error}</p>}

        <div className="form-group">
          <label htmlFor="firstName">First Name</label>
          <input
            id="firstName"
            type="text"
            value={firstName}
            onChange={(e) => setFirstName(e.target.value)}
            required
          />
        </div>

        <div className="form-group">
          <label htmlFor="lastName">Last Name</label>
          <input
            id="lastName"
            type="text"
            value={lastName}
            onChange={(e) => setLastName(e.target.value)}
          />
        </div>

        <div className="form-group">
          <label htmlFor="email">Email</label>
          <input
            id="email"
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
          />
        </div>

        <div className="form-group">
          <label htmlFor="role">Select Your Role</label>
          <select
            id="role"
            value={role}
            onChange={(e) => setRole(e.target.value)}
          >
            <optgroup label="Makers">
              <option value="Frontend Developer">Frontend Developer</option>
              <option value="Backend Developer">Backend Developer</option>
              <option value="UI/UX Designer">UI/UX Designer</option>
              <option value="Graphic Designer">Graphic Designer</option>
              <option value="Content Writer">Content Writer</option>
              <option value="Videographer/Animator">Videographer/Animator</option>
            </optgroup>

            <optgroup label="Management">
              <option value="Administrator">Administrator</option>
              <option value="Project Manager">Project Manager</option>
              <option value="Team Lead">Team Lead</option>
              <option value="Art Director">Art Director</option>
              <option value="Product Owner">Product Owner</option>
            </optgroup>

            <optgroup label="Reviewers & Stakeholders">
              <option value="Client">Client</option>
              <option value="QA Tester">QA Tester</option>
              <option value="Stakeholder">Stakeholder</option>
              <option value="Guest">Guest</option>
              <option value="Intern">Intern</option>
            </optgroup>
          </select>
        </div>

        <div className="form-group">
          <label htmlFor="password">Password</label>
          <input
            id="password"
            type="password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            minLength="6"
            required
          />
        </div>

        <button type="submit" className="auth-button">Sign Up</button>

        <div className="auth-switch">
          <p>Already have an account? <Link to="/login">Log In</Link></p>
        </div>
      </form>
    </div>

    <div className="right-panel">
      <div className="overlay">
        <h1>Welcome to the Creative Hub 🚀</h1>
        <p>Collaborate. Design. Build. Showcase your talent with us.</p>
      </div>
    </div>
  </div>
);

}

export default SignUp;