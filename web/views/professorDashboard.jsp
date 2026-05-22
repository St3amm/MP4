<%-- 
    Document   : professorDashboard
    Created on : 05 22, 26, 12:45:00 AM
    Author     : Arjianna Rane T. Elento
--%>

<%@page contentType="text/html" pageEncoding="UTF-8" errorPage="/error/error_session.jsp" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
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
                    <a href="${pageContext.request.contextPath}/ReportServlet?type=personal" id="menuReport" class="nav-item">
                        <span class="nav-icon">📉</span> Generate Personal Record
                    </a>
                    <a href="#" id="menuSupport" class="nav-item">
                        <span class="nav-icon">🤝</span> Ticket Sending
                    </a>
                </nav>

                <div class="profile-anchor-wrapper">
                    <a href="#" id="menuProfile" class="nav-item profile-link">
                        <img src="${pageContext.request.contextPath}/images/uploads/default_avatar.png" alt="Profile" class="profile-avatar">
                        <span class="profile-text"><%= currentUser%></span>
                    </a>
                </div>
            </aside>

            <section class="main-content-hub" id="dashboardView">
                <div class="content-header-bar">
                    <h1 class="welcome-banner">Welcome Back, Professor <%= currentUser%>!</h1>
                    <div class="header-action-controls">
                        <div class="datetime-capsule liveDisplayCapsule">DATE | Time</div>
                    </div>
                </div>

                <div class="courses-grid-matrix">
                    <c:choose>
                        <c:when test="${not empty managedCourses}">
                            <c:forEach var="course" items="${managedCourses}">
                                <div class="dashboard-module-card border-top-curve" style="cursor: pointer;"
                                     onclick="openCourseWorkspace('${course.courseCode}', '${course.courseName}')">

                                    <div style="display: flex; justify-content: space-between; align-items: flex-start;">
                                        <div>
                                            <span class="course-code-badge">${course.courseCode}</span>
                                            <h3 class="card-title" style="margin-top: 10px;">${course.courseName}</h3>
                                            <p class="card-subtitle">${course.description}</p>
                                        </div>
                                    </div>

                                    <div class="module-placeholder-content" style="margin-top: 15px; border-top: 1px solid rgba(255, 255, 255, 0.08); padding-top: 10px; font-size: 13px; color: #cbd5e4; background: transparent; border: none;">
                                        <strong>Active Roster:</strong> ${course.studentCount} Students Enrolled <br>
                                    </div>

                                </div>
                            </c:forEach>
                        </c:when>

                        <c:otherwise>
                            <div style="padding: 20px; color: #cbd5e4;">
                                No courses are currently assigned to your faculty profile.
                            </div>
                        </c:otherwise>
                    </c:choose>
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
                    <button class="workspace-tab-btn" onclick="switchWorkspaceTab('assignmentsTab', this)">✏️ Assignments</button>
                    <button class="workspace-tab-btn" onclick="switchWorkspaceTab('gradingTab', this)">🏅 Grade Students</button>
                    <button class="workspace-tab-btn" onclick="switchWorkspaceTab('announcementsTab', this)">📢 Announcements</button>
                    <button class="workspace-tab-btn" onclick="switchWorkspaceTab('logsTab', this)">📜 Student Activity Logs</button>
                </div>

                <div class="workspace-pane-body" id="rosterTab">
                    <div class="dashboard-module-card" style="box-shadow: none; border: 1px solid rgba(255, 255, 255, 0.08); margin-top: 15px;">
                        <h3 class="card-title">Enroll Students to this Course</h3>
                        <div style="display: flex; gap: 10px; margin: 15px 0;">
                            <input type="text" id="studentSearchEnroll" placeholder="Search by System Student ID or Registration Username..." style="flex: 1; padding: 10px; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 6px; background: rgba(0, 0, 0, 0.2); color: #fff;">
                            <button type="button" class="add-task-trigger" style="margin: 0;">➕ Enroll Student</button>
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
                        <h3 class="card-title">Upload Module</h3>
                        <form id="moduleUploadForm" enctype="multipart/form-data" style="margin: 15px 0; padding: 20px; border: 2px dashed rgba(255, 255, 255, 0.2); text-align: center; border-radius: 8px;">

                            <input type="hidden" name="courseCode" id="hiddenCourseCodeForModules">

                            <input type="file" name="file" id="moduleFile" style="margin-bottom: 10px;" required><br>

                            <input type="text" name="moduleTitle" placeholder="Module Title Label (e.g., Module 1: Servlets)" style="width: 80%; padding: 8px; margin: 10px 0; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 4px; background: rgba(0,0,0,0.2); color: white;" required><br>

                            <input type="text" name="moduleDescription" placeholder="Optional Description" style="width: 80%; padding: 8px; margin: 10px 0; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 4px; background: rgba(0,0,0,0.2); color: white;"><br>

                            <button type="submit" class="btn-submit" style="margin-top: 5px;">Upload</button>
                        </form>
                    </div>

                    <div class="dashboard-module-card" style="margin-top:20px;">
                        <h3 class="card-title">Deployed Modules</h3>
                        <table class="grades-matrix">
                            <thead>
                                <tr>
                                    <th>Title</th>
                                    <th>File</th>
                                    <th>Uploaded</th>
                                    <th class="col-center">Actions</th>
                                </tr>
                            </thead>
                            <tbody id="modulesTableBody">
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="workspace-pane-body workspace-pane-hidden" id="assignmentsTab">

                    <div class="dashboard-module-card" style="box-shadow: none; border: 1px solid rgba(255, 255, 255, 0.08); margin-top: 15px;">
                        <h3 class="card-title">Create an Assignment</h3>
                        <form id="assignmentDeployForm" action="${pageContext.request.contextPath}/CreateAssignmentServlet" method="POST" style="margin-top: 15px; border-bottom: 1px solid rgba(255, 255, 255, 0.08); padding-bottom: 20px;">
                            <input type="hidden" name="courseCode" id="hiddenCourseCodeField">
                            <div class="form-row-split" style="display: flex; gap: 15px; margin-bottom: 10px;">
                                <input type="text" name="assignmentTitle" placeholder="Assignment Title" style="flex: 1; padding: 8px; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 4px; background: rgba(0,0,0,0.2); color: white;" required>
                                <input type="datetime-local" name="deadline" style="flex: 1; padding: 8px; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 4px; background: rgba(0,0,0,0.2); color: white;" required>
                            </div>
                            <textarea name="description" placeholder="Write description..." style="width: 100%; padding: 10px; min-height: 60px; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 4px; margin-bottom: 10px; background: rgba(0,0,0,0.2); color: white;" required></textarea>
                            <button type="submit" class="add-task-trigger" style="margin: 0;">🚀 Initialize Submission Window</button>
                        </form>
                    </div>

                    <div id="assignmentsListContainer" class="dashboard-module-card" style="margin-top:20px;">
                        <h3 class="card-title">Deployed Assignments</h3>
                        <table class="grades-matrix">
                            <thead><tr><th>Title</th><th>Deadline</th><th>Description</th><th class="col-center">Actions</th></tr></thead>
                            <tbody id="assignmentsTableBody"></tbody>
                        </table>
                    </div>
                </div>

                <div class="workspace-pane-body workspace-pane-hidden" id="gradingTab">
                    <div class="dashboard-module-card" style="box-shadow: none; border: 1px solid rgba(255, 255, 255, 0.08); margin-top: 15px;">
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px;">
                            <h3 class="card-title" style="margin: 0;">Student Grading</h3>
                            <div style="display: flex; align-items: center; gap: 10px;">
                                <label style="font-size: 13px; color: #cbd5e4;">Semester:</label>
                                <select id="semesterFilter"
                                    style="padding: 6px 12px; border-radius: 6px; border: 1px solid rgba(255,255,255,0.1);
                                           background: rgba(0,0,0,0.3); color: white; font-size: 13px; cursor: pointer;">
                                    <option value="1st">1st Semester</option>
                                    <option value="2nd">2nd Semester</option>
                                    <option value="Summer">Summer</option>
                                </select>
                            </div>
                        </div>
                        <table class="grades-matrix">
                            <thead>
                                <tr>
                                    <th>Student</th>
                                    <th class="col-center">Prelim</th>
                                    <th class="col-center">Final</th>
                                    <th>Remarks</th>
                                    <th class="col-center">Commit Changes</th>
                                </tr>
                            </thead>
                            <tbody id="gradingTableBody">
                                <tr><td colspan="5" style="text-align:center; padding:20px; color:#cbd5e4;">
                                    Select a course to load the grade book.
                                </td></tr>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="workspace-pane-body workspace-pane-hidden" id="announcementsTab">
                    <div class="dashboard-module-card" style="box-shadow: none; border: 1px solid rgba(255, 255, 255, 0.08); margin-top: 15px;">
                        <h3 class="card-title">Post Announcement</h3>
                        <form id="announcementForm" style="margin-top: 15px;">
                            <textarea placeholder="Write urgent statements, course news updates, or scheduling variations here..." style="width: 100%; min-height: 100px; padding: 12px; border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 6px; background: rgba(0,0,0,0.2); color: white;" required></textarea>
                            <button type="submit" class="btn-submit" style="margin-top: 10px; padding: 10px 25px;">Post</button>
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
                    <h1 class="welcome-banner">Manage Profile</h1>
                    <div class="header-action-controls">
                        <div class="datetime-capsule liveDisplayCapsule">DATE | Time</div>
                    </div>
                </div>

                <form id="profileUpdateForm" enctype="multipart/form-data">
                    <div class="profile-card-layout">
                        <div class="profile-left-panel">
                            <div class="avatar-preview-wrapper">
                                <img src="${pageContext.request.contextPath}/images/uploads/<%= currentUser%>.png" 
                                     onerror="this.onerror=null; this.src='${pageContext.request.contextPath}/images/uploads/default_avatar.png';" 
                                     alt="Profile Avatar" 
                                     id="avatarDisplayFrame">
                                <label for="avatarFileInput" class="avatar-edit-overlay">
                                    <span>📸 Change Photo</span>
                                </label>
                            </div>
                            <input type="file" id="avatarFileInput" name="profileImage" accept="image/png, image/jpeg, image/jpg">
                            <p class="upload-hint-caption">Accepts PNG or JPG.<br>Will replace local image stream allocation data flawlessly mapping output to <strong><%= currentUser%>.png</strong>.</p>
                        </div>

                        <div class="profile-right-panel">
                            <div class="form-group">
                                <label class="profile-field-heading">System Registration Account</label>
                                <div class="profile-static-username">@<%= currentUser%></div>
                            </div>
                            <div class="form-group">
                                <label for="profileBioInput" class="profile-field-heading">Account Bio</label>
                                <textarea id="profileBioInput" name="userBio" placeholder="Introduce yourself to the student cohort! Map structural milestones, lab office timing frames, or academic domains..." required></textarea>
                            </div>
                            <div class="profile-actions-row">
                                <button type="submit" class="btn-submit save-profile-btn">Update Profile</button>
                            </div>
                        </div>
                    </div>
                </form>
            </section>

        </main>

        <div class="modal-overlay" id="editCourseModal">
            <div class="modal-surface">
                <h3>Edit Course Profile</h3>
                <p class="modal-bio-text">Update the course description displayed to students on their dashboard cards.</p>

                <form id="editCourseForm">
                    <input type="hidden" id="editCourseCode" name="courseCode">

                    <div class="form-group">
                        <label for="courseBio">Course Description</label>
                        <textarea id="courseBio" name="courseBio" rows="4"
                            placeholder="Briefly describe this course..." required></textarea>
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
                            
        <div class="modal-overlay" id="submissionsModal">
            <div class="modal-surface" style="max-width: 750px; width: 90%;">
                <h3 id="submissionsModalTitle">Submissions</h3>
                <p class="modal-bio-text">Student file submissions for this assignment.</p>

                <div style="overflow-x: auto; margin-top: 15px;">
                    <table class="grades-matrix">
                        <thead>
                            <tr>
                                <th>Student</th>
                                <th>Submitted At</th>
                                <th>File</th>
                                <th>Grade / Remarks</th>
                                <th class="col-center">Action</th>
                            </tr>
                        </thead>
                        <tbody id="submissionsTableBody">
                        </tbody>
                    </table>
                </div>

                <div class="modal-actions" style="margin-top: 20px;">
                    <button type="button" class="btn-cancel" id="closeSubmissionsModalBtn">Close</button>
                </div>
            </div>
        </div>                    

        <jsp:include page="footer.jsp"/>

        <script>
            window.onload = function() {
                const urlParams = new URLSearchParams(window.location.search);
                if (urlParams.has('status')) {
                    alert("Assignment " + urlParams.get('status') + "fully deployed!");
                }
            };
            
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
            menuDashboard.addEventListener('click', function (e) {
                e.preventDefault();
                clearAllActiveViews();
                menuDashboard.classList.add('active');
                dashboardView.classList.remove('view-hidden');
            });

            menuTodo.addEventListener('click', function (e) {
                e.preventDefault();
                clearAllActiveViews();
                menuTodo.classList.add('active');
                todoView.classList.remove('view-hidden');
            });

            menuProfile.addEventListener('click', function (e) {
                e.preventDefault();
                clearAllActiveViews();
                menuProfile.classList.add('active');
                profileView.classList.remove('view-hidden');
            });

            // Dialog Popups Engine Controls
            menuReport.addEventListener('click', function (e) {
                e.preventDefault();
                reportModal.classList.add('modal-visible');
            });

            closeReportModalBtn.addEventListener('click', () => {
                reportModal.classList.remove('modal-visible');
                generateReportForm.reset();
            });

            menuSupport.addEventListener('click', function (e) {
                e.preventDefault();
                supportModal.classList.add('modal-visible');
            });

            closeSupportModalBtn.addEventListener('click', () => {
                supportModal.classList.remove('modal-visible');
                supportTicketForm.reset();
            });

           // Edit Course Modal Listeners
            if (openEditCourseModalBtn) {
                openEditCourseModalBtn.addEventListener('click', function (e) {
                    e.preventDefault();
                    const courseCode = document.getElementById('workspaceCourseCode').textContent;
                    document.getElementById('editCourseCode').value = courseCode;

                    // Pre-fill existing description via API
                    fetch(`${pageContext.request.contextPath}/CourseAPIServlet`, {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                        body: 'action=fetchCourseDetails&courseCode=' + encodeURIComponent(courseCode)
                    })
                    .then(r => r.json())
                    .then(data => {
                        if (data.description) {
                            document.getElementById('courseBio').value = data.description;
                        }
                    })
                    .catch(() => {}); // silently ignore prefill failure

                    editCourseModal.classList.add('modal-visible');
                });
            }

            if (closeEditCourseModalBtn) {
                closeEditCourseModalBtn.addEventListener('click', () => {
                    editCourseModal.classList.remove('modal-visible');
                    document.getElementById('editCourseForm').reset();
                });
            }

            document.getElementById('editCourseForm').addEventListener('submit', function(e) {
                e.preventDefault();
                const courseCode = document.getElementById('editCourseCode').value;
                const courseBio  = document.getElementById('courseBio').value;

                fetch(`${pageContext.request.contextPath}/CourseAPIServlet`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: 'action=updateCourse&courseCode=' + encodeURIComponent(courseCode)
                        + '&description=' + encodeURIComponent(courseBio)
                })
                .then(r => r.json())
                .then(data => {
                    if (data.success) {
                        alert('Course profile updated successfully.');
                        editCourseModal.classList.remove('modal-visible');
                        this.reset();
                        // Refresh the description shown in the workspace header if displayed
                    } else {
                        alert('Update failed. Please try again.');
                    }
                })
                .catch(err => console.error('Update error:', err));
            });
            
            // Intercept assignment form — submit via AJAX instead of full page reload
            document.getElementById('assignmentDeployForm').addEventListener('submit', function(e) {
                e.preventDefault();

                const courseCode = document.getElementById('hiddenCourseCodeField').value;
                const formData = new URLSearchParams();
                formData.append('courseCode', courseCode);
                formData.append('assignmentTitle', this.querySelector('[name="assignmentTitle"]').value);
                formData.append('deadline', this.querySelector('[name="deadline"]').value);
                formData.append('description', this.querySelector('[name="description"]').value);

                fetch('${pageContext.request.contextPath}/CreateAssignmentServlet', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: formData.toString()
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        this.reset();
                        loadAssignments(courseCode);
                    } else {
                        alert('Assignment deployment failed.');
                    }
                })
                .catch(err => console.error('Assignment submit error:', err));
            });

            // Media Parsing Reader Event Setup
            const avatarFileInput = document.getElementById('avatarFileInput');
            const avatarDisplayFrame = document.getElementById('avatarDisplayFrame');
            const profileUpdateForm = document.getElementById('profileUpdateForm');

            avatarFileInput.addEventListener('change', function () {
                const uploadedFile = this.files[0];
                if (uploadedFile) {
                    const clientReader = new FileReader();
                    clientReader.onload = function (e) {
                        avatarDisplayFrame.src = e.target.result;
                    };
                    clientReader.readAsDataURL(uploadedFile);
                }
            });

            profileUpdateForm.addEventListener('submit', function (e) {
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
                document.getElementById('hiddenCourseCodeField').value = code;
                document.getElementById('hiddenCourseCodeForModules').value = code;
                courseWorkspaceView.classList.remove('view-hidden');
                loadRoster(code);
                loadAssignments(code);
                loadModules(code);
                loadGrades(code);
            }

            backToCoursesBtn.addEventListener('click', function () {
                clearAllActiveViews();
                menuDashboard.classList.add('active');
                dashboardView.classList.remove('view-hidden');
            });

           // --- MODULE MANAGEMENT ENGINE ---

            // Intercept Module Upload Form
            document.getElementById('moduleUploadForm').addEventListener('submit', function(e) {
                e.preventDefault(); // Stop standard HTML submission

                const formData = new FormData(this); // Packages file + text inputs perfectly
                const submitBtn = this.querySelector('button[type="submit"]');
                submitBtn.textContent = "Uploading...";
                submitBtn.disabled = true;

                fetch('${pageContext.request.contextPath}/UploadModuleServlet', {
                    method: 'POST',
                    body: formData // No Content-Type header needed for FormData!
                })
                .then(response => response.json())
                .then(data => {
                    submitBtn.textContent = "Upload";
                    submitBtn.disabled = false;

                    if (data.success) {
                        alert(data.message);
                        this.reset(); // Clear form
                        loadModules(document.getElementById('hiddenCourseCodeForModules').value); // Refresh table
                    } else {
                        alert("Upload failed: " + data.message);
                    }
                })
                .catch(err => {
                    submitBtn.textContent = "Upload";
                    submitBtn.disabled = false;
                    console.error("Upload error:", err);
                    alert("A network error occurred.");
                });
            });

            // Fetch and display modules
            // Fetch and display modules
            function loadModules(courseCode) {
                const tbody = document.getElementById("modulesTableBody");
                if (!tbody) return;

                tbody.innerHTML = "<tr><td colspan='4' style='text-align:center;'>Loading modules...</td></tr>";

                fetch("${pageContext.request.contextPath}/ModuleAPIServlet", {
                    method: "POST",
                    headers: { "Content-Type": "application/x-www-form-urlencoded" },
                    body: "action=fetchModules&courseCode=" + encodeURIComponent(courseCode)
                })
                .then(res => res.json())
                .then(data => {
                    tbody.innerHTML = "";
                    if (data.length === 0) {
                        tbody.innerHTML = "<tr><td colspan='4' style='text-align:center; padding:20px; color:#cbd5e4;'>No modules deployed yet.</td></tr>";
                        return;
                    }
                    data.forEach(m => {
                        // The servlet will receive m.filePath as the 'file' parameter
                        tbody.innerHTML += `<tr>
                            <td><strong>\${m.title}</strong><br><span style="font-size:11px; color:#8a99ad;">\${m.description}</span></td>
                            <td>
                                <a href="${pageContext.request.contextPath}/DownloadFileServlet?file=\${encodeURIComponent(m.filePath)}" 
                                   style="color:#60a5fa; text-decoration:underline; font-size:13px;">
                                    📎 \${m.fileName}
                                </a>
                            </td>
                            <td style="font-size:12px; color:#cbd5e4;">\${m.uploadedAt}</td>
                            <td class="col-center">
                                <button class="btn-cancel" onclick="deleteModule('\${m.id}')" style="padding:4px 10px; font-size:11px; margin:0;">
                                    🗑 Delete
                                </button>
                            </td>
                        </tr>`;
                    });
                })
                .catch(err => console.error("Module fetch error:", err));
            }

            // Delete Module
            window.deleteModule = function(moduleId) {
                if (!confirm("Are you sure you want to permanently delete this module?")) return;

                const courseCode = document.getElementById('hiddenCourseCodeForModules').value;

                fetch("${pageContext.request.contextPath}/ModuleAPIServlet", {
                    method: "POST",
                    headers: { "Content-Type": "application/x-www-form-urlencoded" },
                    body: "action=deleteModule&moduleId=" + encodeURIComponent(moduleId)
                })
                .then(res => res.json())
                .then(data => {
                    if (data.success) {
                        loadModules(courseCode); // Refresh list
                    } else {
                        alert("Failed to delete module.");
                    }
                });
            };

            // --- GRADING ENGINE ---
            function loadGrades(courseCode) {
                const semester = document.getElementById("semesterFilter").value;
                const tbody = document.getElementById("gradingTableBody");
                if (!tbody) return;
                tbody.innerHTML = "<tr><td colspan='5' style='text-align:center; padding:20px;'>Loading grade book...</td></tr>";

                fetch("${pageContext.request.contextPath}/CourseAPIServlet", {
                    method: "POST",
                    headers: { "Content-Type": "application/x-www-form-urlencoded" },
                    body: "action=fetchGrades&courseCode=" + encodeURIComponent(courseCode)
                        + "&semester=" + encodeURIComponent(semester)
                })
                .then(r => r.json())
                .then(data => {
                    tbody.innerHTML = "";
                    if (data.length === 0) {
                        tbody.innerHTML = "<tr><td colspan='5' style='text-align:center; padding:20px; color:#cbd5e4;'>No students enrolled in this course.</td></tr>";
                        return;
                    }
                    data.forEach(g => {
                        tbody.innerHTML += `<tr>
                            <td><strong>\${g.fullName}</strong></td>
                            <td class="col-center">
                                <input type="number" id="prelim_\${g.studentId}"
                                    value="\${g.prelim || ''}" step="0.25" min="1" max="5" placeholder="—"
                                    style="width:60px; text-align:center; padding:4px;
                                           background:rgba(0,0,0,0.2); border:1px solid rgba(255,255,255,0.1);
                                           color:white; border-radius:4px;">
                            </td>
                            <td class="col-center">
                                <input type="number" id="final_\${g.studentId}"
                                    value="\${g.finalGrade || ''}" step="0.25" min="1" max="5" placeholder="—"
                                    style="width:60px; text-align:center; padding:4px;
                                           background:rgba(0,0,0,0.2); border:1px solid rgba(255,255,255,0.1);
                                           color:white; border-radius:4px;">
                            </td>
                            <td>
                                <input type="text" id="remarks_\${g.studentId}"
                                    value="\${g.remarks || ''}" placeholder="e.g., Passed with distinction"
                                    style="width:95%; padding:4px;
                                           background:rgba(0,0,0,0.2); border:1px solid rgba(255,255,255,0.1);
                                           color:white; border-radius:4px;">
                            </td>
                            <td class="col-center">
                                <button class="btn-submit"
                                    onclick="saveStudentGrade('\${g.studentId}')"
                                    style="padding:4px 10px; font-size:11px; margin:0;">
                                    💾 Save
                                </button>
                            </td>
                        </tr>`;
                    });
                })
                .catch(err => console.error("Grade fetch error:", err));
            }

            // Reload grades when semester filter changes
            document.getElementById("semesterFilter").addEventListener("change", function() {
                const courseCode = document.getElementById("workspaceCourseCode").textContent;
                if (courseCode && courseCode !== "CODE") loadGrades(courseCode);
            });

            window.saveStudentGrade = function(studentId) {
                const courseCode = document.getElementById("workspaceCourseCode").textContent;
                const semester   = document.getElementById("semesterFilter").value;
                const prelim     = document.getElementById("prelim_"  + studentId).value;
                const finalGrade = document.getElementById("final_"   + studentId).value;
                const remarks    = document.getElementById("remarks_" + studentId).value;

                fetch("${pageContext.request.contextPath}/CourseAPIServlet", {
                    method: "POST",
                    headers: { "Content-Type": "application/x-www-form-urlencoded" },
                    body: "action=saveGrade"
                        + "&courseCode="  + encodeURIComponent(courseCode)
                        + "&semester="    + encodeURIComponent(semester)
                        + "&studentId="   + encodeURIComponent(studentId)
                        + "&prelim="      + encodeURIComponent(prelim)
                        + "&finalGrade="  + encodeURIComponent(finalGrade)
                        + "&remarks="     + encodeURIComponent(remarks)
                })
                .then(r => r.json())
                .then(data => {
                    if (data.success) {
                        const btn = document.querySelector(`#gradingTableBody button[onclick="saveStudentGrade('${studentId}')"]`);
                        if (btn) {
                            const orig = btn.textContent;
                            btn.textContent = "✔ Saved";
                            btn.style.background = "rgba(52,211,153,0.3)";
                            setTimeout(() => { btn.textContent = orig; btn.style.background = ""; }, 1800);
                        }
                    } else {
                        alert("Failed to save grade. Please try again.");
                    }
                })
                .catch(err => console.error("Save grade error:", err));
            };
            
            // --- ROSTER MANAGEMENT ENGINE ---
            // Fetch and display the roster matrix
            function loadRoster(courseCode) {
                const tbody = document.querySelector("#rosterTab .grades-matrix tbody");
                tbody.innerHTML = "<tr><td colspan='4' style='text-align:center;'>Accessing Database Registry...</td></tr>";

                fetch("${pageContext.request.contextPath}/CourseAPIServlet", {
                    method: "POST",
                    headers: {"Content-Type": "application/x-www-form-urlencoded"},
                    body: "action=fetch&courseCode=" + encodeURIComponent(courseCode)
                })
                        .then(response => response.json())
                        .then(data => {
                            tbody.innerHTML = "";
                            if (data.length === 0) {
                                tbody.innerHTML = "<tr><td colspan='4' style='text-align:center; padding: 20px;'>No students enrolled in this course.</td></tr>";
                                return;
                            }

                            data.forEach(student => {
                                let row = `<tr>
                            <td><strong>\${student.studentId}</strong></td>
                            <td>\${student.fullName}</td>
                            <td>\${student.enrolledDate}</td>
                            <td class="col-center">
                                <button class="btn-cancel" onclick="unenrollStudent('\${student.studentId}')" style="padding: 4px 10px; font-size: 12px; margin: 0;">Unenroll</button>
                            </td>
                        </tr>`;
                                tbody.innerHTML += row;
                            });
                        });
            }
            
            function loadAssignments(courseCode) {
                const tbody = document.getElementById("assignmentsTableBody");
                if (!tbody) return;

                tbody.innerHTML = "<tr><td colspan='4' style='text-align:center;'>Loading assignments...</td></tr>";

                fetch("${pageContext.request.contextPath}/CourseAPIServlet", {
                    method: "POST",
                    headers: { "Content-Type": "application/x-www-form-urlencoded" },
                    body: "action=fetchAssignments&courseCode=" + encodeURIComponent(courseCode)
                })
                .then(response => response.json())
                .then(data => {
                    tbody.innerHTML = "";
                    if (data.length === 0) {
                        tbody.innerHTML = "<tr><td colspan='4' style='text-align:center; padding:20px;'>No assignments deployed yet.</td></tr>";
                        return;
                    }
                    data.forEach(a => {
                        tbody.innerHTML += `<tr>
                            <td><strong>\${a.title}</strong></td>
                            <td>\${a.deadline}</td>
                            <td>\${a.description}</td>
                            <td class="col-center" style="white-space:nowrap;">
                                <button class="btn-submit" onclick="openSubmissionsModal('\${a.id}', '\${a.title}')"
                                    style="padding:4px 10px; font-size:11px; margin:0 4px 0 0;">
                                    📋 Submissions
                                </button>
                                <button class="btn-cancel" onclick="deleteAssignment('\${a.id}')"
                                    style="padding:4px 10px; font-size:11px; margin:0;">
                                    🗑 Delete
                                </button>
                            </td>
                        </tr>`;
                    });
                })
                .catch(err => console.error("Fetch error:", err));
            }
            
            window.deleteAssignment = function(assignmentId) {
                if (!confirm("Warning: This will permanently remove the assignment and all its submissions. Continue?"))
                    return;

                const courseCode = document.getElementById("workspaceCourseCode").textContent;

                fetch("${pageContext.request.contextPath}/CourseAPIServlet", {
                    method: "POST",
                    headers: { "Content-Type": "application/x-www-form-urlencoded" },
                    body: "action=deleteAssignment&assignmentId=" + encodeURIComponent(assignmentId)
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        loadAssignments(courseCode);
                    } else {
                        alert("Deletion failed. The assignment may have dependent records.");
                    }
                })
                .catch(err => console.error("Delete error:", err));
            };

            window.openSubmissionsModal = function(assignmentId, assignmentTitle) {
                document.getElementById("submissionsModalTitle").textContent = "Submissions — " + assignmentTitle;
                const tbody = document.getElementById("submissionsTableBody");
                tbody.innerHTML = "<tr><td colspan='5' style='text-align:center;'>Loading submissions...</td></tr>";
                document.getElementById("submissionsModal").classList.add("modal-visible");

                fetch("${pageContext.request.contextPath}/CourseAPIServlet", {
                    method: "POST",
                    headers: { "Content-Type": "application/x-www-form-urlencoded" },
                    body: "action=fetchSubmissions&assignmentId=" + encodeURIComponent(assignmentId)
                })
                .then(function(response) { return response.json(); })
                .then(function(data) {
                    tbody.innerHTML = "";

                    if (data.length === 0) {
                        tbody.innerHTML = "<tr><td colspan='5' style='text-align:center; padding:20px; color:#cbd5e4;'>No submissions received yet.</td></tr>";
                        return;
                    }

                    data.forEach(function(sub) {
                        var isGraded = sub.status === 'GRADED';

                        var statusStyle = '';
                        if (sub.status === 'SUBMITTED') statusStyle = 'background:rgba(96,165,250,0.15); color:#60a5fa;';
                        else if (sub.status === 'LATE')  statusStyle = 'background:rgba(248,113,113,0.15); color:#f87171;';
                        else if (sub.status === 'GRADED') statusStyle = 'background:rgba(52,211,153,0.15); color:#34d399;';

                        // Build grade/remarks cell
                        var gradeCell;
                        if (isGraded) {
                            gradeCell = '<div style="font-size:12px; color:#34d399; margin-bottom:4px;">'
                                      + '<strong>Grade:</strong> ' + sub.grade + '</div>'
                                      + '<div style="font-size:12px; color:#8a99ad;">'
                                      + '<strong>Remarks:</strong> ' + (sub.remarks || '—') + '</div>';
                        } else {
                            gradeCell = '<input type="number" id="grade_' + sub.submissionId + '" step="0.25" min="0" max="5" placeholder="e.g. 1.25"'
                                      + ' style="width:65px; padding:4px; background:rgba(0,0,0,0.2); color:white; border:1px solid #444; border-radius:4px; margin-bottom:4px; display:block;">'
                                      + '<input type="text" id="remarks_' + sub.submissionId + '" placeholder="Remarks"'
                                      + ' style="width:110px; padding:4px; background:rgba(0,0,0,0.2); color:white; border:1px solid #444; border-radius:4px;">';
                        }

                        // Build action cell
                        var actionCell;
                        if (isGraded) {
                            actionCell = '<span style="color:#34d399; font-size:20px;">\u2714</span>';
                        } else {
                            actionCell = '<button onclick="saveGrade(\'' + sub.submissionId + '\', \'' + sub.studentId + '\', \'' + assignmentId + '\')"'
                                       + ' class="btn-submit" style="padding:4px 10px; font-size:11px;">\uD83D\uDCBE Save</button>';
                        }

                        var row = '<tr>'
                            + '<td><strong>' + sub.fullName + '</strong><br>'
                            + '<span style="padding:2px 7px; border-radius:6px; font-size:11px; ' + statusStyle + '">' + sub.status + '</span></td>'
                            + '<td style="font-size:12px; color:#8a99ad;">' + sub.submittedAt + '</td>'
                            + '<td><a href="${pageContext.request.contextPath}/DownloadFileServlet?file=' + encodeURIComponent(sub.filePath) + '"'
                            + ' style="color:#60a5fa; text-decoration:underline; font-size:13px;">\uD83D\uDCCE ' + sub.fileName + '</a></td>'
                            + '<td>' + gradeCell + '</td>'
                            + '<td class="col-center">' + actionCell + '</td>'
                            + '</tr>';

                        tbody.innerHTML += row;
                    });
                })
                .catch(function(err) {
                    tbody.innerHTML = "<tr><td colspan='5' style='text-align:center; color:#f87171;'>Failed to load submissions.</td></tr>";
                    console.error("Submissions fetch error:", err);
                });
            };

            // The logic to send the grade to your Servlet
            window.saveGrade = function(subId, studentId, assignId) {
                const grade = document.getElementById(`grade_\${subId}`).value;
                const remarks = document.getElementById(`remarks_\${subId}`).value;

                if(!grade) { alert("Please enter a grade."); return; }

                fetch("${pageContext.request.contextPath}/CourseAPIServlet", {
                    method: "POST",
                    headers: { "Content-Type": "application/x-www-form-urlencoded" },
                    body: `action=gradeSubmission&submissionId=\${subId}&studentId=\${studentId}&assignmentId=\${assignId}&grade=\${grade}&remarks=\${encodeURIComponent(remarks)}`
                })
                .then(r => r.json())
                .then(data => {
                    if(data.success) {
                        alert("Grade saved successfully!");
                        // Refresh modal to show updated status
                        window.openSubmissionsModal(assignId, document.getElementById("submissionsModalTitle").textContent.replace("Submissions — ", ""));
                    } else {
                        alert("Failed to save grade.");
                    }
                });
            };

            document.getElementById("closeSubmissionsModalBtn").addEventListener("click", function() {
                document.getElementById("submissionsModal").classList.remove("modal-visible");
            });

                    // Attach event listener to the "Provision Account" button
                    document.querySelector("#rosterTab .add-task-trigger").addEventListener("click", function () {
                        const searchInput = document.getElementById("studentSearchEnroll");
                        const studentName = searchInput.value.trim();
                        const courseCode = document.getElementById("workspaceCourseCode").textContent;

                        if (!studentName) {
                            alert("Please enter a valid Registration Username to provision.");
                            return;
                        }

                        fetch("${pageContext.request.contextPath}/CourseAPIServlet", {
                            method: "POST",
                            headers: {"Content-Type": "application/x-www-form-urlencoded"},
                            body: "action=enroll&studentName=" + encodeURIComponent(studentName) + "&courseCode=" + encodeURIComponent(courseCode)
                        })
                                .then(response => response.json())
                                .then(data => {
                                    if (data.success) {
                                        searchInput.value = ""; // Clear input field
                                        loadRoster(courseCode); // Instantly refresh the table
                                    } else {
                                        alert("Provisioning failed. Ensure the username exactly matches the database registry and they aren't already enrolled.");
                                    }
                                });
                    });

                    // Unenroll logic triggered by the dynamic table buttons
                    window.unenrollStudent = function (studentId) {
                        if (!confirm("Warning: Do you wish to sever this student's connection to the matrix?"))
                            return;

                        const courseCode = document.getElementById("workspaceCourseCode").textContent;

                        fetch("${pageContext.request.contextPath}/CourseAPIServlet", {
                            method: "POST",
                            headers: {"Content-Type": "application/x-www-form-urlencoded"},
                            body: "action=unenroll&studentId=" + encodeURIComponent(studentId) + "&courseCode=" + encodeURIComponent(courseCode)
                        })
                                .then(response => response.json())
                                .then(data => {
                                    if (data.success) {
                                        loadRoster(courseCode);
                                    } else {
                                        alert("Registry detachment failed.");
                                    }
                                });
                    };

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

            newTaskForm.addEventListener('submit', function (e) {
                e.preventDefault();
                const title = document.getElementById('taskTitle').value;
                const subj = document.getElementById('taskSubject').value;
                const desc = document.getElementById('taskDescription').value;
                const meta = document.getElementById('taskDeadline').value;

                if (todoEmptyText) {
                    todoEmptyText.remove();
                }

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
                const options = {year: 'numeric', month: 'short', day: '2-digit'};
                const dateStr = now.toLocaleDateString('en-US', options);
                const timeStr = now.toLocaleTimeString('en-US', {hour12: false, hour: '2-digit', minute: '2-digit'});

                clockCapsules.forEach(capsule => {
                    capsule.textContent = dateStr + " | " + timeStr;
                });
            }
            setInterval(updateClockDisplay, 1000);
            updateClockDisplay();

            // Interlocking background micro-interaction ripple layer accentuation
            document.addEventListener('click', function (e) {
                if (e.target.closest('input, select, button, a, textarea, .dashboard-module-card, .modal-surface'))
                    return;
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
