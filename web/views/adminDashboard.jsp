<%-- 
    Document   : adminDashboard
    Created on : 05 15, 26, 5:26:24 PM
    Author     : Cedrick James
--%>
<%@page contentType="text/html" pageEncoding="UTF-8" errorPage="/error/error_session.jsp" %>
<%@page import="java.util.List"%>
<%@page import="models.User"%>
<%@page import="dao.UserDAO"%>
<%@page import="models.Course"%>  
<%@page import="dao.CourseDAO"%>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    
    HttpSession activeSession = request.getSession(false);
    if (activeSession == null || activeSession.getAttribute("role") == null || !"ADMIN".equals(activeSession.getAttribute("role"))) {
        if (activeSession != null) { activeSession.invalidate(); }
        throw new exceptions.InvalidSessionException("Unauthorized access. Please login first.");
    }
    
    String currentUser = (String) activeSession.getAttribute("user");
%>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Admin System Control Panel</title>
        <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/admin.css">
    </head>
    <body>
        <jsp:include page="header.jsp"/>

        <div class="dashboard-container">

            <aside class="sidebar-panel">
                <div class="menu-header">Overview</div>
                <nav class="nav-links">
                    <a href="#" id="menuDashboard" class="nav-item active" onclick="showView('dashboard', this); return false;">
                        <span class="nav-icon">&#128202;</span> Dashboard
                    </a>
                    <a href="#" id="menuManageUsers" class="nav-item" onclick="showView('manageUsers', this); return false;">
                        <span class="nav-icon">&#128101;</span> Manage Users
                    </a>
                    <a href="#" id="menuManageCourses" class="nav-item" onclick="showView('manageCourses', this); return false;">
                        <span class="nav-icon">&#128218;</span> Manage Courses
                    </a>
                    <a href="#" id="menuViewLogs" class="nav-item" onclick="showView('viewLogs', this); return false;">
                        <span class="nav-icon">&#128203;</span> View Logs
                    </a>
                    <a href="#" id="menuReport" class="nav-item" onclick="openReportModal(); return false;">
                        <span class="nav-icon">&#128229;</span> Download Report
                    </a>
                </nav>
                <div class="profile-anchor-wrapper">
                    <a href="#" id="menuProfile" class="nav-item profile-link" onclick="showView('profile', this); return false;">
                        <img src="${pageContext.request.contextPath}/images/uploads/default_avatar.png" alt="Profile" class="profile-avatar" onerror="this.style.background='rgba(255,255,255,0.1)'">
                        <span class="profile-text">My Profile</span>
                    </a>
                </div>
            </aside>

            <main class="main-content-hub">

                <div class="content-header-bar">
                    <h1 class="welcome-banner" id="viewTitle">Dashboard</h1>
                    <div class="header-action-controls">
                        <div class="datetime-capsule" id="datetimeCapsule">--</div>
                    </div>
                </div>

                <div id="view-dashboard" class="dashboard-module-card border-top-curve">
                    <h2 class="card-title">Overview</h2>
                    <p class="card-subtitle">System summary and quick stats</p>
                    <div class="module-placeholder-content">
                        </div>
                </div>

                <div id="view-manageUsers" class="dashboard-module-card border-top-curve view-hidden">
                    <h2 class="card-title">Manage Users</h2>
                    <p class="card-subtitle">View, add, edit, or remove user accounts</p>
                    
                    <div class="action-bar" style="margin-bottom: 15px; text-align: right;">
                        <button class="btn-submit" onclick="openAddUserModal()">+ Add New User</button>
                    </div>

                    <div class="table-responsive">
                        <table class="admin-table" style="width: 100%; border-collapse: collapse;">
                            <thead>
                                <tr style="background-color: #f4f4f4; text-align: left;">
                                    <th style="padding: 10px; border-bottom: 2px solid #ddd;">Username</th>
                                    <th style="padding: 10px; border-bottom: 2px solid #ddd;">Role</th>
                                    <th style="padding: 10px; border-bottom: 2px solid #ddd; text-align: center;">Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    UserDAO userDAO = new UserDAO(request.getServletContext());
                                    List<User> allUsers = userDAO.getAllUsers();
                                    
                                    if(allUsers != null && !allUsers.isEmpty()) {
                                        for(User u : allUsers) {
                                %>
                                <tr style="border-bottom: 1px solid #eee;">
                                    <td style="padding: 10px;">@<%= u.getUsername() %></td>
                                    <td style="padding: 10px;">
                                        <span class="role-badge role-<%= u.getUserRole().toLowerCase() %>">
                                            <%= u.getUserRole() %>
                                        </span>
                                    </td>
                                    <td style="padding: 10px; text-align: center;">
                                        <form action="${pageContext.request.contextPath}/DeleteUserServlet" method="POST" style="display:inline;" onsubmit="return confirm('Are you sure you want to delete user @<%= u.getUsername() %>?');">
                                            <input type="hidden" name="username" value="<%= u.getUsername() %>">
                                            <button type="submit" class="btn-cancel" style="padding: 5px 10px; font-size: 12px;">Delete</button>
                                        </form>
                                    </td>
                                </tr>
                                <%
                                        }
                                    } else {
                                %>
                                <tr>
                                    <td colspan="3" style="padding: 20px; text-align: center;">No users found in the database.</td>
                                </tr>
                                <%
                                    }
                                %>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div id="view-manageCourses" class="dashboard-module-card border-top-curve view-hidden">
                    <h2 class="card-title">Manage Courses</h2>
                    <p class="card-subtitle">Configure courses, modules, assignments, and announcements</p>

                    <div class="action-bar" style="margin-bottom: 15px; text-align: right;">
                        <button class="btn-submit" onclick="openAddCourseModal()">+ Add New Course</button>
                    </div>

                    <div class="table-responsive">
                        <table class="admin-table" style="width: 100%; border-collapse: collapse;">
                            <thead>
                                <tr style="background-color: #f4f4f4; text-align: left;">
                                    <th style="padding: 10px; border-bottom: 2px solid #ddd;">Course Code</th>
                                    <th style="padding: 10px; border-bottom: 2px solid #ddd;">Course Name</th>
                                    <th style="padding: 10px; border-bottom: 2px solid #ddd;">Status</th>
                                    <th style="padding: 10px; border-bottom: 2px solid #ddd; text-align: center;">Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    CourseDAO courseDAO = new CourseDAO();
                                    List<Course> allCourses = courseDAO.getAllCoursesAdmin();
                                    
                                    if(allCourses != null && !allCourses.isEmpty()) {
                                        for(Course c : allCourses) {
                                            // Clean descriptive data strings to avoid breaking the inline JS string compiler parameters
                                            String safeDesc = (c.getDescription() != null) ? c.getDescription().replace("'", "\\'").replace("\"", "&quot;") : "";
                                %>
                                <tr style="border-bottom: 1px solid #eee;">
                                    <td style="padding: 10px;"><strong><%= c.getCourseCode() %></strong></td>
                                    <td style="padding: 10px;"><%= c.getCourseName() %></td>
                                    <td style="padding: 10px;">
                                        <% if (c.isHidden()) { %>
                                            <span style="color: #d9534f; font-weight: bold;">Hidden</span>
                                        <% } else { %>
                                            <span style="color: #5cb85c; font-weight: bold;">Active</span>
                                        <% } %>
                                    </td>
                                    <td style="padding: 10px; text-align: center;">
                                        <button class="btn-submit" style="padding: 5px 10px; font-size: 12px; background-color: #0275d8; border-color: #0275d8;" 
                                                onclick="openEditCourseModal('<%= c.getCourseId() %>', '<%= c.getCourseCode() %>', '<%= c.getCourseName() %>', '<%= safeDesc %>', '<%= c.getProfessorId() %>', <%= c.isHidden() %>)">
                                            Edit
                                        </button>
                                        
                                        <form action="${pageContext.request.contextPath}/ToggleCourseVisibilityServlet" method="POST" style="display:inline;">
                                            <input type="hidden" name="courseId" value="<%= c.getCourseId() %>">
                                            <input type="hidden" name="currentStatus" value="<%= c.isHidden() %>">
                                            <button type="submit" class="btn-cancel" style="padding: 5px 10px; font-size: 12px;">
                                                <%= c.isHidden() ? "Unhide" : "Hide" %>
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                                <%
                                        }
                                    } else {
                                %>
                                <tr>
                                    <td colspan="4" style="padding: 20px; text-align: center;">No courses found in the database.</td>
                                </tr>
                                <%
                                    }
                                %>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div id="view-viewLogs" class="dashboard-module-card border-top-curve view-hidden">
                    <h2 class="card-title">View Logs</h2>
                    <p class="card-subtitle">System-wide audit trail — filter by user or time period</p>
                    <div class="module-placeholder-content"></div>
                </div>

                <div id="view-profile" class="dashboard-module-card border-top-curve view-hidden">
                    <h2 class="card-title">Manage Profile</h2>
                    <p class="card-subtitle">Update your personal information and avatar</p>
                    
                    <form id="profileUpdateForm" enctype="multipart/form-data" action="${pageContext.request.contextPath}/UpdateProfileServlet" method="POST">
                        <div class="profile-card-layout">
                            
                            <div class="profile-left-panel">
                                <div class="avatar-preview-wrapper">
                                    <img src="${pageContext.request.contextPath}/images/uploads/<%= currentUser %>.png" 
                                         onerror="this.onerror=null; this.src='${pageContext.request.contextPath}/images/uploads/default_avatar.png';" 
                                         alt="Profile Avatar" 
                                         id="avatarDisplayFrame">
                                    
                                    <label for="avatarFileInput" class="avatar-edit-overlay">
                                        <span>📸 Change Photo</span>
                                    </label>
                                </div>
                                <input type="file" id="avatarFileInput" name="profileImage" accept="image/png, image/jpeg, image/jpg" onchange="previewAvatar(event)">
                                <p class="upload-hint-caption">Accepts PNG or JPG.<br>Will automatically write out as <strong><%= currentUser %>.png</strong>, cleanly replacing old assets on disk.</p>
                            </div>
                            
                            <div class="profile-right-panel">
                                <div class="form-group">
                                    <label class="profile-field-heading">System Registration Account</label>
                                    <div class="profile-static-username">@<%= currentUser %></div>
                                </div>
                                
                                <div class="form-group">
                                    <label for="profileBioInput" class="profile-field-heading">Personal Statement / Bio</label>
                                    <%-- Pulling value dynamically from a userDAO lookup is standard practice here --%>
                                    <textarea id="profileBioInput" name="userBio" placeholder="Introduce yourself! Write something about your academic path, skills, or personal milestones..." required></textarea>
                                </div>
                                
                                <div class="profile-actions-row">
                                    <button type="submit" class="btn-submit save-profile-btn">Update Profile Registry</button>
                                </div>
                            </div>
                            
                        </div>
                    </form>
                </div>

            </main>
        </div> <div class="modal-overlay" id="addUserModal">
            <div class="modal-surface">
                <h3>Add New User</h3>
                <p class="modal-bio-text">Create a new system account and assign their role.</p>

                <form action="${pageContext.request.contextPath}/AddUserServlet" method="POST">
                    <div class="form-group">
                        <label for="newUsername">Username</label>
                        <input type="text" id="newUsername" name="username" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label for="newPassword">Temporary Password</label>
                        <input type="password" id="newPassword" name="password" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label for="newRole">System Role</label>
                        <select id="newRole" name="role" class="form-control" required style="width: 100%; padding: 8px;">
                            <option value="STUDENT">Student</option>
                            <option value="PROFESSOR">Professor</option>
                            <option value="ADMIN">Admin</option>
                        </select>
                    </div>
                    <div class="modal-actions" style="margin-top: 20px;">
                        <button type="button" class="btn-cancel" onclick="closeAddUserModal()">Cancel</button>
                        <button type="submit" class="btn-submit">Create User</button>
                    </div>
                </form>
            </div>
        </div>

        <div class="modal-overlay" id="addCourseModal">
            <div class="modal-surface">
                <h3>Add New Course</h3>
                <p class="modal-bio-text">Deploy a new course structure into the MySQL environment.</p>
                
                <form action="${pageContext.request.contextPath}/AddCourseServlet" method="POST">
                    <div class="form-group">
                        <label for="courseCode">Course Code</label>
                        <input type="text" id="courseCode" name="courseCode" class="form-control" placeholder="e.g., CS-101" required>
                    </div>
                    <div class="form-group">
                        <label for="courseName">Course Name</label>
                        <input type="text" id="courseName" name="courseName" class="form-control" placeholder="e.g., Introduction to Computing" required>
                    </div>
                    <div class="form-group">
                        <label for="courseDesc">Description</label>
                        <textarea id="courseDesc" name="description" class="form-control" placeholder="Provide a brief syllabus background..." style="width: 100%; height: 80px;" required></textarea>
                    </div>
                    <div class="form-group">
                        <label for="profId">Assigned Professor ID</label>
                        <input type="number" id="profId" name="professorId" class="form-control" placeholder="e.g., 4" required>
                    </div>
                    <div class="modal-actions" style="margin-top: 20px;">
                        <button type="button" class="btn-cancel" onclick="closeAddCourseModal()">Cancel</button>
                        <button type="submit" class="btn-submit">Deploy Course</button>
                    </div>
                </form>
            </div>
        </div>

        <div class="modal-overlay" id="editCourseModal">
            <div class="modal-surface">
                <h3>Modify Course Configuration</h3>
                <p class="modal-bio-text">Update database records for this deployed course instance.</p>
                
                <form action="${pageContext.request.contextPath}/UpdateCourseServlet" method="POST">
                    <input type="hidden" id="editCourseId" name="courseId">
                    <input type="hidden" id="editIsHidden" name="isHidden">
                    
                    <div class="form-group">
                        <label for="editCourseCode">Course Code</label>
                        <input type="text" id="editCourseCode" name="courseCode" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label for="editCourseName">Course Name</label>
                        <input type="text" id="editCourseName" name="courseName" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label for="editCourseDesc">Description</label>
                        <textarea id="editCourseDesc" name="description" class="form-control" style="width: 100%; height: 80px;" required></textarea>
                    </div>
                    <div class="form-group">
                        <label for="editProfId">Assigned Professor ID</label>
                        <input type="number" id="editProfId" name="professorId" class="form-control" required>
                    </div>
                    <div class="modal-actions" style="margin-top: 20px;">
                        <button type="button" class="btn-cancel" onclick="closeEditCourseModal()">Cancel</button>
                        <button type="submit" class="btn-submit" style="background-color: #0275d8;">Save Changes</button>
                    </div>
                </form>
            </div>
        </div>

        <div class="modal-overlay" id="reportModal">
            <div class="modal-surface report-modal-surface">
                <h3>Generate Activity Report</h3>
                <p class="modal-bio-text">This is a time-bound report of self's activity. Compiling these parameters will compute task velocities, active session logs, and system checkpoints reached within your chosen scope.</p>

                <form id="generateReportForm">
                    <div class="form-row-split">
                        <div class="form-group">
                            <label for="reportStartTime">Start Date &amp; Time</label>
                            <input type="datetime-local" id="reportStartTime" class="picker-btn" required onkeydown="return false" onclick="this.showPicker()">
                        </div>
                        <div class="form-group">
                            <label for="reportEndTime">End Date &amp; Time</label>
                            <input type="datetime-local" id="reportEndTime" class="picker-btn" required onkeydown="return false" onclick="this.showPicker()">
                        </div>
                    </div>
                    <div class="modal-actions">
                        <button type="button" class="btn-cancel" id="closeReportModalBtn">Cancel</button>
                        <button type="submit" class="btn-submit">Compile Logs</button>
                    </div>
                </form>
            </div>
        </div>

        <jsp:include page="footer.jsp"/>

        <script>
        // ── Live clock ──
        function updateClock() {
            var now = new Date();
            document.getElementById('datetimeCapsule').textContent =
                now.toLocaleDateString('en-US', { weekday: 'short', month: 'short', day: 'numeric' })
                + ' \u00b7 ' +
                now.toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' });
        }
        updateClock();
        setInterval(updateClock, 1000);

        // ── View switcher ──
        var viewTitles = {
            dashboard:     'Dashboard',
            manageUsers:   'Manage Users',
            manageCourses: 'Manage Courses',
            viewLogs:      'View Logs',
            profile:       'My Profile'
        };

        function showView(viewId, clickedEl) {
            document.querySelectorAll('[id^="view-"]').forEach(function(v) {
                v.classList.add('view-hidden');
            });
            var target = document.getElementById('view-' + viewId);
            if (target) target.classList.remove('view-hidden');
            document.querySelectorAll('.nav-item').forEach(function(el) {
                el.classList.remove('active');
            });
            if (clickedEl) clickedEl.classList.add('active');
            document.getElementById('viewTitle').textContent = viewTitles[viewId] || '';
        }

        // ── Water ripple ──
        document.addEventListener('click', function(e) {
            var ripple = document.createElement('div');
            ripple.className = 'bg-water-ripple';
            ripple.style.left = e.clientX + 'px';
            ripple.style.top  = e.clientY + 'px';
            document.body.appendChild(ripple);
            ripple.addEventListener('animationend', function() { ripple.remove(); });
        });

        // ── Report Modal Controls ──
        function openReportModal() {
            document.getElementById('generateReportForm').reset();
            document.getElementById('reportModal').classList.add('modal-visible');
        }
        function closeReportModal() {
            document.getElementById('reportModal').classList.remove('modal-visible');
        }
        document.getElementById('reportModal').addEventListener('click', function(e) {
            if (e.target === this) closeReportModal();
        });
        document.getElementById('closeReportModalBtn').addEventListener('click', closeReportModal);

        // Form submit — validate then send to servlet
        document.getElementById('generateReportForm').addEventListener('submit', function(e) {
            e.preventDefault();
            var start = document.getElementById('reportStartTime').value;
            var end   = document.getElementById('reportEndTime').value;

            if (new Date(start) >= new Date(end)) {
                alert('Start date & time must be before End date & time.');
                return;
            }

            var url = '${pageContext.request.contextPath}/AdminReportServlet'
                    + '?start=' + encodeURIComponent(start)
                    + '&end='   + encodeURIComponent(end);

            var anchor = document.createElement('a');
            anchor.href     = url;
            anchor.download = 'activity_report_' + Date.now() + '.pdf';
            document.body.appendChild(anchor);
            anchor.click();
            document.body.removeChild(anchor);
            closeReportModal();
        });

        // ── Manage Users Modal Controls ──
        function openAddUserModal() {
            document.getElementById('addUserModal').classList.add('modal-visible');
        }
        function closeAddUserModal() {
            document.getElementById('addUserModal').classList.remove('modal-visible');
        }
        document.getElementById('addUserModal').addEventListener('click', function(e) {
            if (e.target === this) closeAddUserModal();
        });

        // ── Manage Courses Modal Controls (Add) ──
        function openAddCourseModal() {
            document.getElementById('addCourseModal').classList.add('modal-visible');
        }
        function closeAddCourseModal() {
            document.getElementById('addCourseModal').classList.remove('modal-visible');
        }
        document.getElementById('addCourseModal').addEventListener('click', function(e) {
            if (e.target === this) closeAddCourseModal();
        });

        // ── Manage Courses Modal Controls (Dynamic Edit Engine) ──
        function openEditCourseModal(id, code, name, desc, profId, isHidden) {
            document.getElementById('editCourseId').value = id;
            document.getElementById('editCourseCode').value = code;
            document.getElementById('editCourseName').value = name;
            document.getElementById('editCourseDesc').value = desc;
            document.getElementById('editProfId').value = profId;
            document.getElementById('editIsHidden').value = isHidden;
            document.getElementById('editCourseModal').classList.add('modal-visible');
        }
        function closeEditCourseModal() {
            document.getElementById('editCourseModal').classList.remove('modal-visible');
        }
        document.getElementById('editCourseModal').addEventListener('click', function(e) {
            if (e.target === this) closeEditCourseModal();
        });

        // ── Avatar Image Preview ──
        function previewAvatar(event) {
            var reader = new FileReader();
            reader.onload = function() {
                var output = document.getElementById('avatarDisplayFrame');
                output.src = reader.result;
            };
            if (event.target.files[0]) {
                reader.readAsDataURL(event.target.files[0]);
            }
        }
        </script>
    </body>
</html>