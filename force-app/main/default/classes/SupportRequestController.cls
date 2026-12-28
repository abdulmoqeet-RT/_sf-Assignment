
public with sharing class SupportRequestController {

    // Create a support request from the customer portal
    @AuraEnabled
    public static Id createRequest(
        String subject,
        String description,
        String category,
        String priority,
        Id accountId,
        Id contactId
    ) {
        Support_Request__c requestRecord = new Support_Request__c(
            Subject__c = subject,
            Description__c = description,
            Category__c = category,
            Priority__c = priority,
            Account__c = accountId,
            Contact__c = contactId
        );

        return SupportRequestService.createRequest(requestRecord);
    }

    // Retrieve requests the current user is allowed to access
    @AuraEnabled(cacheable=true)
    public static List<Support_Request__c> getRequests() {

        return [
            SELECT Id, Name, Request_Number__c,
                   Subject__c, Description__c,
                   Category__c, Priority__c,
                   Status__c, CreatedDate, SLA_Deadline__c
            FROM Support_Request__c
            WITH USER_MODE
            ORDER BY CreatedDate DESC
            LIMIT 200
        ];
    }

    // Retrieve one support request
    @AuraEnabled(cacheable=true)
    public static Support_Request__c getRequestDetails(Id requestId) {

        if (requestId == null) {
            throw new AuraHandledException('Request ID is required.');
        }

        List<Support_Request__c> requests = [
            SELECT Id, Name, Request_Number__c,
                   Subject__c, Description__c,
                   Category__c, Priority__c,
                   Status__c, CreatedDate, SLA_Deadline__c
            FROM Support_Request__c
            WHERE Id = :requestId
            WITH USER_MODE
            LIMIT 1
        ];

        if (requests.isEmpty()) {
            throw new AuraHandledException(
                'Request not found or you do not have access.'
            );
        }

        return requests[0];
    }
}
