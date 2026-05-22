/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package models;

/**
 *
 * @author bryan flores
 */

public class Course {
    private int courseId;
    private String courseCode;
    private String courseName;
    private String description;
    private int professorId;
    private boolean isHidden;
    private int studentCount;

    public Course(int courseId, String courseCode, String courseName, String description, int professorId, boolean isHidden) {
        this.courseId = courseId;
        this.courseCode = courseCode;
        this.courseName = courseName;
        this.description = description;
        this.professorId = professorId;
        this.isHidden = isHidden;
    }
    
    //getters

    public int getCourseId() {
        return courseId;
    }

    public String getCourseCode() {
        return courseCode;
    }

    public String getCourseName() {
        return courseName;
    }

    public String getDescription() {
        return description;
    }

    public int getProfessorId() {
        return professorId;
    }

    public boolean isHidden() {
        return isHidden;
    }
    
    public int getStudentCount(){
        return studentCount;
    }

    // setters

    public void setCourseId(int courseId) {
        this.courseId = courseId;
    }

    public void setCourseCode(String courseCode) {
        this.courseCode = courseCode;
    }

    public void setCourseName(String courseName) {
        this.courseName = courseName;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public void setProfessorId(int professorId) {
        this.professorId = professorId;
    }

    public void setHidden(boolean isHidden) {
        this.isHidden = isHidden;
    }
    
    public void setStudentCount(int studentCount){
        this.studentCount = studentCount;
    }
}