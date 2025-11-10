import React, { useState } from 'react';
import axios from 'axios';
import { useNavigate, Link } from 'react-router-dom';
//import './AuthForm.css'; // Reusing the same stylesheet

function Login() {
    // State for form inputs
    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');
    
    // State for error messages
    const [error, setError] = useState('');
    
    // Hook to redirect the user
    const navigate = useNavigate();

    /**
     * Handles the form submission event.
     */
    const handleSubmit = async (e) => {
        e.preventDefault(); // Prevent default form refresh
        setError(''); // Clear any previous errors

        try {
            // 1. Send the POST request to your Flask /login endpoint
            const response = await axios.post('http://127.0.0.1:5000/login', {
                email: email,
                password: password
            });

            // 2. If successful, get the token and user data
            const { access_token, user } = response.data;

            // 3. Save the token and user info in local storage
            localStorage.setItem('token', access_token);
            localStorage.setItem('user', JSON.stringify(user));

            // 4. Redirect to the main portfolio page
            navigate('/portfolio'); 
            
        } catch (err) {
            // 5. If there's an error, display it
            if (err.response && err.response.data && err.response.data.error) {
                // This will show "Invalid credentials" from your Flask server
                setError(err.response.data.error);
            } else {
                setError('An unknown error occurred. Please try again.');
            }
        }
    };

    return (
        <div className="auth-container">
            <form className="auth-form" onSubmit={handleSubmit}>
                <h2>Welcome Back!</h2>
                
                {/* Display the error message if it exists */}
                {error && <p className="auth-error">{error}</p>}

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
                    <label htmlFor="password">Password</label>
                    <input
                        id="password"
                        type="password"
                        value={password}
                        onChange={(e) => setPassword(e.target.value)}
                        required
                    />
                </div>

                <button type="submit" className="auth-button">Log In</button>
                
                <div className="auth-switch">
                    <p>Don't have an account? <Link to="/signup">Sign Up</Link></p>
                </div>
            </form>
        </div>
    );
}

export default Login;