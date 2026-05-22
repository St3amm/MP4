package controllers;

import dao.ModuleDAO;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;


@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 50 * 1024 * 1024,
        maxRequestSize = 55 * 1024 * 1024
)
public class UploadModuleServlet extends HttpServlet {
    private static final String UPLOAD_DIR_RELATIVE = "modules";

    private static final String[] ALLOWED_TYPES = {
        "application/pdf", "application/msword", 
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
        "application/vnd.ms-powerpoint", 
        "application/vnd.openxmlformats-officedocument.presentationml.presentation",
        "application/vnd.ms-excel", 
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        "text/plain", "application/zip", "application/x-zip-compressed",
        "image/jpeg", "image/png", "image/gif"
    };

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        // 1. Session Guard
        HttpSession session = request.getSession(false);
        if (session == null || !"PROFESSOR".equals(session.getAttribute("role"))) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().print("{\"success\":false,\"message\":\"Unauthorized.\"}");
            return;
        }

        // 2. Form Data
        String courseCode = request.getParameter("courseCode");
        String moduleTitle = request.getParameter("moduleTitle");
        String moduleDescription = request.getParameter("moduleDescription");

        if (courseCode == null || courseCode.trim().isEmpty() || moduleTitle == null || moduleTitle.trim().isEmpty()) {
            response.getWriter().print("{\"success\":false,\"message\":\"Course code and title are required.\"}");
            return;
        }

        // 3. File Part
        Part filePart;
        try {
            filePart = request.getPart("file");
        } catch (Exception e) {
            response.getWriter().print("{\"success\":false,\"message\":\"No file part found in request.\"}");
            return;
        }

        if (filePart == null || filePart.getSize() == 0) {
            response.getWriter().print("{\"success\":false,\"message\":\"No file was uploaded.\"}");
            return;
        }

        String contentType = filePart.getContentType();
        if (!isAllowedType(contentType)) {
            response.getWriter().print("{\"success\":false,\"message\":\"File type not allowed.\"}");
            return;
        }

        String originalFileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
        originalFileName = originalFileName.replaceAll("[^a-zA-Z0-9.\\-_]", "_"); 

        // --- 6. TARGET THE PROJECT ROOT FOLDER ---
        // getServletContext().getRealPath("") returns [ProjectRoot]/build/web
        // We want to go up two levels to get to [ProjectRoot]
        File webRoot = new File(getServletContext().getRealPath(""));
        File projectRoot = webRoot.getParentFile().getParentFile();

        String safeCourseCode = courseCode.replaceAll("[^a-zA-Z0-9_\\-]", "_");
        // Path: [ProjectRoot]/fap_data/uploads/modules/[courseCode]
        String courseDir = projectRoot.getAbsolutePath() + File.separator + "fap_data" + File.separator + "uploads" + File.separator + "modules" + File.separator + safeCourseCode;

        File saveDirFile = new File(courseDir);
        if (!saveDirFile.exists()) {
            saveDirFile.mkdirs();
        }
        // --- 7. SAVE THE FILE ---
        String uniqueName = UUID.randomUUID().toString().substring(0, 8) + "_" + originalFileName;
        String absolutePath = courseDir + File.separator + uniqueName;

        try (InputStream inputStream = filePart.getInputStream()) {
            Files.copy(inputStream, Paths.get(absolutePath), StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException e) {
            e.printStackTrace();
            response.getWriter().print("{\"success\":false,\"message\":\"Failed to save file to web directory.\"}");
            return;
        }

        // --- 8. FORMAT PATH FOR THE DATABASE ---
        // We MUST use forward slashes (/) here so the URL works in the browser without 404 errors.
        String dbPath = UPLOAD_DIR_RELATIVE + "/" + safeCourseCode + "/" + uniqueName;

        // --- 9. SAVE TO DB ---
        ModuleDAO moduleDAO = new ModuleDAO();
        boolean saved = moduleDAO.createModule(
                courseCode, moduleTitle.trim(),
                moduleDescription != null ? moduleDescription.trim() : "",
                originalFileName, dbPath, contentType
        );

        if (saved) {
            response.getWriter().print("{\"success\":true,\"message\":\"Module uploaded successfully.\"}");
        } else {
            new File(absolutePath).delete();
            response.getWriter().print("{\"success\":false,\"message\":\"Database record failed.\"}");
        }
    }

    private boolean isAllowedType(String mimeType) {
        if (mimeType == null) return false;
        for (String allowed : ALLOWED_TYPES) {
            if (allowed.equalsIgnoreCase(mimeType)) return true;
        }
        return false;
    }
}