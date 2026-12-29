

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


}
