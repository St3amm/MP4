<%-- 
    Document   : professorDashboard
    Created on : 05 22, 26, 12:45:00 AM
    Author     : Arjianna Rane T. Elento
--%>

<%@page contentType="text/html" pageEncoding="UTF-8" errorPage="/error/error_session.jsp" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    HttpSession activeSession = request.getSession(false);
    
    if (activeSession == null || activeSession.getAttribute("role") == null || !"PROFESSOR".equals(activeSession.getAttribute("role"))) {
         if (activeSession != null) {
            activeSession.invalidate();
        }
        throw new exceptions.InvalidSessionException("Unauthorized access. Please login first.");
    }
    
    String currentUser = (String) activeSession.getAttribute("user");
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Professor Dashboard</title>
        <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/professor.css">
    </head>
    <body>
        <jsp:include page="header.jsp"/>
        
        <main class="dashboard-container">
            
            <aside class="sidebar-panel">
                <div class="menu-header">Faculty Hub</div>
                <nav class="nav-links">
                    <a href="#" id="menuDashboard" class="nav-item active">
                        <span class="nav-icon">📚</span> Managed Courses
                    </a>
                    <a href="#" id="menuTodo" class="nav-item">
                        <span class="nav-icon">📝</span> To Do List
                    </a>
                    <a href="#" id="menuReport" class="nav-item">
                        <span class="nav-icon">📉</span> Report Activity
                    </a>
                    <a href="#" id="menuSupport" class="nav-item">
                        <span class="nav-icon">🤝</span> Ticket Sending
                    </a>
                </nav>
                
                <div class="profile-anchor-wrapper">
                    <a href="#" id="menuProfile" class="nav-item profile-link">
                        <img src="${pageContext.request.contextPath}/images/uploads/default_avatar.png" alt="Profile" class="profile-avatar">
                        <span class="profile-text"><%= currentUser %></span>
                    </a>
                </div>
            </aside>
            
            <section class="main-content-hub" id="dashboardView">
                <div class="content-header-bar">
                    <h1 class="welcome-banner">Welcome Back, Professor <%= currentUser %>!</h1>
                    <div class="header-action-controls">
                        <div class="datetime-capsule liveDisplayCapsule">DATE | Time</div>
                    </div>
                </div>
                
                <p class="card-subtitle" style="margin-bottom: 20px;">Select a course shell configuration matrix node below to handle workspace parameters, metrics, or grading registers.</p>
                
                <div class="courses-grid-matrix">
                    <div class="dashboard-module-card border-top-curve" style="cursor: pointer;" onclick="openCourseWorkspace('IT-312', 'Advanced Web Systems Architecture')">
                        <div style="display: flex; justify-content: space-between; align-items: flex-start;">
                            <div>
                                <span class="course-code-badge">IT-312</span>
                                <h3 class="card-title" style="margin-top: 10px;">Advanced Web Systems Architecture</h3>
                                <p class="card-subtitle">Section 1 & 2 • Academic Year 2025-2026</p>
                            </div>
                            <span style="font-size: 24px;">⚙️</span>
                        </div>
                        <div class="module-placeholder-content" style="margin-top: 15px; border-top: 1px solid rgba(255, 255, 255, 0.08); padding-top: 10px; font-size: 13px; color: #cbd5e4; background: transparent; border: none;">
                            <strong>Active Roster:</strong> 34 Enrolled Students <br>
                            <strong>Pending Submissions:</strong> 5 Items Awaiting Evaluation
                        </div>
                    </div>
                </div>
            </section>

            <section class="main-content-hub view-hidden" id="courseWorkspaceView">
                <div class="course-workspace-header-card">
                    <button type="button" class="course-back-btn" id="backToCoursesBtn">⬅ Back to Courses</button>
                    <div class="course-header-meta">
                        <span class="course-code-badge" id="workspaceCourseCode">CODE</span>
                        
                        <div class="course-title-row">
                            <h1 class="workspace-course-title" id="workspaceCourseTitle">Selected Course Title</h1>
                            <button class="btn-edit-course" id="openEditCourseModalBtn">✏️ Edit Course Profile</button>
                        </div>
                        
                    </div>
                </div>

                <div class="course-workspace-tab-bar" style="display: flex; flex-wrap: wrap; gap: 5px;">
                    <button class="workspace-tab-btn active-tab" onclick="switchWorkspaceTab('rosterTab', this)">👥 Add/Remove Students</button>
                    <button class="workspace-tab-btn" onclick="switchWorkspaceTab('modulesTab', this)">📂 Upload Modules</button>
                    <button class="workspace-tab-btn" onclick="switchWorkspaceTab('assignmentsTab', this)">✏️ Assignment Submissions</button>
                    <button class="workspace-tab-btn" onclick="switchWorkspaceTab('gradingTab', this)">🏅 Grade Students</button>
                    <button class="workspace-tab-btn" onclick="switchWorkspaceTab('announcementsTab', this)">📢 Announcements</button>
                    <button class="workspace-tab-btn" onclick="switchWorkspaceTab('logsTab', this)">📜 Student Activity Logs</button>
                </div>

                <div class="workspace-pane-body" id="rosterTab">
                    <div class="dashboard-module-card" style="box-shadow: none; border: 1px solid rgba(255, 255, 255, 0.08); margin-top: 15px;">
                        <h3 class="card-title">Enroll Student Nodes into Matrix Registry</h3>
                        <div style="display: flex; gap: 10px; margin: 15px 0;">
                            <input type="text" id="studentSearchEnroll" placeholder="Search by System Student ID or Registration Username..." style="flex: 1; padding: 10px; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 6px; background: rgba(0, 0, 0, 0.2); color: #fff;">
                            <button type="button" class="add-task-trigger" style="margin: 0;">➕ Provision Account</button>
                        </div>
                        
                        <table class="grades-matrix" style="margin-top: 15px;">
                            <thead>
                                <tr>
                                    <th>Student ID</th>
                                    <th>Registration Account</th>
                                    <th>Timestamp Enrolled</th>
                                    <th class="col-center">Action Control</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td><strong>2023-10943</strong></td>
                                    <td>Arjianna Rane T. Elento</td>
                                    <td>May 16, 2026 | 08:41 PM</td>
                                    <td class="col-center"><button class="btn-cancel" style="padding: 4px 10px; font-size: 12px; margin: 0;">Unenroll</button></td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="workspace-pane-body workspace-pane-hidden" id="modulesTab">
                    <div class="dashboard-module-card" style="box-shadow: none; border: 1px solid rgba(255, 255, 255, 0.08); margin-top: 15px;">
                        <h3 class="card-title">Publish Dynamic Lesson Repositories</h3>
                        <form id="moduleUploadForm" enctype="multipart/form-data" style="margin: 15px 0; padding: 20px; border: 2px dashed rgba(255, 255, 255, 0.2); text-align: center; border-radius: 8px;">
                            <input type="file" id="moduleFile" style="margin-bottom: 10px;"><br>
                            <input type="text" placeholder="Module Title Label (e.g., Module 1: Servlets Configuration)" style="width: 80%; padding: 8px; margin: 10px 0; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 4px; background: rgba(0,0,0,0.2); color: white;"><br>
                            <button type="submit" class="btn-submit" style="margin-top: 5px;">Upload Document Asset</button>
                        </form>
                    </div>
                </div>

                <div class="workspace-pane-body workspace-pane-hidden" id="assignmentsTab">
                    <div class="dashboard-module-card" style="box-shadow: none; border: 1px solid rgba(255, 255, 255, 0.08); margin-top: 15px;">
                        <h3 class="card-title">Configure Assignment Submission Gateways</h3>
                        <p class="card-subtitle">Deploy checkpoints here for students to upload binary delivery payloads or scripts.</p>
                        <form id="assignmentDeployForm" style="margin-top: 15px; border-bottom: 1px solid rgba(255, 255, 255, 0.08); padding-bottom: 20px;">
                            <div class="form-row-split" style="display: flex; gap: 15px; margin-bottom: 10px;">
                                <input type="text" placeholder="Task Target Title" style="flex: 1; padding: 8px; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 4px; background: rgba(0,0,0,0.2); color: white;">
                                <input type="datetime-local" style="flex: 1; padding: 8px; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 4px; background: rgba(0,0,0,0.2); color: white;">
                            </div>
                            <textarea placeholder="Write clear constraints, scoring rubrics, or compilation targets here..." style="width: 100%; padding: 10px; min-height: 60px; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 4px; margin-bottom: 10px; background: rgba(0,0,0,0.2); color: white;"></textarea>
                            <button type="submit" class="add-task-trigger" style="margin: 0;">🚀 Initialize Submission Window</button>
                        </form>
                    </div>
                </div>

                <div class="workspace-pane-body workspace-pane-hidden" id="gradingTab">
                    <div class="dashboard-module-card" style="box-shadow: none; border: 1px solid rgba(255, 255, 255, 0.08); margin-top: 15px;">
                        <h3 class="card-title">Evaluate Published Academic Metrics</h3>
                        <table class="grades-matrix" style="margin-top: 15px;">
                            <thead>
                                <tr>
                                    <th>Student Target</th>
                                    <th class="col-center">Midterm Metric</th>
                                    <th class="col-center">Final Metric</th>
                                    <th>Evaluation Remarks Log</th>
                                    <th class="col-center">Commit Changes</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td><strong>Arjianna Rane T. Elento</strong></td>
                                    <td class="col-center"><input type="text" value="1.25" style="width: 50px; text-align: center; padding: 4px; background: rgba(0,0,0,0.2); border: 1px solid rgba(255,255,255,0.1); color: white; border-radius: 4px;"></td>
                                    <td class="col-center"><input type="text" value="1.00" style="width: 50px; text-align: center; padding: 4px; background: rgba(0,0,0,0.2); border: 1px solid rgba(255,255,255,0.1); color: white; border-radius: 4px;"></td>
                                    <td><input type="text" value="Demonstrates exceptional engineering aptitude." style="width: 95%; padding: 4px; background: rgba(0,0,0,0.2); border: 1px solid rgba(255,255,255,0.1); color: white; border-radius: 4px;"></td>
                                    <td class="col-center"><button class="btn-submit" style="padding: 4px 10px; font-size: 11px; margin: 0;">Save Record</button></td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="workspace-pane-body workspace-pane-hidden" id="announcementsTab">
                    <div class="dashboard-module-card" style="box-shadow: none; border: 1px solid rgba(255, 255, 255, 0.08); margin-top: 15px;">
                        <h3 class="card-title">Broadcast Course Announcement Feed</h3>
                        <form id="announcementForm" style="margin-top: 15px;">
                            <textarea placeholder="Write urgent statements, course news updates, or scheduling variations here..." style="width: 100%; min-height: 100px; padding: 12px; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 6px; background: rgba(0,0,0,0.2); color: white;" required></textarea>
                            <button type="submit" class="btn-submit" style="margin-top: 10px; padding: 10px 25px;">Push Stream Broadcast</button>
                        </form>
                    </div>
                </div>

                <div class="workspace-pane-body workspace-pane-hidden" id="logsTab">
                    <div class="dashboard-module-card" style="box-shadow: none; border: 1px solid rgba(255, 255, 255, 0.08); margin-top: 15px;">
                        <h3 class="card-title">Audit Log System Sequence Data</h3>
                        <p class="card-subtitle">Realtime transaction checkpoints emitted by registered student session blocks.</p>
                        <div class="grades-table-container" style="margin-top: 15px;">
                            <table class="grades-matrix">
                                <thead>
                                    <tr>
                                        <th>Target Identity</th>
                                        <th>Dispatched Subsystem Action Event</th>
                                        <th>Network Reference Context URI</th>
                                        <th>Execution Checkpoint Timestamp</th>
                                    </tr>
                                </thead>
                                <tbody style="font-size: 13px; font-family: monospace;">
                                    <tr>
                                        <td>student_elento_arjianna</td>
                                        <td><span style="color: #60a5fa; font-weight: bold;">DOWNLOAD_MODULE</span></td>
                                        <td>/assets/modules/it312_mod1.pdf</td>
                                        <td>2026-05-22 00:32:11</td>
                                    </tr>
                                    <tr>
                                        <td>student_elento_arjianna</td>
                                        <td><span style="color: #f87171; font-weight: bold;">SUBMIT_ASSIGNMENT</span></td>
                                        <td>/workspace/payload/it312_final_src.zip</td>
                                        <td>2026-05-21 21:14:45</td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </section>

            <section class="main-content-hub view-hidden" id="todoView">
                <div class="content-header-bar">
                    <h1 class="welcome-banner">My Tasks Schedule</h1>
                    <div class="header-action-controls">
                        <button type="button" class="add-task-trigger" id="openModalBtn">＋ Add Task</button>
                        <div class="datetime-capsule liveDisplayCapsule">DATE | Time</div>
                    </div>
                </div>

                <div class="todo-board-matrix">
                    <div class="todo-column col-custom" style="width: 100%;">
                        <div class="column-header"><span class="indicator-dot"></span> Personal Tasks <span class="task-count" id="personalCount">0</span></div>
                        <div class="todo-task-container" id="customTasksContainer">
                            <div class="todo-empty-state" id="todoEmptyText">No structural personal items planned yet. Click the add button array to setup notes.</div>
                        </div>
                    </div>
                </div>
            </section>

            <section class="main-content-hub view-hidden" id="profileView">
                <div class="content-header-bar">
                    <h1 class="welcome-banner">Manage Profile Matrix</h1>
                    <div class="header-action-controls">
                        <div class="datetime-capsule liveDisplayCapsule">DATE | Time</div>
                    </div>
                </div>

                <form id="profileUpdateForm" enctype="multipart/form-data">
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
                            <input type="file" id="avatarFileInput" name="profileImage" accept="image/png, image/jpeg, image/jpg">
                            <p class="upload-hint-caption">Accepts PNG or JPG.<br>Will replace local image stream allocation data flawlessly mapping output to <strong><%= currentUser %>.png</strong>.</p>
                        </div>
                        
                        <div class="profile-right-panel">
                            <div class="form-group">
                                <label class="profile-field-heading">System Registration Account</label>
                                <div class="profile-static-username">@<%= currentUser %> [FACULTY CORE ENGINE]</div>
                            </div>
                            <div class="form-group">
                                <label for="profileBioInput" class="profile-field-heading">Professional Biography Statement</label>
                                <textarea id="profileBioInput" name="userBio" placeholder="Introduce yourself to the student cohort! Map structural milestones, lab office timing frames, or academic domains..." required></textarea>
                            </div>
                            <div class="profile-actions-row">
                                <button type="submit" class="btn-submit save-profile-btn">Update Profile Registry</button>
                            </div>
                        </div>
                    </div>
                </form>
            </section>

        </main>

        <div class="modal-overlay" id="editCourseModal">
            <div class="modal-surface">
                <h3>Edit Course Details</h3>
                <p class="modal-bio-text">Update the banner image and course description displayed to students on their dashboard cards.</p>
                
                <form action="UpdateCourseServlet" method="POST">
                    <div class="form-group">
                        <label for="courseBanner">Course Banner URL</label>
                        <input type="text" id="courseBanner" name="courseBanner" placeholder="e.g., /images/banners/cs101.jpg" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="courseBio">Course Bio / Description</label>
                        <textarea id="courseBio" name="courseBio" rows="4" placeholder="Briefly describe this course..." required></textarea>
                    </div>
                    
                    <div class="modal-actions">
                        <button type="button" class="btn-cancel" id="closeEditCourseModalBtn">Cancel</button>
                        <button type="submit" class="btn-submit">Save Changes</button>
                    </div>
                </form>
            </div>
        </div>

        <div class="modal-overlay" id="taskModal">
            <div class="modal-surface">
                <h3>Create New Personal Task</h3>
                <form id="newTaskForm">
                    <div class="form-group">
                        <label for="taskTitle">Task Title</label>
                        <input type="text" id="taskTitle" placeholder="e.g., Check structural project submittals" required autocomplete="off">
                    </div>
                    <div class="form-group">
                        <label for="taskSubject">Tag/Subject Label</label>
                        <input type="text" id="taskSubject" placeholder="e.g., Grading, Personal, Faculty Meeting" required autocomplete="off">
                    </div>
                    <div class="form-group">
                        <label for="taskDescription">Short Details</label>
                        <textarea id="taskDescription" rows="3" placeholder="Context data log text parameters..." required></textarea>
                    </div>
                    <div class="form-group">
                        <label for="taskDeadline">Target Date / Note</label>
                        <input type="text" id="taskDeadline" placeholder="e.g., Monday Morning, May 25" required autocomplete="off">
                    </div>
                    <div class="modal-actions">
                        <button type="button" class="btn-cancel" id="closeModalBtn">Cancel</button>
                        <button type="submit" class="btn-submit">Save Task</button>
                    </div>
                </form>
            </div>
        </div>

        <div class="modal-overlay" id="reportModal">
            <div class="modal-surface report-modal-surface">
                <h3>Generate Faculty Activity Report</h3>
                <p class="modal-bio-text">Compute session tracking metrics, compile grade book submission timeline velocities, or build auditing summaries reached inside your course blocks.</p>
                <form id="generateReportForm">
                    <div class="form-row-split">
                        <div class="form-group">
                            <label for="reportStartTime">Start Date & Time</label>
                            <input type="datetime-local" id="reportStartTime" class="picker-btn" required onkeydown="return false" onclick="this.showPicker()">
                        </div>
                        <div class="form-group">
                            <label for="reportEndTime">End Date & Time</label>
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

        <div class="modal-overlay" id="supportModal">
            <div class="modal-surface support-modal-surface">
                <h3>Submit an Administration Ticket</h3>
                <p class="modal-bio-text">Encountered an infrastructure exception, roster registry mismatch, or require server schema update authorization? Submit your administrative tracking node details here.</p>
                <form id="supportTicketForm">
                    <div class="form-group">
                        <label for="ticketSubject">Subject Line</label>
                        <input type="text" id="ticketSubject" placeholder="e.g., Request registry database patch for student allocation list" required autocomplete="off">
                    </div>
                    <div class="form-group">
                        <label for="ticketMessage">Detailed Context</label>
                        <textarea id="ticketMessage" rows="5" placeholder="Include error logs, specific course module links, or precise context steps required to map the exception anomaly..." required></textarea>
                    </div>
                    <div class="modal-actions">
                        <button type="button" class="btn-cancel" id="closeSupportModalBtn">Cancel</button>
                        <button type="submit" class="btn-submit">Send Ticket</button>
                    </div>
                </form>
            </div>
        </div>
        
        <jsp:include page="footer.jsp"/>

        <script>
            // View Navigation Nodes Mapping Controls
            const menuDashboard = document.getElementById('menuDashboard');
            const menuTodo = document.getElementById('menuTodo');
            const menuReport = document.getElementById('menuReport');
            const menuSupport = document.getElementById('menuSupport');
            const menuProfile = document.getElementById('menuProfile');

            const dashboardView = document.getElementById('dashboardView');
            const todoView = document.getElementById('todoView');
            const courseWorkspaceView = document.getElementById('courseWorkspaceView');
            const profileView = document.getElementById('profileView');

            // Interactive Modal Nodes Architecture Mapping References
            const reportModal = document.getElementById('reportModal');
            const closeReportModalBtn = document.getElementById('closeReportModalBtn');
            const generateReportForm = document.getElementById('generateReportForm');

            const supportModal = document.getElementById('supportModal');
            const closeSupportModalBtn = document.getElementById('closeSupportModalBtn');
            const supportTicketForm = document.getElementById('supportTicketForm');

            // Edit Course Modal Mapping
            const editCourseModal = document.getElementById('editCourseModal');
            const openEditCourseModalBtn = document.getElementById('openEditCourseModalBtn');
            const closeEditCourseModalBtn = document.getElementById('closeEditCourseModalBtn');

            function clearAllActiveViews() {
                const navItems = document.querySelectorAll('.nav-item');
                navItems.forEach(item => item.classList.remove('active'));

                dashboardView.classList.add('view-hidden');
                todoView.classList.add('view-hidden');
                courseWorkspaceView.classList.add('view-hidden');
                profileView.classList.add('view-hidden');
            }

            // View Actions Route Listeners
            menuDashboard.addEventListener('click', function(e) {
                e.preventDefault(); clearAllActiveViews();
                menuDashboard.classList.add('active');
                dashboardView.classList.remove('view-hidden');
            });

            menuTodo.addEventListener('click', function(e) {
                e.preventDefault(); clearAllActiveViews();
                menuTodo.classList.add('active');
                todoView.classList.remove('view-hidden');
            });

            menuProfile.addEventListener('click', function(e) {
                e.preventDefault(); clearAllActiveViews();
                menuProfile.classList.add('active');
                profileView.classList.remove('view-hidden');
            });

            // Dialog Popups Engine Controls
            menuReport.addEventListener('click', function(e) {
                e.preventDefault();
                reportModal.classList.add('modal-visible');
            });

            closeReportModalBtn.addEventListener('click', () => {
                reportModal.classList.remove('modal-visible');
                generateReportForm.reset();
            });

            menuSupport.addEventListener('click', function(e) {
                e.preventDefault();
                supportModal.classList.add('modal-visible');
            });

            closeSupportModalBtn.addEventListener('click', () => {
                supportModal.classList.remove('modal-visible');
                supportTicketForm.reset();
            });

            // Edit Course Modal Listeners
            if (openEditCourseModalBtn) {
                openEditCourseModalBtn.addEventListener('click', function(e) {
                    e.preventDefault();
                    editCourseModal.classList.add('modal-visible');
                });
            }

            if (closeEditCourseModalBtn) {
                closeEditCourseModalBtn.addEventListener('click', () => {
                    editCourseModal.classList.remove('modal-visible');
                });
            }

            // Media Parsing Reader Event Setup
            const avatarFileInput = document.getElementById('avatarFileInput');
            const avatarDisplayFrame = document.getElementById('avatarDisplayFrame');
            const profileUpdateForm = document.getElementById('profileUpdateForm');

            avatarFileInput.addEventListener('change', function() {
                const uploadedFile = this.files[0];
                if (uploadedFile) {
                    const clientReader = new FileReader();
                    clientReader.onload = function(e) {
                        avatarDisplayFrame.src = e.target.result;
                    };
                    clientReader.readAsDataURL(uploadedFile);
                }
            });

            profileUpdateForm.addEventListener('submit', function(e) {
                e.preventDefault();
                alert("Profile configuration changes stored successfully into memory. Framework set for database commit operations!");
            });

            // Course Drilldown Tab Management Framework Engine
            const workspaceCourseCode = document.getElementById('workspaceCourseCode');
            const workspaceCourseTitle = document.getElementById('workspaceCourseTitle');
            const backToCoursesBtn = document.getElementById('backToCoursesBtn');

            function openCourseWorkspace(code, title) {
                clearAllActiveViews();
                menuDashboard.classList.add('active');
                workspaceCourseCode.textContent = code;
                workspaceCourseTitle.textContent = title;
                courseWorkspaceView.classList.remove('view-hidden');
            }

            backToCoursesBtn.addEventListener('click', function() {
                clearAllActiveViews();
                menuDashboard.classList.add('active');
                dashboardView.classList.remove('view-hidden');
            });

            function switchWorkspaceTab(tabId, buttonElement) {
                const tabButtons = document.querySelectorAll('.workspace-tab-btn');
                tabButtons.forEach(btn => btn.classList.remove('active-tab'));
                buttonElement.classList.add('active-tab');

                const workspacePanes = document.querySelectorAll('.workspace-pane-body');
                workspacePanes.forEach(pane => pane.classList.add('workspace-pane-hidden'));

                const targetedPane = document.getElementById(tabId);
                if (targetedPane) {
                    targetedPane.classList.remove('workspace-pane-hidden');
                }
            }
            
            // Task Matrix Scheduler Addition Script Logic
            const taskModal = document.getElementById('taskModal');
            const openModalBtn = document.getElementById('openModalBtn');
            const closeModalBtn = document.getElementById('closeModalBtn');
            const newTaskForm = document.getElementById('newTaskForm');
            const customTasksContainer = document.getElementById('customTasksContainer');
            const personalCount = document.getElementById('personalCount');
            const todoEmptyText = document.getElementById('todoEmptyText');

            let customTasksTotal = 0;

            if (openModalBtn) {
                openModalBtn.addEventListener('click', () => taskModal.classList.add('modal-visible'));
            }
            if (closeModalBtn) {
                closeModalBtn.addEventListener('click', () => {
                    taskModal.classList.remove('modal-visible');
                    newTaskForm.reset();
                });
            }

            newTaskForm.addEventListener('submit', function(e) {
                e.preventDefault();
                const title = document.getElementById('taskTitle').value;
                const subj = document.getElementById('taskSubject').value;
                const desc = document.getElementById('taskDescription').value;
                const meta = document.getElementById('taskDeadline').value;

                if(todoEmptyText) { todoEmptyText.remove(); }

                const taskCard = document.createElement('div');
                taskCard.className = 'task-card card-personal-item';
                taskCard.innerHTML = `
                    <span class="task-tag personal-tag" style="background: rgba(16, 185, 129, 0.15); color: #34d399; padding: 3px 8px; font-size: 0.7rem; border-radius: 8px;">\${subj}</span>
                    <h4 style="margin: 6px 0;">\${title}</h4>
                    <p class="task-desc" style="font-size: 0.8rem; color: #8a99ad;">\${desc}</p>
                    <div class="task-meta" style="font-size: 0.75rem; color: #ccd7e4;">📌 \${meta}</div>
                `;

                customTasksContainer.appendChild(taskCard);
                customTasksTotal++;
                personalCount.textContent = customTasksTotal;
                taskModal.classList.remove('modal-visible');
                newTaskForm.reset();
            });

            // Realtime clock rendering loop 
            function updateClockDisplay() {
                const clockCapsules = document.querySelectorAll('.liveDisplayCapsule');
                const now = new Date();
                const options = { year: 'numeric', month: 'short', day: '2-digit' };
                const dateStr = now.toLocaleDateString('en-US', options);
                const timeStr = now.toLocaleTimeString('en-US', { hour12: false, hour: '2-digit', minute:'2-digit' });
                
                clockCapsules.forEach(capsule => {
                    capsule.textContent = dateStr + " | " + timeStr;
                });
            }
            setInterval(updateClockDisplay, 1000);
            updateClockDisplay();

            // Interlocking background micro-interaction ripple layer accentuation
            document.addEventListener('click', function(e) {
                if(e.target.closest('input, select, button, a, textarea, .dashboard-module-card, .modal-surface')) return;
                let wave = document.createElement('div');
                wave.className = 'bg-water-ripple';
                wave.style.left = e.pageX + 'px';
                wave.style.top = e.pageY + 'px';
                document.body.appendChild(wave);
                setTimeout(() => wave.remove(), 1200);
            });
        </script>
    </body>
</html>