
public with sharing class RequestCommentService {

    // Create a comment on a support request
    public static Id createComment(
        Id requestId,
        String commentBody,
        String visibility
    ) {

        if (requestId == null) {
            throw new AuraHandledException('Request ID is required.');
        }

        if (String.isBlank(commentBody)) {
            throw new AuraHandledException('Comment cannot be empty.');
        }

        if (visibility != 'Public' && visibility != 'Internal') {
            throw new AuraHandledException('Invalid comment visibility.');
        }

        // Confirm that the user can access the parent request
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

        // Customers cannot create internal comments
        if (UserInfo.getUserType() != 'Standard' &&
            visibility == 'Internal') {
            throw new AuraHandledException(
                'External users cannot create internal comments.'
            );
        }

        Request_Comment__c newComment = new Request_Comment__c(
            Support_Request__c = requestId,
            Comment_Body__c = commentBody,
            Visibility__c = visibility
        );

        insert as user newComment;

        return newComment.Id;
    }


    // Retrieve comments visible to the current user
    public static List<Request_Comment__c> getComments(Id requestId) {

        if (requestId == null) {
            throw new AuraHandledException('Request ID is required.');
        }

        Boolean isInternalUser =
            UserInfo.getUserType() == 'Standard';

        if (isInternalUser) {

            return [
                SELECT Id, Comment_Body__c, Visibility__c, CreatedDate,
                       CreatedBy.Name
                FROM Request_Comment__c
                WHERE Support_Request__c = :requestId
                WITH USER_MODE
                ORDER BY CreatedDate ASC
            ];

        } else {

            return [
                SELECT Id, Comment_Body__c, Visibility__c, CreatedDate,
                       CreatedBy.Name
                FROM Request_Comment__c
                WHERE Support_Request__c = :requestId
                AND Visibility__c = 'Public'
                WITH USER_MODE
                ORDER BY CreatedDate ASC
            ];
        }
    }
}
