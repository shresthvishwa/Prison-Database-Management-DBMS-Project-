const API_URL = "http://localhost:3000";

async function loadDashboard() {
    try {
        const stats = await (await fetch(`${API_URL}/stats`)).json();
        document.getElementById("stat-active").innerText = stats.activeInmates;
        document.getElementById("stat-cells").innerText = stats.openCapacity;
        document.getElementById("stat-staff").innerText = stats.staffCount;
        document.getElementById("stat-incidents").innerText = stats.incidentCount;

        const inmates = await (await fetch(`${API_URL}/inmates`)).json();
        document.getElementById("inmate-table-body").innerHTML = inmates.map(i => `
            <tr>
                <td><span class="badge bg-azure-lt">${i.Inmate_ID}</span></td>
                <td class="fw-bold">${i.Name}</td>
                <td><span class="badge bg-secondary-lt">${i.Gender}</span></td>
                <td class="text-orange">${i.CrimeType}</td>
                <td><span class="badge bg-indigo-lt">${i.Cell_No} (${i.Block})</span></td>
                <td>${i.StaffName}</td>
                <td>${i.Sentence_Duration} Months</td>
                <td><button class="btn btn-sm btn-primary" onclick="alert('View Details feature coming soon!')">View Details</button></td>
            </tr>`).join('');

        const incidents = await (await fetch(`${API_URL}/incidents`)).json();
        document.getElementById("incident-table-body").innerHTML = incidents.map(inc => `
            <tr>
                <td><span class="badge bg-red-lt">${inc.Incident_ID}</span></td>
                <td>${inc.Date}</td>
                <td class="fw-bold">${inc.InmateName}</td>
                <td>${inc.StaffName}</td>
                <td class="text-danger">${inc.Description}</td>
            </tr>`).join('');

        const staff = await (await fetch(`${API_URL}/staff`)).json();
        document.getElementById("staff-table-body").innerHTML = staff.map(s => `<tr><td>${s.Staff_ID}</td><td>${s.Name}</td><td>${s.Role}</td><td><span class="badge bg-blue">${s.Shift}</span></td></tr>`).join('');

        const visitors = await (await fetch(`${API_URL}/visitors`)).json();
        document.getElementById("visitor-table-body").innerHTML = visitors.map(v => `<tr><td>${v.Visitor_ID}</td><td>${v.Name}</td><td>${v.Relationship}</td><td><span class="badge bg-success-lt">Approved</span></td></tr>`).join('');

    } catch (err) { 
        console.error("Error loading dashboard:", err); 
    }
}

// =====================================================================
// ADMIT INMATE FUNCTION
// =====================================================================
async function submitAdmission() {
    const data = {
        p_Inmate_ID: document.getElementById("p_Inmate_ID").value,
        p_Name: document.getElementById("p_Name").value,
        p_DOB: document.getElementById("p_DOB").value,
        p_Gender: document.getElementById("p_Gender").value,
        p_Date_In: document.getElementById("p_Date_In").value,
        p_Sentence_Months: document.getElementById("p_Sentence_Months").value,
        p_Crime_ID: document.getElementById("p_Crime_ID").value,
        p_Cell_No: document.getElementById("p_Cell_No").value
    };

    try {
        const res = await fetch(`${API_URL}/add-inmate`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(data)
        });

        if (res.ok) {
            alert("Inmate added successfully!");
            const modalElement = document.getElementById('modal-admit-inmate');
            const modalInstance = bootstrap.Modal.getInstance(modalElement) || new bootstrap.Modal(modalElement);
            modalInstance.hide();
            document.querySelectorAll('#modal-admit-inmate input').forEach(input => input.value = '');
            loadDashboard();
        } else {
            const err = await res.json();
            alert(`Error: ${err.error}`);
        }
    } catch (error) {
        console.error("Submission failed:", error);
    }
}

// =====================================================================
// REGISTER VISITOR FUNCTION
// =====================================================================
async function submitVisitor() {
    const data = {
        v_ID: document.getElementById("v_Visitor_ID").value,
        v_Name: document.getElementById("v_Name").value,
        v_Relation: document.getElementById("v_Relationship").value,
        v_Contact: document.getElementById("v_Contact").value
    };

    try {
        const res = await fetch(`${API_URL}/add-visitor`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(data)
        });

        if (res.ok) {
            alert("Visitor registered successfully!");
            const modalElement = document.getElementById('modal-add-visitor');
            const modalInstance = bootstrap.Modal.getInstance(modalElement) || new bootstrap.Modal(modalElement);
            modalInstance.hide();
            document.querySelectorAll('#modal-add-visitor input').forEach(input => input.value = '');
            loadDashboard();
        } else {
            const err = await res.json();
            alert(`Error: ${err.error}`);
        }
    } catch (error) {
        console.error("Visitor submission failed:", error);
    }
}

// =====================================================================
// UPDATE STAFF SHIFT FUNCTION
// =====================================================================
async function submitStaffShift() {
    const data = {
        s_ID: document.getElementById("s_update_id").value,
        s_Shift: document.getElementById("s_update_shift").value
    };

    if (!data.s_ID) {
        alert("Please enter a Staff ID");
        return;
    }

    try {
        const res = await fetch(`${API_URL}/update-staff-shift`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(data)
        });

        if (res.ok) {
            alert("Staff shift updated successfully!");
            const modalElement = document.getElementById('modal-staff-shift');
            const modalInstance = bootstrap.Modal.getInstance(modalElement) || new bootstrap.Modal(modalElement);
            modalInstance.hide();
            document.getElementById("s_update_id").value = '';
            loadDashboard();
        } else {
            const err = await res.json();
            alert(`Error: ${err.error}`);
        }
    } catch (error) {
        console.error("Shift update failed:", error);
        alert("Failed to connect to server.");
    }
}

// =====================================================================
// NEW: LOG INCIDENT FUNCTION
// =====================================================================
async function submitIncident() {
    const data = {
        inc_ID: document.getElementById("inc_ID").value,
        inc_Date: document.getElementById("inc_Date").value,
        inc_Desc: document.getElementById("inc_Desc").value,
        inc_Inmate_ID: document.getElementById("inc_Inmate_ID").value,
        inc_Staff_ID: document.getElementById("inc_Staff_ID").value
    };

    try {
        const res = await fetch(`${API_URL}/log-incident`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(data)
        });

        if (res.ok) {
            alert("Incident logged successfully!");
            const modalElement = document.getElementById('modal-log-incident');
            const modalInstance = bootstrap.Modal.getInstance(modalElement) || new bootstrap.Modal(modalElement);
            modalInstance.hide();
            
            // Clear inputs
            document.querySelectorAll('#modal-log-incident input, #modal-log-incident textarea').forEach(el => el.value = '');
            
            loadDashboard();
        } else {
            const err = await res.json();
            alert(`Error: ${err.error}`);
        }
    } catch (error) {
        console.error("Incident logging failed:", error);
        alert("Failed to connect to the server.");
    }
}

// Initial data load
loadDashboard();