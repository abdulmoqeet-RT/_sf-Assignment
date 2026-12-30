
public with sharing class RequestAssignmentService {

    
    public static void assignRequest(Id requestId,Id newOwnerId) 
    {

        if (requestId == null || newOwnerId == null) 
        {
            throw new AuraHandledException('Request ID and new owner are required.'    );
        }

        // Only internal users can assign requests
        if (UserInfo.getUserType() != 'Standard') 
        {
            throw new AuraHandledException('External users cannot assign support requests.');
        }

        // Check object and Owner field permissions
        if (!Schema.sObjectType.Support_Request__c.isUpdateable() 
        ||!Schema.sObjectType.Support_Request__c.fields.OwnerId.isUpdateable())
        {

            throw new AuraHandledException('You do not have permission to reassign requests.'    );
        }

        // Retrieve the request using current user's access
        List<Support_Request__c> requests = [
            SELECT Id, OwnerId
            FROM Support_Request__c
            WHERE Id = :requestId
            WITH USER_MODE
            LIMIT 1
        ];

        if (requests.isEmpty()) 
        {
            throw new AuraHandledException('Request not found or access denied.');
        }

        // Validate that the new owner is an active User or Queue
        Boolean validOwner = false;

if (newOwnerId.getSObjectType() == User.SObjectType) {

    List<User> users = [
        SELECT Id, Profile.Name
        FROM User
        WHERE Id = :newOwnerId
        AND IsActive = true
        AND Profile.Name = 'Support Agent Profile'
        WITH USER_MODE
        LIMIT 1
    ];

    validOwner = !users.isEmpty();
}
        else if (newOwnerId.getSObjectType() == Group.SObjectType) 
        {

            List<Group> queues = [
                SELECT Id
                FROM Group
                WHERE Id = :newOwnerId
                AND Type = 'Queue'
                WITH USER_MODE
                LIMIT 1
            ];

            validOwner = !queues.isEmpty();
        }

        if (!validOwner) 
        {
            throw new AuraHandledException('The selected owner is not a valid active user or queue.');
        }

        // Update only the owner field
        Support_Request__c requestToUpdate =
            new Support_Request__c(
                Id = requestId,
                OwnerId = newOwnerId
            );

        update as user requestToUpdate;
    }
    // Retrieve active users with the Support Agent Profile
public static List<User> getAssignableAgents() {

    // Only internal users can retrieve agents
    if (UserInfo.getUserType() != 'Standard') {
        throw new AuraHandledException(
            'External users cannot view available agents.'
        );
    }

    return [
    SELECT Id, Name
    FROM User
    WHERE IsActive = true
    AND UserRole.Name = 'Support Agent'
    AND Profile.Name = 'Support Agent Profile'
    WITH USER_MODE
    ORDER BY Name
];
}
}
