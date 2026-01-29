/**
 * Selector class for Case SOQL operations
 */
public class CaseSelector {
    
    /**
     * Gets queue by name
     */
    public static Group getQueueByName(String queueName) {
        List<Group> queues = [
            SELECT Id, Name
            FROM Group
            WHERE Type = 'Queue' AND Name = :queueName
            LIMIT 1
        ];
        return queues.isEmpty() ? null : queues[0];
    }
    
    /**
     * Gets cases by IDs
     */
    public static List<Case> getCasesByIds(Set<Id> caseIds) {
        return [
            SELECT Id, Subject, Description, Priority, Status, OwnerId
            FROM Case
            WHERE Id IN :caseIds
        ];
    }
}

