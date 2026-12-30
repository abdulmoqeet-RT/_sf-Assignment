

// in this class we read the SLA configuration from custom 
//metadata and calculate the SLA deadline based on the request priority
public with sharing class SupportRequestService {

    // Calculates the SLA deadline based on request priority
    public static Datetime calculateSlaDeadline(String priority) {

        // Validate priority
        if (String.isBlank(priority)) {
            throw new AuraHandledException('Priority is required.');
        }

        // Read the matching custom metadata record
        SLA_Configuration__mdt config =
            SLA_Configuration__mdt.getInstance(priority);

        // Check whether configuration exists
        if (config == null || config.Target_Hours__c == null) {
            throw new AuraHandledException(
                'No SLA configuration found for priority: ' + priority
            );
        }

        // Calculate deadline
        Integer targetHours = config.Target_Hours__c.intValue();

        return Datetime.now().addHours(targetHours);
    }

    // Creates a new support request
    public static Id createRequest(Support_Request__c requestRecord) {

        // Make sure a request was provided
        if (requestRecord == null) {
            throw new AuraHandledException('Request details are required.');
        }

        // Validate required fields
        if (String.isBlank(requestRecord.Subject__c)) {
            throw new AuraHandledException('Subject is required.');
        }

        if (String.isBlank(requestRecord.Description__c)) {
            throw new AuraHandledException('Description is required.');
        }

        if (String.isBlank(requestRecord.Category__c)) {
            throw new AuraHandledException('Category is required.');
        }

        if (String.isBlank(requestRecord.Priority__c)) {
            throw new AuraHandledException('Priority is required.');
        }

        if (requestRecord.Account__c == null ||
            requestRecord.Contact__c == null) {
            throw new AuraHandledException(
                'Account and Contact are required.'
            );
        }
        // Verify that the Contact belongs to the selected Account
        List<Contact> contacts = [
            SELECT Id, AccountId
            FROM Contact
            WHERE Id = :requestRecord.Contact__c
            AND AccountId = :requestRecord.Account__c
            LIMIT 1
        ];

        if (contacts.isEmpty()) {
            throw new AuraHandledException(
                'The selected Contact does not belong to the selected Account.'
            );
        }

        // Calculate the SLA deadline
        requestRecord.SLA_Deadline__c =
            calculateSlaDeadline(requestRecord.Priority__c);

        // Set system-controlled initial values
        requestRecord.Status__c = 'New';
        requestRecord.Escalated__c = false;

        // Insert using the current user's permissions
        insert as user requestRecord;

        // Return the new record's ID
        return requestRecord.Id;
    }

    // Validates whether a status change is allowed
    public static void validateStatusTransition(
        String currentStatus,
        String newStatus
    ) {

        if (String.isBlank(currentStatus) ||
            String.isBlank(newStatus)) {
            throw new AuraHandledException(
                'Current status and new status are required.'
            );
        }

        // No transition needed if status is unchanged
        if (currentStatus == newStatus) {
            return;
        }

        Boolean isAllowed = false;

        if (currentStatus == 'New' &&
            newStatus == 'In Progress') {
            isAllowed = true;
        }

        else if (currentStatus == 'In Progress' &&
            (newStatus == 'Waiting on Customer' ||
             newStatus == 'Resolved')) {
            isAllowed = true;
        }

        else if (currentStatus == 'Waiting on Customer' &&
            (newStatus == 'In Progress' ||
             newStatus == 'Resolved')) {
            isAllowed = true;
        }

        else if (currentStatus == 'Resolved' &&
            newStatus == 'Closed') {
            isAllowed = true;
        }

        if (!isAllowed) {
            throw new AuraHandledException(
                'This status transition is not allowed: ' +
                currentStatus + ' to ' + newStatus
            );
        }
    }

    // Updates the status of an existing support request....
    // This function will only be used by the internal support agent and manager
    public static void updateStatus(
        Id requestId,
        String newStatus
    ) {

        if (requestId == null || String.isBlank(newStatus)) {
            throw new AuraHandledException(
                'Request ID and new status are required.'
            );
        }

        // Only internal users can update status
        if (UserInfo.getUserType() != 'Standard') {
            throw new AuraHandledException(
                'External users cannot update request status.'
            );
        }

        // Check update permissions
        if (!Schema.sObjectType.Support_Request__c.isUpdateable() ||
            !Schema.sObjectType.Support_Request__c.fields.Status__c.isUpdateable()) {

            throw new AuraHandledException(
                'You do not have permission to update request status.'
            );
        }

        // Retrieve the existing request
        List<Support_Request__c> requests = [
            SELECT Id, Status__c
            FROM Support_Request__c
            WHERE Id = :requestId
            WITH USER_MODE
            LIMIT 1
        ];

        if (requests.isEmpty()) {
            throw new AuraHandledException(
                'Request not found or access denied.'
            );
        }

        Support_Request__c existingRequest = requests[0];

        // Validate the requested transition
        validateStatusTransition(
            existingRequest.Status__c,
            newStatus
        );

        // Update the status
        Support_Request__c requestToUpdate =
            new Support_Request__c(
                Id = requestId,
                Status__c = newStatus
            );

        update as user requestToUpdate;
    }
// Updates request priority and recalculates its SLA deadline
public static void updatePriority(
    Id requestId,
    String newPriority
) {
    if (requestId == null || String.isBlank(newPriority)) {
        throw new AuraHandledException(
            'Request ID and new priority are required.'
        );
    }

    // Only internal users can update priority
    if (UserInfo.getUserType() != 'Standard') {
        throw new AuraHandledException(
            'External users cannot update request priority.'
        );
    }

    // Check update permissions
    if (!Schema.sObjectType.Support_Request__c.isUpdateable() ||
        !Schema.sObjectType.Support_Request__c.fields.Priority__c.isUpdateable() ||
        !Schema.sObjectType.Support_Request__c.fields.SLA_Deadline__c.isUpdateable()) {
        throw new AuraHandledException(
            'You do not have permission to update priority.'
        );
    }

    // Validate the new priority and calculate its SLA deadline
    Datetime newDeadline = calculateSlaDeadline(newPriority);

    // Confirm that the request is accessible
    List<Support_Request__c> requests = [
        SELECT Id
        FROM Support_Request__c
        WHERE Id = :requestId
        WITH USER_MODE
        LIMIT 1
    ];

    if (requests.isEmpty()) {
        throw new AuraHandledException(
            'Request not found or access denied.'
        );
    }

    // Update priority and SLA deadline together
    Support_Request__c requestToUpdate =
        new Support_Request__c(
            Id = requestId,
            Priority__c = newPriority,
            SLA_Deadline__c = newDeadline
        );

    update as user requestToUpdate;
}

}
