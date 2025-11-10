# --- 1. IMPORTS (All at the top) ---
from flask import Flask, request, jsonify
from flask_bcrypt import Bcrypt
# Import the new functions 'jwt_required' and 'get_jwt_identity'
from flask_jwt_extended import create_access_token, JWTManager, jwt_required, get_jwt_identity
import mysql.connector
import os 
from flask_cors import CORS # Import CORS

# --- 2. FLASK APP SETUP (ONLY ONCE) ---
app = Flask(__name__)

# --- 3. CONFIGURATIONS ---

# Enable CORS for all routes (fixes your error)
CORS(app) 

# Setup JWT (the "passport" system)
app.config['JWT_SECRET_KEY'] = 'a-super-secret-key-you-must-change' 
jwt = JWTManager(app)

# Setup Bcrypt (the password hasher)
bcrypt = Bcrypt(app)

# --- 4. DATABASE CONNECTION CONFIGURATION ---
DB_HOST = 'localhost'
DB_USER = 'root'
DB_PASSWORD = 'Shru#110' # This is your password
DB_NAME = 'portfolio'

# --- 5. HELPER FUNCTION ---
def get_db_connection():
    """Connects to the MySQL database."""
    conn = mysql.connector.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASSWORD,
        database=DB_NAME
    )
    return conn

# --- 6. API ROUTES ---

@app.route('/login', methods=['POST'])
def login():
    # 1. Get the email and password from the React app
    data = request.get_json()
    email = data.get('email')
    password = data.get('password')

    if not email or not password:
        return jsonify({"error": "Email and password are required"}), 400

    conn = None
    cursor = None
    
    try:
        # 2. Find the user in the database by their email
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True) 

        cursor.execute("SELECT * FROM user WHERE email = %s", (email,))
        user = cursor.fetchone()

        # 3. If user doesn't exist or password doesn't match
        if not user or not bcrypt.check_password_hash(user['password_hash'], password):
            return jsonify({"error": "Invalid credentials"}), 401 # 401 = Unauthorized

        # 4. Success! Create the "passport" (JWT token)
        access_token = create_access_token(identity=user['user_id'])

        # 5. Send the passport and user info back to the React app
        return jsonify(
            access_token=access_token,
            user={
                'id': user['user_id'],
                'first_name': user['first_name'],
                'email': user['email'],
                'role': user['role']
            }
        ), 200

    except mysql.connector.Error as err:
        print(f"Database Error: {err}")
        return jsonify({"error": "An internal error occurred"}), 500
    finally:
        # 6. Always close the cursor and connection
        if cursor:
            cursor.close()
        if conn:
            conn.close()

@app.route('/signup', methods=['POST'])
def signup():
    # 1. Get the data from the React signup form
    data = request.get_json()
    first_name = data.get('first_name')
    last_name = data.get('last_name')
    email = data.get('email')
    password = data.get('password')
    role = data.get('role', 'Developer') # Default role

    if not email or not password or not first_name:
        return jsonify({"error": "First name, email, and password are required"}), 400

    conn = None
    cursor = None

    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        # 2. Check if the user (email) already exists
        cursor.execute("SELECT * FROM user WHERE email = %s", (email,))
        existing_user = cursor.fetchone()

        if existing_user:
            return jsonify({"error": "Email already exists"}), 409 # 409 = Conflict

        # 3. If user is new, hash their password
        hashed_password = bcrypt.generate_password_hash(password).decode('utf-8')

        # 4. Insert the new user into the database
        cursor.execute(
            """
            INSERT INTO user (first_name, last_name, email, password_hash, role)
            VALUES (%s, %s, %s, %s, %s)
            """,
            (first_name, last_name, email, hashed_password, role)
        )
        
        # 5. Commit the changes to the database
        conn.commit()
        
        # Get the new user's ID
        new_user_id = cursor.lastrowid

        # 6. Success! Log them in immediately by creating a token
        access_token = create_access_token(identity=new_user_id)
        
        return jsonify(
            access_token=access_token,
            user={
                'id': new_user_id,
                'first_name': first_name,
                'email': email,
                'role': role
            }
        ), 201 # 201 = Created

    except mysql.connector.Error as err:
        print(f"Database Error: {err}")
        return jsonify({"error": "An internal error occurred"}), 500
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()

# --- NEW PROTECTED ROUTE ---
@app.route('/projects', methods=['GET'])
@jwt_required()  # This decorator protects the route
def get_projects():
    # We can get the user's ID from their "passport" (token)
    current_user_id = get_jwt_identity()
    
    conn = None
    cursor = None
    
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        
        # This is Q1 from your original SQL, finding projects by client
        cursor.execute("""
            SELECT 
                p.title, 
                p.description, 
                p.status,
                c.client_name 
            FROM project p
            JOIN client c ON p.client_id = c.client_id
        """)
        projects = cursor.fetchall()
        
        return jsonify(projects), 200

    except mysql.connector.Error as err:
        print(f"Database Error: {err}")
        return jsonify({"error": "An internal error occurred"}), 500
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()

# --- 7. RUN THE APP ---
if __name__ == '__main__':
    app.run(debug=True)