/**
 * Test class for ExternalTicketSyncQueueable
 */
@isTest
public class ExternalTicketSyncQueueableTest {
    
    @TestSetup
    static void setup() {
        // Create API settings record
        API_Settings__c settings = new API_Settings__c(
            Endpoint__c = 'https://mock-api.example.com/sync',
            Timeout__c = 60000
        );
        insert settings;
    }
    
    @isTest
    static void testSyncToExternalSystem_Success() {
        // Create test case
        Case testCase = new Case(
            Subject = 'Test Case',
            Description = 'Test Description',
            Priority = 'High',
            Status = 'New'
        );
        insert testCase;
        
        // Mock HTTP response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        Test.startTest();
        ExternalTicketSyncQueueable job = new ExternalTicketSyncQueueable(new List<Case>{testCase});
        System.enqueueJob(job);
        Test.stopTest();
        
        // Verify log created
        List<Log__c> logs = [SELECT Id, Level__c, Message__c FROM Log__c WHERE Case__c = :testCase.Id AND Level__c = 'INFO'];
        System.assert(logs.size() > 0, 'Success log should be created');
    }
    
    @isTest
    static void testSyncToExternalSystem_Failure() {
        // Create test case
        Case testCase = new Case(
            Subject = 'Test Case',
            Description = 'Test Description',
            Priority = 'High',
            Status = 'New'
        );
        insert testCase;
        
        // Mock HTTP response with error
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(500));
        
        Test.startTest();
        ExternalTicketSyncQueueable job = new ExternalTicketSyncQueueable(new List<Case>{testCase});
        System.enqueueJob(job);
        Test.stopTest();
        
        // Verify error log created
        List<Log__c> logs = [SELECT Id, Level__c, Message__c FROM Log__c WHERE Case__c = :testCase.Id AND Level__c = 'ERROR'];
        System.assert(logs.size() > 0, 'Error log should be created');
    }
    
    // Mock class for HTTP callouts
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private Integer statusCode;
        
        public MockHttpResponseGenerator() {
            this.statusCode = 200;
        }
        
        public MockHttpResponseGenerator(Integer statusCode) {
            this.statusCode = statusCode;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(statusCode);
            if (statusCode == 200) {
                res.setBody('{"status": "success"}');
            } else {
                res.setBody('{"error": "Internal Server Error"}');
            }
            return res;
        }
    }
}