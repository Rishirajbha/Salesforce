/**
 * Queueable class for external ticket synchronization
 */
public class ExternalTicketSyncQueueable implements Queueable, Database.AllowsCallouts {
    
    private List<Case> casesToSync;
    
    public ExternalTicketSyncQueueable(List<Case> cases) {
        this.casesToSync = cases;
    }
    
    public void execute(QueueableContext context) {
        for (Case c : casesToSync) {
            try {
                ExternalAPIService.syncCaseToExternal(c);
                LogService.logInfo('External sync completed for case: ' + c.Id, c.Id);
            } catch (Exception e) {
                LogService.logError('External sync failed for case ' + c.Id + ': ' + e.getMessage(), c.Id);
                // Could implement retry logic here
            }
        }
    }
}