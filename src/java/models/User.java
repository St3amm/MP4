package models;

public class User {

    private String username;
    private String password;
    private String userRole; 
    private int userId;

    public User() {
    }

    public User(String username, String password, String userRole, int userId) {
        this.username = username;
        this.password = password;
        this.userRole = userRole;
        this.userId = userId;
    }

    // Getters
    public String getUsername() {
        return username;
    }

    public String getPassword() {
        return password;
    }

    public String getUserRole() {
        return userRole;
    } 
    
    public int getUserId(){
        return userId;
    }
    // Setters
    public void setUsername(String username) {
        this.username = username;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public void setUserRole(String userRole) {
        this.userRole = userRole;
    } 
    
    public void setUserId(int userid){
        this.userId = userId;
    }
}
