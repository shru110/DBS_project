import axios from 'axios';

// Create a new 'instance' of axios
const api = axios.create({
  baseURL: 'http://127.0.0.1:5000', // Your backend URL
});

// This interceptor automatically adds the token to every request
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('token');
    if (token) {
      // This line adds the "Bearer " prefix
      config.headers['Authorization'] = `Bearer ${token}`;
    }

    // --- ADD THIS LINE FOR DEBUGGING ---
    console.log('Sending request with headers:', config.headers);
    // --- END OF DEBUGGING LINE ---

    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);

export default api;