/**
 * Service class for Case business logic
 */
public class CaseService {

    /**
     * Processes cases for automation
     */
    public static void processCases(List<Case> cases) {
        List<Case> highPriorityCases = new List<Case>();
        
        for (Case c : cases) {
            try {
                // Validate and assign ownership
                assignOwnership(c);
                
                // Check if high priority
                if (isHighPriority(c)) {
                    highPriorityCases.add(c);
                }
                
                LogService.logInfo('Case processed successfully: ' + c.Id);
            } catch (CaseAutomationException e) {
                LogService.logError('Error processing case ' + c.Id + ': ' + e.getMessage(), c.Id);
            }
        }
        
        // Enqueue high priority cases for external sync
        if (!highPriorityCases.isEmpty()) {
            enqueueExternalSync(highPriorityCases);
        }
    }
    
    private static void assignOwnership(Case c) {
        // Business logic for ownership assignment
        // Automatically assign high-priority cases to the dedicated queue
        if (c.Priority == 'High') {
            Id queueId = getQueueId();
            if (queueId != null) {
                c.OwnerId = queueId;
                LogService.logInfo('Assigned case ' + c.Id + ' to queue: ' + queueId, c.Id);
            } else {
                LogService.logError('Failed to assign case ' + c.Id + ' to queue: Queue not found', c.Id);
            }
        }
    }
    
    private static Boolean isHighPriority(Case c) {
        return c.Priority == 'High' || c.Priority == 'Critical';
    }
    
    private static void enqueueExternalSync(List<Case> cases) {
        // Enqueue for async processing
        System.enqueueJob(new ExternalTicketSyncQueueable(cases));
    }
    
    private static Id getQueueId() {
        // Use hardcoded queue name
        String queueName = 'High_Priority_Cases';

        // Query for queue Id using selector
        Group queue = CaseSelector.getQueueByName(queueName);
        return queue != null ? queue.Id : null;
    }

    public static void reassignHighPriorityCasesToQueue(Set<Id> caseIds) {
        // Reassign high-priority cases to the dedicated queue
        Id queueId = getQueueId();
        if (queueId != null) {
            List<Case> casesToUpdate = new List<Case>();
            for (Id caseId : caseIds) {
                casesToUpdate.add(new Case(Id = caseId, OwnerId = queueId));
                LogService.logInfo('Reassigned case ' + caseId + ' to queue: ' + queueId, caseId);
            }
            update casesToUpdate;
        } else {
            LogService.logError('Failed to reassign cases to queue: Queue not found');
        }
    }
}