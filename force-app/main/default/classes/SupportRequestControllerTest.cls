
@IsTest
private class SupportRequestControllerTest {

    // Create test data.
    @TestSetup
    static void setupData() {

        Profile agentProfile = [
            SELECT Id
            FROM Profile
            WHERE Name = 'Support Agent Profile'
            LIMIT 1
        ];

        UserRole agentRole = [
            SELECT Id
            FROM UserRole
            WHERE Name = 'Support Agent'
            LIMIT 1
        ];

        String uniqueValue = String.valueOf(
            DateTime.now().getTime()
        );

        User agent = new User(
            FirstName = 'Test',
            LastName = 'Controller Agent',
            Alias = 'ctrlagt',
            Email = 'controller.' + uniqueValue + '@example.com',
            Username = 'controller.' + uniqueValue + '@example.com',
            CommunityNickname = 'ctrlagt' + uniqueValue,
            ProfileId = agentProfile.Id,
            UserRoleId = agentRole.Id,
            TimeZoneSidKey = 'Asia/Karachi',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );

        insert agent;

        // Create business records separately from User DML.
        System.runAs(new User(Id = UserInfo.getUserId())) {

            Account acc = new Account(
                Name = 'Controller Test Account'
            );
            insert acc;

            Contact con = new Contact(
                FirstName = 'Controller',
                LastName = 'Customer',
                AccountId = acc.Id,
                Email = 'controller.customer@example.com'
            );
            insert con;

            Support_Request__c request =
                new Support_Request__c(
                    Subject__c = 'Controller Test',
                    Description__c = 'Testing controller methods.',
                    Category__c = 'Technical',
                    Priority__c = 'High',
                    Account__c = acc.Id,
                    Contact__c = con.Id,
                    Status__c = 'New',
                    SLA_Deadline__c = System.now().addHours(8),
                    Escalated__c = false
                );

            insert request;

            Request_Comment__c comment =
                new Request_Comment__c(
                    Support_Request__c = request.Id,
                    Comment_Body__c = 'Test public comment.',
                    Visibility__c = 'Public'
                );

            insert comment;
        }
    }

    // Test retrieving accessible requests.
    @IsTest
    static void testGetRequests() {

        Test.startTest();

        List<Support_Request__c> requests =
            SupportRequestController.getRequests();

        Test.stopTest();

        System.assert(
            requests.size() > 0,
            'Controller should return accessible requests.'
        );
    }

    // Test retrieving one request.
    @IsTest
    static void testGetRequestDetails() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            WHERE Subject__c = 'Controller Test'
            LIMIT 1
        ];

        Test.startTest();

        Support_Request__c result =
            SupportRequestController.getRequestDetails(
                request.Id
            );

        Test.stopTest();

        System.assertEquals(
            request.Id,
            result.Id,
            'Controller should return the requested record.'
        );
    }

    // Test missing request ID for details.
    @IsTest
    static void testGetRequestDetailsWithoutId() {

        Boolean exceptionThrown = false;

        try {
            SupportRequestController.getRequestDetails(null);
        } catch (Exception e) {
            exceptionThrown = true;
        }

        System.assertEquals(
            true,
            exceptionThrown,
            'Missing request ID should be rejected.'
        );
    }

    // Test retrieving comments.
    @IsTest
    static void testGetComments() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            WHERE Subject__c = 'Controller Test'
            LIMIT 1
        ];

        Test.startTest();

        List<Request_Comment__c> comments =
            SupportRequestController.getComments(request.Id);

        Test.stopTest();

        System.assert(
            comments.size() > 0,
            'Controller should return accessible comments.'
        );
    }

    // Test creating a public comment.
    @IsTest
    static void testCreateComment() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            WHERE Subject__c = 'Controller Test'
            LIMIT 1
        ];

        Test.startTest();

        Id commentId = SupportRequestController.createComment(
            request.Id,
            'Comment created through controller.',
            'Public'
        );

        Test.stopTest();

        Request_Comment__c createdComment = [
            SELECT Id, Comment_Body__c
            FROM Request_Comment__c
            WHERE Id = :commentId
        ];

        System.assertEquals(
            'Comment created through controller.',
            createdComment.Comment_Body__c
        );
    }

    // Test updating request status.
    @IsTest
    static void testUpdateRequestStatus() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            WHERE Subject__c = 'Controller Test'
            LIMIT 1
        ];

        Test.startTest();

        SupportRequestController.updateRequestStatus(
            request.Id,
            'In Progress'
        );

        Test.stopTest();

        Support_Request__c updatedRequest = [
            SELECT Status__c
            FROM Support_Request__c
            WHERE Id = :request.Id
        ];

        System.assertEquals(
            'In Progress',
            updatedRequest.Status__c
        );
    }

    // Test updating request priority.
    @IsTest
    static void testUpdateRequestPriority() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            WHERE Subject__c = 'Controller Test'
            LIMIT 1
        ];

        Test.startTest();

        SupportRequestController.updateRequestPriority(
            request.Id,
            'Medium'
        );

        Test.stopTest();

        Support_Request__c updatedRequest = [
            SELECT Priority__c
            FROM Support_Request__c
            WHERE Id = :request.Id
        ];

        System.assertEquals(
            'Medium',
            updatedRequest.Priority__c
        );
    }

    // Test retrieving assignable agents.
    @IsTest
    static void testGetAssignableAgents() {

        Test.startTest();

        List<User> agents =
            SupportRequestController.getAssignableAgents();

        Test.stopTest();

        System.assert(
            agents.size() > 0,
            'Controller should return eligible support agents.'
        );
    }

    // Test assigning a request to an agent.
    @IsTest
    static void testAssignRequest() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            WHERE Subject__c = 'Controller Test'
            LIMIT 1
        ];

        User agent = [
            SELECT Id
            FROM User
            WHERE LastName = 'Controller Agent'
            LIMIT 1
        ];

        Test.startTest();

        SupportRequestController.assignRequest(
            request.Id,
            agent.Id
        );

        Test.stopTest();

        Support_Request__c updatedRequest = [
            SELECT OwnerId
            FROM Support_Request__c
            WHERE Id = :request.Id
        ];

        System.assertEquals(
            agent.Id,
            updatedRequest.OwnerId
        );
    }

    // Test customer request creation without a Contact.
    @IsTest
    static void testCreateRequestWithoutContact() {

        Boolean exceptionThrown = false;

        try {
            SupportRequestController.createRequest(
                'Test Request',
                'Testing request creation.',
                'Technical',
                'High'
            );
        } catch (Exception e) {
            exceptionThrown = true;
        }

        System.assertEquals(
            true,
            exceptionThrown,
            'A user without a Contact should not create a customer request.'
        );
    }
}
