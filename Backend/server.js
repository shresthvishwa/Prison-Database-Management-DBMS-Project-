require('dotenv').config();
const express = require("express");
const cors = require("cors");
const bodyParser = require("body-parser");
const db = require("./db");

const app = express();
app.use(cors());
app.use(bodyParser.json());

// 1. STATS FOR DASHBOARD CARDS
app.get("/stats", (req, res) => {
  const queries = {
    activeInmates: "SELECT COUNT(*) AS count FROM INMATE WHERE Status = 'Active'",
    openCapacity: "SELECT (SUM(Capacity) - (SELECT COUNT(*) FROM INMATE WHERE Status = 'Active')) AS count FROM CELL",
    staffCount: "SELECT COUNT(*) AS count FROM STAFF",
    incidentCount: "SELECT COUNT(*) AS count FROM INCIDENT"
  };
  let results = {};
  let completed = 0;
  const keys = Object.keys(queries);
  keys.forEach(key => {
    db.query(queries[key], (err, rows) => {
      results[key] = err ? 0 : rows[0].count;
      if (++completed === keys.length) res.json(results);
    });
  });
});

// 2. INMATE DIRECTORY
app.get("/inmates", (req, res) => {
  const query = `
    SELECT i.Inmate_ID, i.Name, i.Gender, i.Sentence_Duration, c.Type AS CrimeType,
           ce.Cell_No, ce.Block, s.Name AS StaffName
    FROM INMATE i
    LEFT JOIN CRIME c ON i.Crime_ID = c.Crime_ID
    LEFT JOIN CELL ce ON i.Cell_No = ce.Cell_No
    LEFT JOIN STAFF s ON ce.Staff_ID = s.Staff_ID
    WHERE i.Status = 'Active'`;
  db.query(query, (err, result) => res.json(result));
});

// 3. INCIDENT LOG (Retrieval)
app.get("/incidents", (req, res) => {
  const query = `
    SELECT inc.Incident_ID, inc.Date, inc.Description, i.Name AS InmateName, s.Name AS StaffName
    FROM INCIDENT inc
    LEFT JOIN INMATE i ON inc.Inmate_ID = i.Inmate_ID
    LEFT JOIN STAFF s ON inc.Staff_ID = s.Staff_ID
    ORDER BY inc.Date DESC`;
  db.query(query, (err, result) => res.json(result));
});

// 4. STAFF DIRECTORY
app.get("/staff", (req, res) => {
  db.query("SELECT * FROM STAFF", (err, result) => res.json(result));
});

// 5. VISITOR LOG
app.get("/visitors", (req, res) => {
  db.query("SELECT * FROM VISITOR", (err, result) => res.json(result));
});

// 6. ADMIT INMATE (Stored Procedure)
app.post("/add-inmate", (req, res) => {
  const { p_Inmate_ID, p_Name, p_DOB, p_Gender, p_Date_In, p_Sentence_Months, p_Crime_ID, p_Cell_No } = req.body;
  const sql = "CALL sp_AdmitInmate(?, ?, ?, ?, ?, ?, ?, ?)";
  db.query(sql, [p_Inmate_ID, p_Name, p_DOB, p_Gender, p_Date_In, p_Sentence_Months, p_Crime_ID, p_Cell_No], (err) => {
    if (err) return res.status(400).json({ error: err.message });
    res.json({ success: true });
  });
});

// 7. REGISTER VISITOR
app.post("/add-visitor", (req, res) => {
  const { v_ID, v_Name, v_Relation, v_Contact } = req.body;
  const sql = "INSERT INTO VISITOR (Visitor_ID, Name, Relationship, Contact, Approved) VALUES (?, ?, ?, ?, TRUE)";
  db.query(sql, [v_ID, v_Name, v_Relation, v_Contact], (err) => {
    if (err) return res.status(400).json({ error: err.message });
    res.json({ success: true });
  });
});

// 8. UPDATE STAFF SHIFT
app.post("/update-staff-shift", (req, res) => {
  const { s_ID, s_Shift } = req.body;
  const validShifts = ['Morning', 'Evening', 'Night'];
  if (!validShifts.includes(s_Shift)) {
    return res.status(400).json({ error: "Invalid shift type. Must be Morning, Evening, or Night." });
  }
  const sql = "UPDATE STAFF SET Shift = ? WHERE Staff_ID = ?";
  db.query(sql, [s_Shift, s_ID], (err, result) => {
    if (err) return res.status(400).json({ error: err.message });
    if (result.affectedRows === 0) return res.status(404).json({ error: "Staff ID not found." });
    res.json({ success: true });
  });
});

// 9. LOG INCIDENT (Creation)
app.post("/log-incident", (req, res) => {
  const { inc_ID, inc_Date, inc_Desc, inc_Inmate_ID, inc_Staff_ID } = req.body;
  const sql = "INSERT INTO INCIDENT (Incident_ID, Date, Description, Inmate_ID, Staff_ID) VALUES (?, ?, ?, ?, ?)";
  db.query(sql, [inc_ID, inc_Date, inc_Desc, inc_Inmate_ID, inc_Staff_ID], (err, result) => {
    if (err) return res.status(400).json({ error: err.message });
    res.json({ success: true });
  });
});

app.listen(3000, () => console.log("Backend running on http://localhost:3000"));