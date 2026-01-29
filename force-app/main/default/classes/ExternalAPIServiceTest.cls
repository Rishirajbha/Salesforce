/**
 * Test class for ExternalAPIService
 */
@isTest
public class ExternalAPIServiceTest {
    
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
    static void testSyncCaseToExternal_Success() {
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
        ExternalAPIService.syncCaseToExternal(testCase);
        Test.stopTest();
        
        // No assertions needed for void method, but ensure no exception
    }
    
    @isTest
    static void testSyncCaseToExternal_Failure() {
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
        try {
            ExternalAPIService.syncCaseToExternal(testCase);
            System.assert(false, 'Should have thrown exception');
        } catch (CaseAutomationException e) {
            System.assert(e.getMessage().contains('External API call failed'), 'Should contain error message');
        }
        Test.stopTest();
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