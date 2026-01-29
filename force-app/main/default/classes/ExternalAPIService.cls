/**
 * Integration service for external API communication
 */
public class ExternalAPIService {
    
    /**
     * Syncs case to external system
     */
    public static void syncCaseToExternal(Case caseRecord) {
        // Get settings from custom object (assuming single record)
        List<API_Settings__c> settingsList = [SELECT Endpoint__c, Timeout__c FROM API_Settings__c LIMIT 1];
        API_Settings__c settings = settingsList.isEmpty() ? null : settingsList[0];
        String endpoint = settings != null && settings.Endpoint__c != null ? settings.Endpoint__c : 'https://external-api.example.com/sync';
        Integer timeout = settings != null && settings.Timeout__c != null ? Integer.valueOf(settings.Timeout__c) : 120000;
        
        // Prepare request data
        Map<String, Object> requestData = new Map<String, Object>{
            'caseId' => caseRecord.Id,
            'subject' => caseRecord.Subject,
            'description' => caseRecord.Description,
            'priority' => caseRecord.Priority,
            'status' => caseRecord.Status
        };
        
        // Make HTTP callout
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        request.setTimeout(timeout);
        request.setBody(JSON.serialize(requestData));
        
        HttpResponse response = http.send(request);
        
        if (response.getStatusCode() != 200) {
            throw new CaseAutomationException('External API call failed with status: ' + response.getStatusCode() + ' - ' + response.getBody());
        }
    }
}