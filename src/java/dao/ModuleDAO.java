package dao;

import config.MySQLConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ModuleDAO {

    /**
     * Creates a new module record for a course.
     *
     * @param courseCode  The course this module belongs to
     * @param title       Display title of the module
     * @param description Optional description of the module
     * @param fileName    Original filename as uploaded by the professor
     * @param filePath    Relative server path where the file is stored
     * @param fileType    MIME type of the uploaded file
     * @return true if the insert succeeded
     */
    public boolean createModule(String courseCode, String title, String description,
            String fileName, String filePath, String fileType) {

        String query = "INSERT INTO modules (course_id, title, description, file_name, file_path, file_type) "
                + "SELECT course_id, ?, ?, ?, ?, ? FROM courses WHERE course_code = ?";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {

            pstmt.setString(1, title);
            pstmt.setString(2, description);
            pstmt.setString(3, fileName);
            pstmt.setString(4, filePath);
            pstmt.setString(5, fileType);
            pstmt.setString(6, courseCode);

            return pstmt.executeUpdate() > 0;

        } catch (Exception e) {
            System.err.println("[ModuleDAO Create Error]: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Fetches all modules for a given course, ordered newest first.
     *
     * @param courseCode The course code to filter by
     * @return List of module maps with keys: id, title, description, fileName,
     * filePath, fileType, uploadedAt
     */
    public List<Map<String, String>> getModulesByCourse(String courseCode) {
        List<Map<String, String>> modules = new ArrayList<>();

        String query = "SELECT m.module_id, m.title, m.description, m.file_name, "
                + "m.file_path, m.file_type, m.uploaded_at "
                + "FROM modules m "
                + "JOIN courses c ON m.course_id = c.course_id "
                + "WHERE c.course_code = ? "
                + "ORDER BY m.uploaded_at DESC";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {

            pstmt.setString(1, courseCode);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Map<String, String> module = new HashMap<>();
                    module.put("id", String.valueOf(rs.getInt("module_id")));
                    module.put("title", rs.getString("title"));
                    module.put("description", rs.getString("description") != null
                            ? rs.getString("description") : "");
                    module.put("fileName", rs.getString("file_name"));
                    module.put("filePath", rs.getString("file_path"));
                    module.put("fileType", rs.getString("file_type") != null
                            ? rs.getString("file_type") : "");
                    module.put("uploadedAt", rs.getString("uploaded_at"));
                    modules.add(module);
                }
            }

        } catch (Exception e) {
            System.err.println("[ModuleDAO Fetch Error]: " + e.getMessage());
            e.printStackTrace();
        }

        return modules;
    }

    /**
     * Fetches a single module by its ID. Used before serving a download so we
     * can verify ownership.
     *
     * @param moduleId The primary key of the module
     * @return A map of module fields, or null if not found
     */
    public Map<String, String> getModuleById(int moduleId) {
        String query = "SELECT module_id, title, description, file_name, file_path, "
                + "file_type, uploaded_at FROM modules WHERE module_id = ?";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {

            pstmt.setInt(1, moduleId);

            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    Map<String, String> module = new HashMap<>();
                    module.put("id", String.valueOf(rs.getInt("module_id")));
                    module.put("title", rs.getString("title"));
                    module.put("description", rs.getString("description") != null
                            ? rs.getString("description") : "");
                    module.put("fileName", rs.getString("file_name"));
                    module.put("filePath", rs.getString("file_path"));
                    module.put("fileType", rs.getString("file_type") != null
                            ? rs.getString("file_type") : "");
                    module.put("uploadedAt", rs.getString("uploaded_at"));
                    return module;
                }
            }

        } catch (Exception e) {
            System.err.println("[ModuleDAO GetById Error]: " + e.getMessage());
            e.printStackTrace();
        }

        return null;
    }

    /**
     * Hard-deletes a module record. The caller (servlet) is responsible for
     * also deleting the physical file from the server filesystem.
     *
     * @param moduleId The primary key of the module to delete
     * @return true if a row was deleted
     */
    public boolean deleteModule(int moduleId) {
        String query = "DELETE FROM modules WHERE module_id = ?";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {

            pstmt.setInt(1, moduleId);
            return pstmt.executeUpdate() > 0;

        } catch (Exception e) {
            System.err.println("[ModuleDAO Delete Error]: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Updates the title and description of an existing module. Does NOT
     * replace the file itself — that requires a new upload.
     *
     * @param moduleId    Target module
     * @param title       New title
     * @param description New description (can be empty)
     * @return true if the update succeeded
     */
    public boolean updateModuleDetails(int moduleId, String title, String description) {
        String query = "UPDATE modules SET title = ?, description = ? WHERE module_id = ?";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {

            pstmt.setString(1, title);
            pstmt.setString(2, description);
            pstmt.setInt(3, moduleId);

            return pstmt.executeUpdate() > 0;

        } catch (Exception e) {
            System.err.println("[ModuleDAO Update Error]: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
}