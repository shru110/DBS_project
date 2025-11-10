create database portfolio;
use portfolio;
-- ==========================================
-- 1. PARENT TABLES (Must be created first)
-- ==========================================
CREATE TABLE user (
    user_id INT PRIMARY KEY,
    first_name VARCHAR(45) NOT NULL,
    last_name VARCHAR(45),
    email VARCHAR(255) NOT NULL UNIQUE,
    role VARCHAR(45) 
);
ALTER TABLE user
ADD COLUMN password_hash VARCHAR(255) NOT NULL;
ALTER TABLE user
MODIFY COLUMN user_id INT AUTO_INCREMENT;

CREATE TABLE tag (
    tag_id INT PRIMARY KEY,
    tag_name VARCHAR(45) NOT NULL UNIQUE
);

CREATE TABLE skill (
    skill_id INT PRIMARY KEY,
    skill_name VARCHAR(45) NOT NULL UNIQUE
);

CREATE TABLE client (
    client_id INT PRIMARY KEY,
    client_name VARCHAR(100) NOT NULL UNIQUE,
    industry VARCHAR(50),
    contact_email VARCHAR(100)
);

-- ==========================================
-- 2. CORE ENTITY (PROJECT, references CLIENT)
-- ==========================================
CREATE TABLE project (
    project_id INT PRIMARY KEY,
    title VARCHAR(45) NOT NULL,
    status TINYINT, -- 1=Completed, 0=In Progress
    description LONGTEXT,
    start_date DATE,
    completion_date DATE,
    client_id INT,
    total_hours_spent DECIMAL(6, 2),
    FOREIGN KEY (client_id) REFERENCES client(client_id)
);

-- ==========================================
-- 3. CHILD & JUNCTION TABLES (References PROJECT/USER/TAG/SKILL)
-- ==========================================
ALTER TABLE feedback DROP FOREIGN KEY feedback_ibfk_2;

ALTER TABLE project_user DROP FOREIGN KEY project_user_ibfk_2;

ALTER TABLE time_log DROP FOREIGN KEY time_log_ibfk_2;

ALTER TABLE feedback 
ADD CONSTRAINT feedback_fk_user 
FOREIGN KEY (user_id) REFERENCES user(user_id);

ALTER TABLE project_user 
ADD CONSTRAINT project_user_fk_user 
FOREIGN KEY (user_id) REFERENCES user(user_id);

ALTER TABLE time_log 
ADD CONSTRAINT time_log_fk_user 
FOREIGN KEY (user_id) REFERENCES user(user_id);
CREATE TABLE feedback (
    feedback_id INT PRIMARY KEY,
    project_id INT NOT NULL,
    user_id INT NOT NULL,
    rating INT,
    coment VARCHAR(255),
    date DATE,
    FOREIGN KEY (project_id) REFERENCES project(project_id),
    FOREIGN KEY (user_id) REFERENCES user(user_id)
);

CREATE TABLE asset (
    asset_id INT PRIMARY KEY,
    project_id INT NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_type VARCHAR(45),
    file_size_KB INT,
    storage_location VARCHAR(255),
    date_uploaded DATE,
    FOREIGN KEY (project_id) REFERENCES project(project_id)
);

CREATE TABLE project_user (
    project_id INT NOT NULL,
    user_id INT NOT NULL,
    PRIMARY KEY (project_id, user_id),
    FOREIGN KEY (project_id) REFERENCES project(project_id),
    FOREIGN KEY (user_id) REFERENCES user(user_id)
);

CREATE TABLE project_tag (
    project_id INT NOT NULL,
    tag_id INT NOT NULL,
    PRIMARY KEY (project_id, tag_id),
    FOREIGN KEY (project_id) REFERENCES project(project_id),
    FOREIGN KEY (tag_id) REFERENCES tag(tag_id)
);

