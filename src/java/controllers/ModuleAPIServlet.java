package controllers;

import dao.ModuleDAO;
import java.io.File;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * JSON API for module management operations on the professor dashboard.
 *
 * All actions are POST. Supported actions:
 *
 *   fetchModules      – returns all modules for a courseCode
 *   deleteModule      – deletes a module record + physical file
 *   updateModule      – updates title / description (no file replacement)
 *
 * All responses are JSON objects with at minimum {"success": true/false}.
 */
public class ModuleAPIServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        // --- Session / role guard ---
        HttpSession session = request.getSession(false);
        if (session == null || !"PROFESSOR".equals(session.getAttribute("role"))) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.print("{\"success\":false,\"message\":\"Unauthorized.\"}");
            return;
        }

        String action = request.getParameter("action");
        if (action == null || action.trim().isEmpty()) {
            out.print("{\"success\":false,\"message\":\"Missing action parameter.\"}");
            return;
        }

        ModuleDAO moduleDAO = new ModuleDAO();

        switch (action) {

            // ------------------------------------------------------------------
            case "fetchModules": {
                String courseCode = request.getParameter("courseCode");
                if (courseCode == null || courseCode.trim().isEmpty()) {
                    out.print("{\"success\":false,\"message\":\"courseCode is required.\"}");
                    break;
                }

                List<Map<String, String>> modules = moduleDAO.getModulesByCourse(courseCode);
                StringBuilder json = new StringBuilder("[");

                for (int i = 0; i < modules.size(); i++) {
                    Map<String, String> m = modules.get(i);
                    json.append("{")
                        .append("\"id\":\"").append(escapeJson(m.get("id"))).append("\",")
                        .append("\"title\":\"").append(escapeJson(m.get("title"))).append("\",")
                        .append("\"description\":\"").append(escapeJson(m.get("description"))).append("\",")
                        .append("\"fileName\":\"").append(escapeJson(m.get("fileName"))).append("\",")
                        .append("\"filePath\":\"").append(escapeJson(m.get("filePath"))).append("\",")
                        .append("\"fileType\":\"").append(escapeJson(m.get("fileType"))).append("\",")
                        .append("\"uploadedAt\":\"").append(escapeJson(m.get("uploadedAt"))).append("\"")
                        .append("}");

                    if (i < modules.size() - 1) json.append(",");
                }

                json.append("]");
                out.print(json.toString());
                break;
            }

            // ------------------------------------------------------------------
            case "deleteModule": {
                String moduleIdStr = request.getParameter("moduleId");
                if (moduleIdStr == null) {
                    out.print("{\"success\":false,\"message\":\"moduleId is required.\"}");
                    break;
                }

                int moduleId;
                try {
                    moduleId = Integer.parseInt(moduleIdStr);
                } catch (NumberFormatException e) {
                    out.print("{\"success\":false,\"message\":\"Invalid moduleId.\"}");
                    break;
                }

                // Fetch the module first so we can delete the physical file
                Map<String, String> module = moduleDAO.getModuleById(moduleId);
                if (module == null) {
                    out.print("{\"success\":false,\"message\":\"Module not found.\"}");
                    break;
                }

                // Delete the physical file
                String filePath = module.get("filePath");
                if (filePath != null && !filePath.isEmpty()) {
                    String absolutePath = getServletContext().getRealPath("")
                            + File.separator + filePath;
                    File physicalFile = new File(absolutePath);
                    if (physicalFile.exists()) {
                        physicalFile.delete();
                    }
                }

                boolean deleted = moduleDAO.deleteModule(moduleId);
                out.print("{\"success\":" + deleted + "}");
                break;
            }

            // ------------------------------------------------------------------
            case "updateModule": {
                String moduleIdStr = request.getParameter("moduleId");
                String title       = request.getParameter("title");
                String description = request.getParameter("description");

                if (moduleIdStr == null || title == null || title.trim().isEmpty()) {
                    out.print("{\"success\":false,\"message\":\"moduleId and title are required.\"}");
                    break;
                }

                int moduleId;
                try {
                    moduleId = Integer.parseInt(moduleIdStr);
                } catch (NumberFormatException e) {
                    out.print("{\"success\":false,\"message\":\"Invalid moduleId.\"}");
                    break;
                }

                boolean updated = moduleDAO.updateModuleDetails(
                        moduleId,
                        title.trim(),
                        description != null ? description.trim() : ""
                );
                out.print("{\"success\":" + updated + "}");
                break;
            }

            // ------------------------------------------------------------------
            default:
                out.print("{\"success\":false,\"message\":\"Unknown action: " + escapeJson(action) + "\"}");
                break;
        }

        out.flush();
    }

    // -------------------------------------------------------------------------
    // Helpers
    // -------------------------------------------------------------------------

    private String escapeJson(String value) {
        if (value == null) return "";
        return value.replace("\\", "\\\\")
                    .replace("\"", "\\\"")
                    .replace("\n", "\\n")
                    .replace("\r", "\\r");
    }
}