<%-- 
    Document   : studentDashboard
    Created on : 05 16, 26, 8:41:25 PM
    Author     : Arjianna Rane T. Elento
--%>

<%@page contentType="text/html" pageEncoding="UTF-8" errorPage="/error/error_session.jsp" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    HttpSession activeSession = request.getSession(false);
    
    if (activeSession == null || activeSession.getAttribute("role") == null || !"STUDENT".equals(activeSession.getAttribute("role"))) {
         if (activeSession != null) {
            activeSession.invalidate();
        }
        throw new exceptions.InvalidSessionException("Unauthorized access. Please login first.");
    }
    
    // Storing user attribute safely to inject into dynamic JS logic blocks
    String currentUser = (String) activeSession.getAttribute("user");
%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Student Dashboard</title>
        <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/student.css">
    </head>
    <body>
        <jsp:include page="header.jsp"/>
        
        <main class="dashboard-container">
            
            <aside class="sidebar-panel">
                <div class="menu-header">Overview</div>
                <nav class="nav-links">
                    <a href="#" id="menuDashboard" class="nav-item active">
                        <span class="nav-icon">📊</span> Dashboard
                    </a>
                    <a href="#" id="menuTodo" class="nav-item">
                        <span class="nav-icon">📝</span> To Do List
                    </a>
                    <a href="#" id="menuCourses" class="nav-item">
                        <span class="nav-icon">📚</span> My Courses
                    </a>
                    <a href="#" id="menuGrades" class="nav-item">
                        <span class="nav-icon">🏅</span> Grades
                    </a>
                    <a href="#" id="menuReport" class="nav-item">
                        <span class="nav-icon">📉</span> Generate Report
                    </a>
                    <a href="#" id="menuSupport" class="nav-item">
                        <span class="nav-icon">🤝</span> Customer Support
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
                    <h1 class="welcome-banner">Welcome, <%= currentUser %>!</h1>
                    <div class="header-action-controls">
                        <div class="dropdown-wrapper">
                            <select class="semester-select">
                                <option value="" disabled selected>Select Semester</option>
                                <option value="1">1st Semester</option>
                                <option value="2">2nd Semester</option>
                            </select>
                        </div>
                        <div class="datetime-capsule liveDisplayCapsule">DATE | Time</div>
                    </div>
                </div>
                
                <div class="dashboard-module-card border-top-curve">
                    <h3 class="card-title">TO DO [ Assignment Due Dates ]</h3>
                    <p class="card-subtitle">Due Today, Assigned, Missing</p>
                    <div class="module-placeholder-content"></div>
                </div>
                
                <div class="dashboard-module-card">
                    <h3 class="card-title">ANNOUNCEMENTS</h3>
                    <p class="card-subtitle">[Course - Announcement - Professor]</p>
                    <div class="module-placeholder-content"></div>
                </div>
            </section>

            <section class="main-content-hub view-hidden" id="todoView">
                <div class="content-header-bar">
                    <h1 class="welcome-banner">My To Do List</h1>
                    <div class="header-action-controls">
                        <button type="button" class="add-task-trigger" id="openModalBtn">＋ Add Task</button>
                        <div class="datetime-capsule liveDisplayCapsule">DATE | Time</div>
                    </div>
                </div>

                <div class="todo-board-matrix">
                    <div class="todo-column col-due-today">
                        <div class="column-header"><span class="indicator-dot"></span> Due Today <span class="task-count">0</span></div>
                        <div class="todo-task-container"><div class="todo-empty-state">No tasks due today.</div></div>
                    </div>
                    <div class="todo-column col-assigned">
                        <div class="column-header"><span class="indicator-dot"></span> Assigned <span class="task-count">0</span></div>
                        <div class="todo-task-container"><div class="todo-empty-state">No assigned tasks.</div></div>
                    </div>
                    <div class="todo-column col-missing">
                        <div class="column-header"><span class="indicator-dot"></span> Missing <span class="task-count">0</span></div>
                        <div class="todo-task-container"><div class="todo-empty-state">No missing assignments.</div></div>
                    </div>
                    <div class="todo-column col-custom">
                        <div class="column-header"><span class="indicator-dot"></span> Personal Tasks <span class="task-count" id="personalCount">0</span></div>
                        <div class="todo-task-container" id="customTasksContainer">
                            <div class="todo-empty-state" id="todoEmptyText">No personal tasks yet.</div>
                        </div>
                    </div>
                </div>
            </section>

            <section class="main-content-hub view-hidden" id="coursesView">
                <div class="content-header-bar">
                    <h1 class="welcome-banner">My Enrolled Courses</h1>
                    <div class="header-action-controls">
                        <div class="datetime-capsule liveDisplayCapsule">DATE | Time</div>
                    </div>
                </div>

                <div class="courses-grid-matrix" id="coursesGridContainer">
                    <div class="courses-empty-state">
                        <h4>No Enrolled Courses Found</h4>
                        <p>Your curriculum courses and active sections will display here once synchronized with the database registry backend.</p>
                    </div>
                </div>
            </section>

            <section class="main-content-hub view-hidden" id="courseWorkspaceView">
                <div class="course-workspace-header-card">
                    <button type="button" class="course-back-btn" id="backToCoursesBtn">⬅ Back to Courses</button>
                    <div class="course-header-meta">
                        <span class="course-code-badge" id="workspaceCourseCode">CODE</span>
                        <h1 class="workspace-course-title" id="workspaceCourseTitle">Selected Course Title</h1>
                    </div>
                </div>

                <div class="course-workspace-tab-bar">
                    <button class="workspace-tab-btn active-tab" onclick="switchWorkspaceTab('modulesTab', this)">📂 View Modules</button>
                    <button class="workspace-tab-btn" onclick="switchWorkspaceTab('assignmentsTab', this)">📝 View & Pass Assignments</button>
                    <button class="workspace-tab-btn" onclick="switchWorkspaceTab('announcementsTab', this)">📢 View Announcements</button>
                    <button class="workspace-tab-btn" onclick="switchWorkspaceTab('courseGradesTab', this)">🏅 View Grades</button>
                </div>

                <div class="workspace-pane-body" id="modulesTab">
                    <div class="pane-empty-state">
                        <h4>No Learning Modules Uploaded Yet</h4>
                        <p>When files or lectures are shared by your professor, they will appear dynamically in this segment framework block.</p>
                    </div>
                </div>

                <div class="workspace-pane-body workspace-pane-hidden" id="assignmentsTab">
                    <div class="pane-empty-state">
                        <h4>No Active Tasks Found</h4>
                        <p>Assignments and assessment portals will deploy here. You will be able to upload, evaluate, and submit files directly through this dashboard window.</p>
                    </div>
                </div>

                <div class="workspace-pane-body workspace-pane-hidden" id="announcementsTab">
                    <div class="pane-empty-state">
                        <h4>Broadcast Feeds Empty</h4>
                        <p>Course notifications, meeting schedules, and priority statements from your instructor will compile right here.</p>
                    </div>
                </div>

                <div class="workspace-pane-body workspace-pane-hidden" id="courseGradesTab">
                    <div class="pane-empty-state">
                        <h4>No Grade Data Available</h4>
                        <p>Your performance metrics, assignment scores, and final remarks for this specific course will appear here once published by your professor.</p>
                    </div>
                </div>
            </section>

            <section class="main-content-hub view-hidden" id="gradesView">
                <div class="content-header-bar">
                    <h1 class="welcome-banner">My Grades</h1>
                    <div class="header-action-controls">
                        <div class="dropdown-wrapper">
                            <select class="semester-select" id="gradesTermSelect">
                                <option value="" disabled selected>Select Semester</option>
                                <option value="2026-1">1st Sem - AY 2025-2026</option>
                                <option value="2025-2">2nd Sem - AY 2024-2025</option>
                            </select>
                        </div>
                        <div class="datetime-capsule liveDisplayCapsule">DATE | Time</div>
                    </div>
                </div>

                <div class="grades-stats-row">
                    <div class="stat-card">
                        <span class="stat-label">Term GPA</span>
                        <span class="stat-value">--</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Units Completed</span>
                        <span class="stat-value">--</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Academic Status</span>
                        <span class="stat-value status-pending">Pending</span>
                    </div>
                </div>

                <div class="grades-table-container">
                    <table class="grades-matrix">
                        <thead>
                            <tr>
                                <th>Course Code</th>
                                <th>Course Title</th>
                                <th class="col-center">Units</th>
                                <th class="col-center">Midterm</th>
                                <th class="col-center">Final</th>
                                <th>Remarks</th>
                            </tr>
                        </thead>
                        <tbody id="gradesTableBody">
                            <tr>
                                <td colspan="6" class="table-empty-state">
                                    <div class="courses-empty-state">
                                        <h4>No Grades Published Yet</h4>
                                        <p>Select a semester from the dropdown above. Your academic records will populate here once synchronized.</p>
                                    </div>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </section>
            
            <section class="main-content-hub view-hidden" id="profileView">
                <div class="content-header-bar">
                    <h1 class="welcome-banner">Manage Profile</h1>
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
            </section>

        </main>

        <div class="modal-overlay" id="taskModal">
            <div class="modal-surface">
                <h3>Create New Personal Task</h3>
                <form id="newTaskForm">
                    <div class="form-group">
                        <label for="taskTitle">Task Title</label>
                        <input type="text" id="taskTitle" placeholder="e.g., Study for midterm exam" required autocomplete="off">
                    </div>
                    <div class="form-group">
                        <label for="taskSubject">Tag/Subject Label</label>
                        <input type="text" id="taskSubject" placeholder="e.g., Personal, IT 312, General" required autocomplete="off">
                    </div>
                    <div class="form-group">
                        <label for="taskDescription">Short Details</label>
                        <textarea id="taskDescription" rows="3" placeholder="Write context information here..." required></textarea>
                    </div>
                    <div class="form-group">
                        <label for="taskDeadline">Target Date / Note</label>
                        <input type="text" id="taskDeadline" placeholder="e.g., Tomorrow, Sunday, May 24" required autocomplete="off">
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
                <h3>Generate Activity Report</h3>
                <p class="modal-bio-text">This is a time-bound report of self's activity. Compiling these parameters will compute task velocities, active session logs, and system checkpoints reached within your chosen scope.</p>
                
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
                <p class="modal-bio-text">Encountered a technical bug or noticed you are missing a designated course section? File a ticket below and the administration team will investigate your request registry updates.</p>
                
                <form id="supportTicketForm">
                    <div class="form-group">
                        <label for="ticketSubject">Subject Line</label>
                        <input type="text" id="ticketSubject" placeholder="e.g., Missing section assignment for IT 312" required autocomplete="off">
                    </div>
                    <div class="form-group">
                        <label for="ticketMessage">Detailed Context</label>
                        <textarea id="ticketMessage" rows="5" placeholder="Provide specific course codes, descriptions, or precise steps needed to recreate the bug..." required></textarea>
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
            // View Switching Router Engine Node References
            const menuDashboard = document.getElementById('menuDashboard');
            const menuTodo = document.getElementById('menuTodo');
            const menuCourses = document.getElementById('menuCourses');
            const menuGrades = document.getElementById('menuGrades');
            const menuReport = document.getElementById('menuReport');
            const menuSupport = document.getElementById('menuSupport');
            const menuProfile = document.getElementById('menuProfile');

            const dashboardView = document.getElementById('dashboardView');
            const todoView = document.getElementById('todoView');
            const coursesView = document.getElementById('coursesView');
            const courseWorkspaceView = document.getElementById('courseWorkspaceView');
            const gradesView = document.getElementById('gradesView');
            const profileView = document.getElementById('profileView');

            // Overlay Modal Layer Window References
            const reportModal = document.getElementById('reportModal');
            const closeReportModalBtn = document.getElementById('closeReportModalBtn');
            const generateReportForm = document.getElementById('generateReportForm');

            const supportModal = document.getElementById('supportModal');
            const closeSupportModalBtn = document.getElementById('closeSupportModalBtn');
            const supportTicketForm = document.getElementById('supportTicketForm');

            function clearAllActiveViews() {
                const navItems = document.querySelectorAll('.nav-item');
                navItems.forEach(item => item.classList.remove('active'));

                dashboardView.classList.add('view-hidden');
                todoView.classList.add('view-hidden');
                coursesView.classList.add('view-hidden');
                courseWorkspaceView.classList.add('view-hidden');
                gradesView.classList.add('view-hidden');
                profileView.classList.add('view-hidden');
            }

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

            menuCourses.addEventListener('click', function(e) {
                e.preventDefault(); clearAllActiveViews();
                menuCourses.classList.add('active');
                coursesView.classList.remove('view-hidden');
            });

            menuGrades.addEventListener('click', function(e) {
                e.preventDefault(); clearAllActiveViews();
                menuGrades.classList.add('active');
                gradesView.classList.remove('view-hidden');
            });

            // Profile View Activation Router Link Setup
            menuProfile.addEventListener('click', function(e) {
                e.preventDefault(); clearAllActiveViews();
                menuProfile.classList.add('active');
                profileView.classList.remove('view-hidden');
            });

            // Report Trigger Node Controls
            menuReport.addEventListener('click', function(e) {
                e.preventDefault();
                reportModal.classList.add('modal-visible');
            });

            closeReportModalBtn.addEventListener('click', () => {
                reportModal.classList.remove('modal-visible');
                generateReportForm.reset();
            });

            generateReportForm.addEventListener('submit', function(e) {
                e.preventDefault();
                reportModal.classList.remove('modal-visible');
                generateReportForm.reset();
            });

            // Customer Support Ticket Action Controls
            menuSupport.addEventListener('click', function(e) {
                e.preventDefault();
                supportModal.classList.add('modal-visible');
            });

            closeSupportModalBtn.addEventListener('click', () => {
                supportModal.classList.remove('modal-visible');
                supportTicketForm.reset();
            });

            supportTicketForm.addEventListener('submit', function(e) {
                e.preventDefault();
                supportModal.classList.remove('modal-visible');
                supportTicketForm.reset();
            });

            // Profile Media Preview Runtime Process Engine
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
                // Safe architectural empty layout endpoint block ready for async database bio updates later
                alert("Profile changes captured locally. Data structured ready for database sync!");
            });

            // Course Drilldown Navigation Actions
            const workspaceCourseCode = document.getElementById('workspaceCourseCode');
            const workspaceCourseTitle = document.getElementById('workspaceCourseTitle');
            const backToCoursesBtn = document.getElementById('backToCoursesBtn');

            function openCourseWorkspace(code, title) {
                clearAllActiveViews();
                menuCourses.classList.add('active');
                workspaceCourseCode.textContent = code;
                workspaceCourseTitle.textContent = title;
                courseWorkspaceView.classList.remove('view-hidden');
            }

            backToCoursesBtn.addEventListener('click', function() {
                clearAllActiveViews();
                menuCourses.classList.add('active');
                coursesView.classList.remove('view-hidden');
            });

            // Inner Course Workspace Tab Switching Controller
            function switchWorkspaceTab(tabId, buttonElement) {
                const tabButtons = document.querySelectorAll('.workspace-tab-btn');
                tabButtons.forEach(btn => btn.classList.remove('active-tab'));
                
                const tabPanes = document.querySelectorAll('.workspace-pane-body');
                tabPanes.forEach(pane => pane.classList.add('workspace-pane-hidden'));
                
                buttonElement.classList.add('active-tab');
                document.getElementById(tabId).classList.remove('workspace-pane-hidden');
            }

            // Task Creation Processing Logic Elements
            const taskModal = document.getElementById('taskModal');
            const openModalBtn = document.getElementById('openModalBtn');
            const closeModalBtn = document.getElementById('closeModalBtn');
            const newTaskForm = document.getElementById('newTaskForm');
            const customTasksContainer = document.getElementById('customTasksContainer');
            const personalCount = document.getElementById('personalCount');
            const todoEmptyText = document.getElementById('todoEmptyText');

            let customTasksTotal = 0;

            openModalBtn.addEventListener('click', () => taskModal.classList.add('modal-visible'));
            closeModalBtn.addEventListener('click', () => {
                taskModal.classList.remove('modal-visible');
                newTaskForm.reset();
            });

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
                    <span class="task-tag personal-tag">\${subj}</span>
                    <h4>\${title}</h4>
                    <p class="task-desc">\${desc}</p>
                    <div class="task-meta">📌 \${meta}</div>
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

            // Interlocking body interaction layer
            document.addEventListener('click', function(e) {
                if(e.target.closest('input, select, button, a, textarea, .course-glass-card')) return;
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