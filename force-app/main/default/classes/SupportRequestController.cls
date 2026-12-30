
public with sharing class SupportRequestController {

    // Create a support request
    @AuraEnabled
public static Id createRequest(
    String subject,
    String description,
    String category,
    String priority
) {
    // Identify the logged-in user
    User currentUser = [
        SELECT ContactId
        FROM User
        WHERE Id = :UserInfo.getUserId()
        LIMIT 1
    ];

    if (currentUser.ContactId == null) {
        throw new AuraHandledException(
            'Your user is not associated with a Contact.'
        );
    }

    // Get the customer's Contact and Account
    Contact customerContact = [
        SELECT Id, AccountId
        FROM Contact
        WHERE Id = :currentUser.ContactId
        LIMIT 1
    ];

    if (customerContact.AccountId == null) {
        throw new AuraHandledException(
            'Your Contact is not associated with an Account.'
        );
    }

    // Create the request using the verified relationships
    Support_Request__c requestRecord = new Support_Request__c(
        Subject__c = subject,
        Description__c = description,
        Category__c = category,
        Priority__c = priority,
        Contact__c = customerContact.Id,
        Account__c = customerContact.AccountId
    );

    return SupportRequestService.createRequest(requestRecord);
}

    // Retrieve accessible requests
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

    // Retrieve one request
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

    // Retrieve comments for a request
    @AuraEnabled(cacheable=true)
    public static List<Request_Comment__c> getComments(Id requestId) {
        return RequestCommentService.getComments(requestId);
    }

    // Create a comment on a request
    @AuraEnabled
    public static Id createComment(
        Id requestId,
        String commentBody,
        String visibility
    ) {
        return RequestCommentService.createComment(
            requestId,
            commentBody,
            visibility
        );
    }

@AuraEnabled
public static void updateRequestStatus(
    Id requestId,
    String newStatus
) {
    SupportRequestService.updateStatus(
        requestId,
        newStatus
    );
}
// Update request priority
@AuraEnabled
public static void updateRequestPriority(
    Id requestId,
    String newPriority
) {
    SupportRequestService.updatePriority(
        requestId,
        newPriority
    );
}
// Retrieve agents available for assignment
@AuraEnabled(cacheable=true)
public static List<User> getAssignableAgents() {
    return RequestAssignmentService.getAssignableAgents();
}

// Assign or reassign a support request
@AuraEnabled
public static void assignRequest(Id requestId, Id newOwnerId) {
    RequestAssignmentService.assignRequest(requestId, newOwnerId);
}
}
