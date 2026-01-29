/**
 * Service class for logging operations
 */
public class LogService {
    
    /**
     * Logs an info message
     */
    public static void logInfo(String message) {
        log('INFO', message, null);
    }
    
    /**
     * Logs an info message with case reference
     */
    public static void logInfo(String message, Id caseId) {
        log('INFO', message, caseId);
    }
    
    /**
     * Logs an error message
     */
    public static void logError(String message) {
        log('ERROR', message, null);
    }
    
    /**
     * Logs an error with case reference
     */
    public static void logError(String message, Id caseId) {
        log('ERROR', message, caseId);
    }
    
    /**
     * Logs a warning message
     */
    public static void logWarning(String message) {
        log('WARNING', message, null);
    }
    
    private static void log(String level, String message, Id caseId) {
        try {
            Log__c logEntry = new Log__c(
                Level__c = level,
                Message__c = message,
                Timestamp__c = System.now(),
                Case__c = caseId
            );
            insert logEntry;
        } catch (Exception e) {
            // If logging fails, at least log to debug
            System.debug(LoggingLevel.ERROR, 'Failed to insert log: ' + e.getMessage());
        }
    }
}