/**
 * Test class for CaseService
 */
@isTest
public class CaseServiceTest {
    
    @TestSetup
    static void setup() {
        // Create test queue if not exists
        Group testQueue = new Group(Name = 'High_Priority_Cases', Type = 'Queue');
        insert testQueue;
        
        // Add Case to queue
        QueueSobject queueSobject = new QueueSobject(SobjectType = 'Case', QueueId = testQueue.Id);
        insert queueSobject;
    }
    
    @isTest
    static void testProcessCases_HighPriority() {
        // Create API settings
        API_Settings__c settings = new API_Settings__c(
            Endpoint__c = 'https://test-api.example.com/sync'
        );
        insert settings;
        
        // Create test case
        Case testCase = new Case(
            Subject = 'Test High Priority Case',
            Priority = 'High',
            Status = 'New'
        );
        
        Test.startTest();
        CaseService.processCases(new List<Case>{testCase});
        Test.stopTest();
        
        // Verify ownership assigned
        System.assertNotEquals(null, testCase.OwnerId, 'Owner should be assigned');
        
        // Verify log created
        List<Log__c> logs = [SELECT Id, Level__c, Message__c FROM Log__c WHERE Case__c = :testCase.Id];
        System.assert(logs.size() > 0, 'Log should be created');
    }
    
    @isTest
    static void testProcessCases_LowPriority() {
        // Create API settings
        API_Settings__c settings = new API_Settings__c(
            Endpoint__c = 'https://test-api.example.com/sync'
        );
        insert settings;
        
        // Create test case
        Case testCase = new Case(
            Subject = 'Test Low Priority Case',
            Priority = 'Low',
            Status = 'New'
        );
        
        Test.startTest();
        CaseService.processCases(new List<Case>{testCase});
        Test.stopTest();
        
        // Verify no queue job enqueued (since not high priority)
        // This is hard to test directly, but we can check logs
        List<Log__c> logs = [SELECT Id FROM Log__c WHERE Case__c = :testCase.Id];
        System.assert(logs.size() > 0, 'Log should be created');
    }
}