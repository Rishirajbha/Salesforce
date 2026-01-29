/**
 * Trigger on Case for automation
 */
trigger CaseTrigger on Case (before insert, before update, after insert, after update) {

    // Prevent recursive triggers
    if (CaseTriggerHandler.isTriggerRunning) {
        return;
    }

    CaseTriggerHandler.isTriggerRunning = true;

    try {
        if (Trigger.isBefore) {
            if (Trigger.isInsert) {
                CaseTriggerHandler.handleBeforeInsert(Trigger.new);
            } else if (Trigger.isUpdate) {
                CaseTriggerHandler.handleBeforeUpdate(Trigger.new, Trigger.oldMap);
            }
        } else if (Trigger.isAfter) {
            if (Trigger.isInsert) {
                CaseTriggerHandler.handleAfterInsert(Trigger.new);
            } else if (Trigger.isUpdate) {
                CaseTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
            }
        }
    } catch (Exception e) {
        LogService.logError('Trigger error: ' + e.getMessage());
        // For before triggers, add error to records
        if (Trigger.isBefore) {
            for (Case c : Trigger.new) {
                c.addError('An error occurred during case processing: ' + e.getMessage());
            }
        }
    } finally {
        CaseTriggerHandler.isTriggerRunning = false;
    }
}
