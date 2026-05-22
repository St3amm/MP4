/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import config.MySQLConnection;
import models.Course;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
/**
 *
 * @author bryan flores
 */
public class CourseDAO {

    // Fetch all visible courses
    public List<Course> getVisibleCourses() {
        List<Course> courses = new ArrayList<>();
        String query = "SELECT course_id, course_code, course_name, description, professor_id, is_hidden " +
                       "FROM courses WHERE is_hidden = FALSE";

        try (Connection conn = MySQLConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query);
             ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                Course course = new Course(
                    rs.getInt("course_id"),
                    rs.getString("course_code"),
                    rs.getString("course_name"),
                    rs.getString("description"),
                    rs.getInt("professor_id"),
                    rs.getBoolean("is_hidden")
                );
                courses.add(course);
            }
        } catch (Exception e) {
            System.err.println("❌ [CourseDAO Fetch Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return courses;
    }

    // Add a new course
    public boolean addCourse(Course course) throws Exception {
        String query = "INSERT INTO courses (course_code, course_name, description, professor_id, is_hidden) VALUES (?, ?, ?, ?, ?)";

        try (Connection conn = MySQLConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {

            pstmt.setString(1, course.getCourseCode());
            pstmt.setString(2, course.getCourseName());
            pstmt.setString(3, course.getDescription());
            pstmt.setInt(4, course.getProfessorId());
            pstmt.setBoolean(5, course.isHidden());

            int rows = pstmt.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            // This will print the actual technical reason for failure to your console
            System.err.println("SQL State: " + e.getSQLState());
            System.err.println("Error Code: " + e.getErrorCode());
            System.err.println("Message: " + e.getMessage());
            e.printStackTrace(); // This is the most important line
            return false;
        }
    }
    
    // Read: Fetch a single course by ID
    public Course getCourseById(int courseId) {
        String query = "SELECT course_id, course_code, course_name, description, professor_id, is_hidden " +
                       "FROM courses WHERE course_id = ?";
        
        try (Connection conn = MySQLConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
             
            pstmt.setInt(1, courseId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return new Course(
                        rs.getInt("course_id"),
                        rs.getString("course_code"),
                        rs.getString("course_name"),
                        rs.getString("description"),
                        rs.getInt("professor_id"),
                        rs.getBoolean("is_hidden")
                    );
                }
            }
        } catch (Exception e) {
            System.err.println("❌ [CourseDAO Fetch Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }
    
    // Fetch ALL courses for the Admin Dashboard (including hidden ones)
    public List<Course> getAllCoursesAdmin() {
        List<Course> courses = new ArrayList<>();
        String query = "SELECT course_id, course_code, course_name, description, professor_id, is_hidden FROM courses ORDER BY course_code";
        
        try (Connection conn = config.MySQLConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query);
             ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                courses.add(new Course(
                    rs.getInt("course_id"),
                    rs.getString("course_code"),
                    rs.getString("course_name"),
                    rs.getString("description"),
                    rs.getInt("professor_id"),
                    rs.getBoolean("is_hidden")
                ));
            }
        } catch (Exception e) {
            System.err.println("❌ [CourseDAO Admin Fetch Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return courses;
    }
    
    public boolean toggleCourseVisibility(int courseId, boolean currentHiddenStatus) {
        String query = "UPDATE courses SET is_hidden = ? WHERE course_id = ?";
        
        try (Connection conn = config.MySQLConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            // Set it to the opposite of its current status
            pstmt.setBoolean(1, !currentHiddenStatus);
            pstmt.setInt(2, courseId);
            
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("❌ [CourseDAO Visibility Error]: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    // Update: Modify an existing course
    public boolean updateCourse(Course course) {
        String query = "UPDATE courses SET course_code = ?, course_name = ?, description = ?, " +
                       "professor_id = ?, is_hidden = ? WHERE course_id = ?";
        
        try (Connection conn = MySQLConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
             
            pstmt.setString(1, course.getCourseCode());
            pstmt.setString(2, course.getCourseName());
            pstmt.setString(3, course.getDescription());
            pstmt.setInt(4, course.getProfessorId());
            pstmt.setBoolean(5, course.isHidden());
            pstmt.setInt(6, course.getCourseId());
            
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (Exception e) {
            System.err.println("❌ [CourseDAO Update Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }
    
    // Delete 
    public boolean softDeleteCourse(int courseId) {
        String query = "UPDATE courses SET is_hidden = TRUE WHERE course_id = ?";
        
        try (Connection conn = MySQLConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
             
            pstmt.setInt(1, courseId);
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (Exception e) {
            System.err.println("❌ [CourseDAO Soft Delete Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }
    
    // Fetch courses managed by a specific professor
    public List<Course> getCoursesByProfessorId(int professorId) {
        List<Course> courses = new ArrayList<>();
        String query = "SELECT course_id, course_code, course_name, description, professor_id, is_hidden "
                + "FROM courses WHERE professor_id = ? AND is_hidden = FALSE";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {

            pstmt.setInt(1, professorId);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Course course = new Course(
                            rs.getInt("course_id"),
                            rs.getString("course_code"),
                            rs.getString("course_name"),
                            rs.getString("description"),
                            rs.getInt("professor_id"),
                            rs.getBoolean("is_hidden")
                    );
                    courses.add(course);
                }
            }
        } catch (Exception e) {
            System.err.println("[CourseDAO Fetch By Prof Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return courses;
    }
    
    public int getEnrollmentCount(int courseId) {
        String query = "SELECT COUNT(*) FROM enrollments WHERE course_id = ?";
        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {

            pstmt.setInt(1, courseId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (Exception e) {
            System.err.println("[CourseDAO Count Error]: " + e.getMessage());
        }
        return 0;
    }
    
    public Course getCourseByCode(String courseCode) {
        String query = "SELECT course_id, course_code, course_name, description, professor_id, is_hidden "
                + "FROM courses WHERE course_code = ?";
        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {
            pstmt.setString(1, courseCode);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return new Course(
                            rs.getInt("course_id"),
                            rs.getString("course_code"),
                            rs.getString("course_name"),
                            rs.getString("description"),
                            rs.getInt("professor_id"),
                            rs.getBoolean("is_hidden")
                    );
                }
            }
        } catch (Exception e) {
            System.err.println("[CourseDAO getCourseByCode Error]: " + e.getMessage());
        }
        return null;
    }

    public boolean updateCourseDescription(String courseCode, String description) {
        String query = "UPDATE courses SET description = ? WHERE course_code = ?";
        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {
            pstmt.setString(1, description);
            pstmt.setString(2, courseCode);
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[CourseDAO updateDescription Error]: " + e.getMessage());
        }
        return false;
    }
    
}