CREATE TABLE project_skill (
    project_id INT NOT NULL,
    skill_id INT NOT NULL,
    skill_proficiency_rating INT,
    PRIMARY KEY (project_id, skill_id),
    FOREIGN KEY (project_id) REFERENCES project(project_id),
    FOREIGN KEY (skill_id) REFERENCES skill(skill_id)
);

CREATE TABLE time_log (
    log_id INT PRIMARY KEY,
    project_id INT NOT NULL,
    user_id INT NOT NULL,
    log_date DATE NOT NULL,
    hours_worked DECIMAL(4, 2) NOT NULL,
    FOREIGN KEY (project_id) REFERENCES project(project_id),
    FOREIGN KEY (user_id) REFERENCES user(user_id)
);

-- ==========================================
-- DML: DATA INSERTION (Must follow DDL sequence)
-- ==========================================

-- 1. Insert USERS
INSERT INTO user (user_id, first_name, last_name, email, role) VALUES
(1, 'Alex', 'Chen', 'alex.c@portfolio.com', 'Lead Designer'),
(2, 'Ben', 'Smith', 'ben.s@portfolio.com', 'Developer'),
(3, 'Carly', 'Diaz', 'carly.d@portfolio.com', 'Data Analyst'),
(4, 'David', 'Lee', 'david.l@portfolio.com', 'Project Manager'),
(5, 'Eva', 'Gomez', 'eva.g@portfolio.com', 'Intern');
UPDATE user SET password_hash = '$2b$12$ni5IxwRkyPBz15KN09ul0.YNWkmILKkFxlqx8PZAlrH4Wbj4qKmvC' WHERE user_id = 1;
UPDATE user SET password_hash = '$2b$12$gwN09jXfr1JkC0iJ0B9dTetJmyyIR.GRm2/OhltFykbsk5n6Xg6te' WHERE user_id = 2;
UPDATE user SET password_hash = '$2b$12$Mf4nFkgKJ2S/fbIC1Ox7D.22FKIkNxDEaj/GPl0F/Sk7wwirQTVim' WHERE user_id = 3;
UPDATE user SET password_hash = '$2b$12$bNJXGFX7.js9G08.D/hbKuuG3LnOA.U6K8fecSPxz2DGo2Wkzh9vi' WHERE user_id = 4;
UPDATE user SET password_hash = '$2b$12$OaovYg3Vl0phq6DmOrE5V.Zdue3wN3rOEgRt3qZMwQ3kjTzziyBxO' WHERE user_id = 5;

-- 2. Insert TAGS
INSERT INTO tag (tag_id, tag_name) VALUES
(1, 'UI/UX'), (2, 'Frontend'), (3, 'Data Analysis'), (4, 'Python'), 
(5, 'Branding'), (6, '3D'), (7, 'Writing'), (8, 'Completed');

-- 3. Insert SKILLS
INSERT INTO skill (skill_id, skill_name) VALUES
(10, 'Figma'), (11, 'SQL'), (12, 'React'), (13, 'Python'), (14, 'Photoshop'), 
(15, 'Blender'), (16, 'Content Strategy');

-- 4. Insert CLIENTS
INSERT INTO client (client_id, client_name, industry, contact_email) VALUES
(10, 'Alpha Marketing Solutions', 'E-commerce', 'contact@alpha.com'),
(11, 'Global FinTech Corp', 'Finance', 'info@globalft.com'),
(12, 'Local NGO Foundation', 'Non-Profit', 'help@localngo.org'),
(13, 'Internal Development Team', 'Internal', 'devs@portfolio.com'),
(14, 'Design Studio X', 'Design', 'studiox@design.net');

