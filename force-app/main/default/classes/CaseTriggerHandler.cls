/**
 * Handler class for Case trigger
 */
public class CaseTriggerHandler {

    public static Boolean isTriggerRunning = false;

    public static void handleBeforeInsert(List<Case> newCases) {
        CaseService.processCases(newCases);
    }

    public static void handleBeforeUpdate(List<Case> newCases, Map<Id, Case> oldCasesMap) {
        List<Case> casesToProcess = new List<Case>();

        for (Case c : newCases) {
            Case oldCase = oldCasesMap.get(c.Id);

            // Process only if priority changed to high
            if ((c.Priority != oldCase.Priority) &&
                (c.Priority == 'High' || c.Priority == 'Critical')) {
                casesToProcess.add(c);
            }
        }

        if (!casesToProcess.isEmpty()) {
            CaseService.processCases(casesToProcess);
        }
    }

    public static void handleAfterInsert(List<Case> newCases) {
        // Schedule future method to reassign high-priority cases after assignment rules run
        Set<Id> highPriorityCaseIds = new Set<Id>();

        for (Case c : newCases) {
            if (c.Priority == 'High' || c.Priority == 'Critical') {
                highPriorityCaseIds.add(c.Id);
            }
        }

        if (!highPriorityCaseIds.isEmpty()) {
            CaseService.reassignHighPriorityCasesToQueue(highPriorityCaseIds);
        }
    }

    public static void handleAfterUpdate(List<Case> newCases, Map<Id, Case> oldCasesMap) {
        List<Case> casesToReassign = new List<Case>();

        for (Case c : newCases) {
            Case oldCase = oldCasesMap.get(c.Id);

            // Reassign if priority changed to high and it's not already assigned to queue
            if ((c.Priority != oldCase.Priority) &&
                (c.Priority == 'High' || c.Priority == 'Critical') &&
                !isQueueOwner(c.OwnerId)) {
                casesToReassign.add(c);
            }
        }

        if (!casesToReassign.isEmpty()) {
            disableAssignmentRules(casesToReassign);
        }
    }

    private static void disableAssignmentRules(List<Case> cases) {
        // Disable assignment rules to prevent them from overriding queue assignment
        Database.DMLOptions dmlOpts = new Database.DMLOptions();
        dmlOpts.assignmentRuleHeader.useDefaultRule = false;

        for (Case c : cases) {
            c.setOptions(dmlOpts);
        }

        update cases;
    }

    private static Boolean isQueueOwner(Id ownerId) {
        if (ownerId == null) return false;

        try {
            Group owner = [SELECT Type FROM Group WHERE Id = :ownerId LIMIT 1];
            return owner.Type == 'Queue';
        } catch (Exception e) {
            return false;
        }
    }
}
