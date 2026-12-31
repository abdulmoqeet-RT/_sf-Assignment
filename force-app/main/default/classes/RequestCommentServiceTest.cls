
@IsTest
private class RequestCommentServiceTest {

    @TestSetup
    static void setupData() {

        Account acc = SupportTestDataFactory.createAccount();

        Contact con =
            SupportTestDataFactory.createContact(acc.Id);

        Support_Request__c request =
            SupportTestDataFactory.createRequest(
                acc.Id,
                con.Id
            );
    }

    // Test creating a public comment.
    @IsTest
    static void testCreatePublicComment() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            LIMIT 1
        ];

        Test.startTest();

        Id commentId = RequestCommentService.createComment(
            request.Id,
            'Customer-facing update.',
            'Public'
        );

        Test.stopTest();

        Request_Comment__c savedComment = [
            SELECT Id, Comment_Body__c, Visibility__c
            FROM Request_Comment__c
            WHERE Id = :commentId
        ];

        System.assertEquals(
            'Customer-facing update.',
            savedComment.Comment_Body__c
        );

        System.assertEquals(
            'Public',
            savedComment.Visibility__c
        );
    }

    // Test creating an internal comment.
    @IsTest
    static void testCreateInternalComment() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            LIMIT 1
        ];

        Test.startTest();

        Id commentId = RequestCommentService.createComment(
            request.Id,
            'Internal agent discussion.',
            'Internal'
        );

        Test.stopTest();

        Request_Comment__c savedComment = [
            SELECT Id, Visibility__c
            FROM Request_Comment__c
            WHERE Id = :commentId
        ];

        System.assertEquals(
            'Internal',
            savedComment.Visibility__c
        );
    }

    // Test that internal users can retrieve both comment types.
    @IsTest
    static void testGetComments() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            LIMIT 1
        ];

        RequestCommentService.createComment(
            request.Id,
            'Public message.',
            'Public'
        );

        RequestCommentService.createComment(
            request.Id,
            'Private agent message.',
            'Internal'
        );

        Test.startTest();

        List<Request_Comment__c> comments =
            RequestCommentService.getComments(request.Id);

        Test.stopTest();

        System.assertEquals(
            2,
            comments.size(),
            'Internal users should see both comment types.'
        );
    }

    // Test rejection of an invalid visibility value.
    @IsTest
    static void testInvalidVisibility() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            LIMIT 1
        ];

        Boolean exceptionThrown = false;

        try {
            RequestCommentService.createComment(
                request.Id,
                'Invalid visibility test.',
                'Private'
            );
        } catch (Exception e) {
            exceptionThrown = true;
        }

        System.assertEquals(
            true,
            exceptionThrown,
            'Invalid visibility should be rejected.'
        );
    }

    // Test rejection of an empty comment.
    @IsTest
    static void testEmptyComment() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            LIMIT 1
        ];

        Boolean exceptionThrown = false;

        try {
            RequestCommentService.createComment(
                request.Id,
                '   ',
                'Public'
            );
        } catch (Exception e) {
            exceptionThrown = true;
        }

        System.assertEquals(
            true,
            exceptionThrown,
            'An empty comment should be rejected.'
        );
    }

    // Test rejection of a missing request ID.
    @IsTest
    static void testMissingRequestId() {

        Boolean exceptionThrown = false;

        try {
            RequestCommentService.createComment(
                null,
                'Test comment.',
                'Public'
            );
        } catch (Exception e) {
            exceptionThrown = true;
        }

        System.assertEquals(
            true,
            exceptionThrown,
            'Request ID is required.'
        );
    }

    // Test retrieving comments without a request ID.
    @IsTest
    static void testGetCommentsWithoutRequestId() {

        Boolean exceptionThrown = false;

        try {
            RequestCommentService.getComments(null);
        } catch (Exception e) {
            exceptionThrown = true;
        }

        System.assertEquals(
            true,
            exceptionThrown,
            'Request ID is required.'
        );
    }
}