-- 5. Insert PROJECTS (References CLIENT)
INSERT INTO project (project_id, title, status, description, start_date, completion_date, client_id, total_hours_spent) VALUES
(101, 'E-commerce Redesign', 1, 'Full front-end and backend overhaul for an online store.', '2024-01-10', '2024-03-15', 10, 17.5),
(102, 'Data Visualization Dashboard', 1, 'Interactive dashboard to analyze sales trends.', '2024-02-01', '2024-04-20', 11, 13.5),
(103, 'Mobile App Prototype', 0, 'Design and functional prototype for a new social media app.', '2024-03-05', NULL, 14, NULL),
(104, 'Brand Identity Guide', 1, 'Complete logo, typography, and color palette creation.', '2023-11-20', '2024-01-05', 10, 40.0),
(105, 'Internal Script Automation', 1, 'Python script to automate daily data exports.', '2024-04-10', '2024-05-10', 13, 5.0),
(106, '3D Modeling Assets', 0, 'Created various low-poly models for a game environment.', '2024-05-01', NULL, 14, 25.0),
(107, 'Blog Content Strategy', 1, 'Developed a 6-month content calendar and style guide.', '2023-10-01', '2023-12-30', 12, 12.0);

-- 6. Insert ASSETS
INSERT INTO asset (asset_id, project_id, file_name, file_type, file_size_KB, storage_location, date_uploaded) VALUES
(501, 101, 'checkout_flow.png', 'PNG', 450, '/assets/101/', '2024-03-01'), (502, 101, 'styles.css', 'CSS', 80, '/assets/101/', '2024-03-01'),
(503, 102, 'sales_viz.py', 'PY', 120, '/code/102/', '2024-04-15'), (504, 104, 'final_logo.svg', 'SVG', 50, '/branding/104/', '2023-12-25'),
(505, 103, 'onboarding_screen.fig', 'FIG', 700, '/design/103/', '2024-04-01'), (506, 105, 'automation_script.py', 'PY', 300, '/code/105/', '2024-05-05'),
(507, 105, 'read_me.txt', 'TXT', 10, '/code/105/', '2024-05-05'), (508, 106, 'tree_model.blend', 'BLEND', 1500, '/3d/106/', '2024-05-15');

-- 7. Insert FEEDBACK
INSERT INTO feedback (feedback_id, project_id, user_id, rating, coment, date) VALUES
(801, 101, 4, 5, 'Excellent user flow and design!', '2024-03-20'), (802, 101, 3, 4, 'A few minor backend issues observed.', '2024-03-22'),
(803, 104, 2, 5, 'Best branding work of the year.', '2024-01-10'), (804, 105, 1, 3, 'Script works, but could be cleaner.', '2024-05-15'),
(805, 107, 5, 4, 'Solid strategy, well researched.', '2024-01-01');

-- 8. Insert PROJECT_USER
INSERT INTO project_user (project_id, user_id) VALUES
(101, 1), (101, 2), (102, 3), (102, 2), (103, 1), 
(103, 5), (104, 4), (105, 2), (105, 3), (107, 4);

-- 9. Insert PROJECT_TAG
INSERT INTO project_tag (project_id, tag_id) VALUES
(101, 1), (101, 2), (101, 8), (102, 3), (102, 8),
(103, 1), (104, 5), (104, 8), (105, 4), (105, 8),
(106, 6), (107, 7), (107, 8);

-- 10. Insert PROJECT_SKILL
INSERT INTO project_skill (project_id, skill_id, skill_proficiency_rating) VALUES
(101, 10, 5), (101, 12, 4), (101, 11, 3), (102, 11, 5), (102, 13, 3),
(103, 10, 4), (104, 14, 5), (105, 13, 5), (106, 15, 3), (107, 16, 4);

-- 11. Insert TIME_LOG
INSERT INTO time_log (log_id, project_id, user_id, log_date, hours_worked) VALUES
(1, 101, 1, '2024-01-15', 5.5), (2, 101, 2, '2024-01-16', 8.0), (3, 101, 1, '2024-01-20', 4.0),
(4, 102, 3, '2024-02-10', 6.0), (5, 102, 3, '2024-02-11', 7.5), (6, 105, 2, '2024-04-15', 3.0),
(7, 105, 3, '2024-04-15', 2.0), (8, 107, 4, '2023-10-05', 12.0);

