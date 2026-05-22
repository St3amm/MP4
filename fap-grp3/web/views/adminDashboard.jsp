<%-- 
    Document   : adminDashboard
    Created on : 05 15, 26, 5:26:24 PM
    Author     : Cedrick James
--%>
<%@page contentType="text/html" pageEncoding="UTF-8" errorPage="/error/error_session.jsp" %>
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
                    <div class="module-placeholder-content"></div>
                </div>

                <div id="view-manageUsers" class="dashboard-module-card border-top-curve view-hidden">
                    <h2 class="card-title">Manage Users</h2>
                    <p class="card-subtitle">View, add, edit, or remove user accounts</p>
                    <div class="module-placeholder-content"></div>
                </div>

                <div id="view-manageCourses" class="dashboard-module-card border-top-curve view-hidden">
                    <h2 class="card-title">Manage Courses</h2>
                    <p class="card-subtitle">Configure courses, modules, assignments, and announcements</p>
                    <div class="module-placeholder-content"></div>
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
        </div><div class="modal-overlay" id="reportModal">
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
        </div><jsp:include page="footer.jsp"/>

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

        // ── Report Modal ──
        function openReportModal() {
            document.getElementById('generateReportForm').reset();
            document.getElementById('reportModal').classList.add('modal-visible');
        }

        function closeReportModal() {
            document.getElementById('reportModal').classList.remove('modal-visible');
        }

        // Close on backdrop click
        document.getElementById('reportModal').addEventListener('click', function(e) {
            if (e.target === this) closeReportModal();
        });

        // Cancel button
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

            // Trigger client-side download — servlet streams PDF, never saves on server (FR-REP-009)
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