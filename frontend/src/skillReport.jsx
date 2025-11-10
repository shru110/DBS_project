import React, { useState, useEffect } from 'react';

function SkillReport() {
  const [skills, setSkills] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    async function fetchSkillUsage() {
      try {
        // 1. Fetch from your NEW API endpoint
        const response = await fetch('http://127.0.0.1:5000/api/skill-usage');
        const data = await response.json();
        setSkills(data); // 2. Save the data
      } catch (error) {
        console.error("Error fetching skill usage:", error);
      } finally {
        setLoading(false);
      }
    }

    fetchSkillUsage();
  }, []); // Empty array means this runs once on load

  return (
    <div className="report-container">
      <h3>Skill Usage Report</h3>
      <p>Skills used on more than one project.</p>
      {loading ? (
        <p>Loading report...</p>
      ) : (
        // 3. Display the data in a table
        <table>
          <thead>
            <tr>
              <th>Skill</th>
              <th>Projects Used In</th>
            </tr>
          </thead>
          <tbody>
            {skills.map(skill => (
              <tr key={skill.Skill}>
                <td>{skill.Skill}</td>
                <td>{skill.Projects_Used_In}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </div>
  );
}

export default SkillReport;