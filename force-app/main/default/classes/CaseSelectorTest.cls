/**
 * Test class for CaseSelector
 */
@isTest
public class CaseSelectorTest {
    
    @TestSetup
    static void setup() {
        // Create test queue
        Group testQueue = new Group(Name = 'Test_Queue', Type = 'Queue');
        insert testQueue;
        
        // Create test cases
        List<Case> testCases = new List<Case>{
            new Case(Subject = 'Test Case 1', Priority = 'High'),
            new Case(Subject = 'Test Case 2', Priority = 'Low')
        };
        insert testCases;
    }
    
    @isTest
    static void testGetQueueByName() {
        Test.startTest();
        Group queue = CaseSelector.getQueueByName('Test_Queue');
        Test.stopTest();
        
        System.assertNotEquals(null, queue, 'Queue should be found');
        System.assertEquals('Test_Queue', queue.Name, 'Queue name should match');
    }
    
    @isTest
    static void testGetQueueByName_NotFound() {
        Test.startTest();
        Group queue = CaseSelector.getQueueByName('Non_Existent_Queue');
        Test.stopTest();
        
        System.assertEquals(null, queue, 'Queue should not be found');
    }
    
    @isTest
    static void testGetCasesByIds() {
        List<Case> insertedCases = [SELECT Id FROM Case LIMIT 2];
        Set<Id> caseIds = new Set<Id>();
        for (Case c : insertedCases) {
            caseIds.add(c.Id);
        }
        
        Test.startTest();
        List<Case> cases = CaseSelector.getCasesByIds(caseIds);
        Test.stopTest();
        
        System.assertEquals(2, cases.size(), 'Should return 2 cases');
    }
}