-- Q1: Client Project Effort Summary (Total hours and project count by client)
-- Goal: Identify largest client commitments.
select * from user;
SELECT
    c.client_name AS Client,
    c.industry AS Industry,
    SUM(p.total_hours_spent) AS Total_Hours_Across_Projects,
    COUNT(p.project_id) AS Number_of_Projects
FROM client c
INNER JOIN project p ON c.client_id = p.client_id
GROUP BY c.client_name, c.industry
ORDER BY Total_Hours_Across_Projects DESC;

-- Q2: Team Workload on Specific Project (Requires dynamic Project Name input)
-- Goal: Detail hours logged by each user using the TIME_LOG for one project.
SELECT
    p.title AS Project_Title,
    CONCAT(u.first_name, ' ', u.last_name) AS Team_Member,
    SUM(tl.hours_worked) AS Total_Hours_Logged
FROM project p
INNER JOIN time_log tl ON p.project_id = tl.project_id
INNER JOIN user u ON tl.user_id = u.user_id
WHERE p.title = 'E-commerce Redesign' -- Placeholder for Flask dynamic input
GROUP BY p.title, Team_Member;

-- --- 2. SKILL AND TAG ANALYSIS (HAVING, M:N JOINS) ---

-- Q3: Portfolio Skill Demand (Skills used in MORE THAN ONE project)
-- Goal: Identify high-demand skills or team strengths.
SELECT
    s.skill_name AS Skill,
    COUNT(ps.project_id) AS Projects_Used_In
FROM skill s
INNER JOIN project_skill ps ON s.skill_id = ps.skill_id
GROUP BY s.skill_name
HAVING COUNT(ps.project_id) > 1
ORDER BY Projects_Used_In DESC;

-- Q4: Complex Tag Filter (Projects using 'Python' skill AND 'Data Analysis' tag)
-- Goal: Demonstrate multi-criteria filtering across two separate junction tables.
SELECT DISTINCT
    p.title AS Project_Title,
    p.completion_date
FROM project p
INNER JOIN project_skill ps ON p.project_id = ps.project_id
INNER JOIN skill s ON ps.skill_id = s.skill_id AND s.skill_name = 'Python'
INNER JOIN project_tag pt ON p.project_id = pt.project_id
INNER JOIN tag t ON pt.tag_id = t.tag_id AND t.tag_name = 'Data Analysis';

-- Q7: Average Proficiency per Skill (AVG, GROUP BY)
-- Goal: Show the average proficiency rating for each skill across all projects.
SELECT
    s.skill_name AS Skill,
    AVG(ps.skill_proficiency_rating) AS Average_Proficiency_Rating
FROM skill s
INNER JOIN project_skill ps ON s.skill_id = ps.skill_id
GROUP BY s.skill_name
ORDER BY Average_Proficiency_Rating DESC;

-- --- 3. ASSET AND DATA INTEGRITY CHECKS (LEFT JOIN, IS NULL, SUM) ---

-- Q5: Asset Stats for In-Progress Projects (SUM, COUNT, WHERE)
-- Goal: Track total file count and size for incomplete projects (status = 0).
SELECT
    p.title AS Project_Title,
    COUNT(a.asset_id) AS Number_of_Assets,
    SUM(a.file_size_KB) AS Total_Size_KB
FROM project p
INNER JOIN asset a ON p.project_id = a.project_id
WHERE p.status = 0
GROUP BY p.project_id, p.title;

-- Q9: Projects Missing Assets (Orphan Data Check)
-- Goal: Identify projects that have no corresponding asset files (indicating incomplete setup).
SELECT
    p.title AS Project_Title,
    p.start_date,
    p.description
FROM project p
LEFT JOIN asset a ON p.project_id = a.project_id
WHERE a.asset_id IS NULL;

