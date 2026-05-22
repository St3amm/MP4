package exceptions;

/**
 * InvalidSessionException is thrown when a user attempts to access 
 * protected pages (like dashboards) without a valid session.
 */
public class InvalidSessionException extends RuntimeException { // 🌟 Changed to RuntimeException

    // Default constructor
    public InvalidSessionException() {
        super("Access Denied: No valid session found.");
    }

    public InvalidSessionException(String message) {
        super(message);
    }
}