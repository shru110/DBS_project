import bcrypt

# --- These are the simple passwords you will use to log in ---
passwords_to_create = {
    1: 'alex123',
    2: 'ben123',
    3: 'carly123',
    4: 'david123',
    5: 'eva123'
}

print("--- COPY AND PASTE THE SQL COMMANDS BELOW ---")

for user_id, plain_password in passwords_to_create.items():
    
    # 1. Encode the password to bytes
    password_bytes = plain_password.encode('utf-8')
    
    # 2. Generate the hash
    hash_bytes = bcrypt.hashpw(password_bytes, bcrypt.gensalt())
    
    # 3. Decode the hash back to a string for SQL
    hash_string = hash_bytes.decode('utf-8')
    
    # 4. Print the final SQL command
    print(f"UPDATE user SET password_hash = '{hash_string}' WHERE user_id = {user_id};")

print("--- END OF COMMANDS ---")