-- Q13: Asset File Type Distribution (COUNT, GROUP BY)
-- Goal: Display a summary of file types and their total size (e.g., how many PNGs vs. PY scripts).
SELECT
    a.file_type AS File_Extension,
    COUNT(a.asset_id) AS Count_of_Files,
    SUM(a.file_size_KB) AS Total_Size_KB
FROM asset a
GROUP BY a.file_type
ORDER BY Count_of_Files DESC;

-- --- 4. WORKLOAD & COLLABORATION ANALYSIS (USER/TIME_LOG JOINS) ---

-- Q8: Most Active Reviewer (Top User by Feedback Count)
-- Goal: Identify the user who has given the highest number of feedback comments.
SELECT
    CONCAT(u.first_name, ' ', u.last_name) AS Reviewer,
    u.role AS Role,
    COUNT(f.feedback_id) AS Total_Feedback_Given
FROM user u
INNER JOIN feedback f ON u.user_id = f.user_id
GROUP BY u.user_id, Reviewer, u.role
ORDER BY Total_Feedback_Given DESC
LIMIT 1;

-- Q11: User Workload by Role (Total hours worked by role)
-- Goal: High-level analytics to compare total effort by different team roles.
SELECT
    u.role AS Team_Role,
    SUM(tl.hours_worked) AS Total_Hours_Logged_By_Role
FROM user u
INNER JOIN time_log tl ON u.user_id = tl.user_id
GROUP BY u.role
ORDER BY Total_Hours_Logged_By_Role DESC;

-- Q15: Collaborative Project Identification (M:N Check)
-- Goal: Identify projects that were collaborative (worked on by more than one user).
SELECT
    p.title AS Collaborative_Project,
    COUNT(pu.user_id) AS Number_of_Collaborators
FROM project p
INNER JOIN project_user pu ON p.project_id = pu.project_id
GROUP BY p.title
HAVING COUNT(pu.user_id) > 1
ORDER BY Number_of_Collaborators DESC;

-- --- 5. FILTERING AND SORTING (WHERE, ORDER BY, DATE) ---

-- Q6: Top Rated Feedback (Rating = 5)
-- Goal: Show all projects that received a perfect rating along with the comment.
SELECT
    p.title AS Project_Title,
    CONCAT(u.first_name, ' ', u.last_name) AS Reviewer_Name,
    f.coment,
    f.date
FROM feedback f
INNER JOIN project p ON f.project_id = p.project_id
INNER JOIN user u ON f.user_id = u.user_id
WHERE f.rating = 5
ORDER BY f.date DESC;

-- Q10: Projects by Effort (Highest Hours Spent)
-- Goal: Retrieve projects ordered by the total effort, showing the most time-consuming projects first.
SELECT
    p.title AS Project_Title,
    c.client_name AS Client,
    p.completion_date,
    p.total_hours_spent AS Total_Effort_Hours
FROM project p
INNER JOIN client c ON p.client_id = c.client_id
WHERE p.total_hours_spent IS NOT NULL
ORDER BY p.total_hours_spent DESC;

-- Q12: Filter Projects by Client Industry (Requires dynamic Industry input)
-- Goal: Essential filtration tool for the website's project listing page.
SELECT
    p.title AS Project_Title,
    c.client_name AS Client_Name,
    p.completion_date
FROM project p
INNER JOIN client c ON p.client_id = c.client_id
WHERE c.industry = 'E-commerce' -- Placeholder for Flask dynamic input
ORDER BY p.start_date DESC;

-- Q14: Projects Completed Within Date Range (Requires dynamic Date inputs)
-- Goal: Display projects started and completed within a user-defined period (e.g., quarterly review).
SELECT
    p.title AS Project_Title,
    p.start_date,
    p.completion_date
FROM project p
WHERE
    p.start_date >= '2024-01-01' -- Placeholder for Flask dynamic input
    AND p.completion_date <= '2024-06-30' -- Placeholder for Flask dynamic input
ORDER BY p.completion_date ASC;