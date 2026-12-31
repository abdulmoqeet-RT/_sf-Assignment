
@IsTest
private class RequestAssignmentServiceTest {

    // Create test users and business records.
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

        User agent1 = new User(
            FirstName = 'Agent',
            LastName = 'One',
            Alias = 'agentone',
            Email = 'agent1.' + uniqueValue + '@example.com',
            Username = 'agent1.' + uniqueValue + '@example.com',
            CommunityNickname = 'agentone' + uniqueValue,
            ProfileId = agentProfile.Id,
            UserRoleId = agentRole.Id,
            TimeZoneSidKey = 'Asia/Karachi',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );

        User agent2 = new User(
            FirstName = 'Agent',
            LastName = 'Two',
            Alias = 'agenttwo',
            Email = 'agent2.' + uniqueValue + '@example.com',
            Username = 'agent2.' + uniqueValue + '@example.com',
            CommunityNickname = 'agenttwo' + uniqueValue,
            ProfileId = agentProfile.Id,
            UserRoleId = agentRole.Id,
            TimeZoneSidKey = 'Asia/Karachi',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );

        // Insert setup objects first.
        insert new List<User>{ agent1, agent2 };

        // Create non-setup records in a runAs context.
       System.runAs(new User(Id = UserInfo.getUserId())) {

            Account acc = new Account(
                Name = 'Assignment Test Account'
            );
            insert acc;

            Contact con = new Contact(
                FirstName = 'Assignment',
                LastName = 'Customer',
                AccountId = acc.Id,
                Email = 'assignment.customer@example.com'
            );
            insert con;

          Support_Request__c request =
    new Support_Request__c(
        Subject__c = 'Assignment Test',
        Description__c = 'Testing request assignment.',
        Category__c = 'Technical',
        Priority__c = 'High',
        Account__c = acc.Id,
        Contact__c = con.Id,
        Status__c = 'New',
        SLA_Deadline__c = System.now().addHours(8),
        Escalated__c = false,
        OwnerId = agent1.Id
    );

insert request;
        }
    }

    // Test successful reassignment.
    @IsTest
    static void testAssignRequest() {

        User agent1 = [
            SELECT Id
            FROM User
            WHERE LastName = 'One'
            AND FirstName = 'Agent'
            LIMIT 1
        ];

        User agent2 = [
            SELECT Id
            FROM User
            WHERE LastName = 'Two'
            AND FirstName = 'Agent'
            LIMIT 1
        ];

        Support_Request__c request = [
            SELECT Id, OwnerId
            FROM Support_Request__c
            WHERE Subject__c = 'Assignment Test'
            LIMIT 1
        ];

        System.runAs(agent1) {

            Test.startTest();

            RequestAssignmentService.assignRequest(
                request.Id,
                agent2.Id
            );

            Test.stopTest();
        }

        Support_Request__c updatedRequest = [
            SELECT OwnerId
            FROM Support_Request__c
            WHERE Id = :request.Id
        ];

        System.assertEquals(
            agent2.Id,
            updatedRequest.OwnerId,
            'Request should be assigned to the second agent.'
        );
    }

    // Test missing request ID.
    @IsTest
    static void testMissingRequestId() {

        User agent1 = [
            SELECT Id
            FROM User
            WHERE LastName = 'One'
            AND FirstName = 'Agent'
            LIMIT 1
        ];

        User agent2 = [
            SELECT Id
            FROM User
            WHERE LastName = 'Two'
            AND FirstName = 'Agent'
            LIMIT 1
        ];

        Boolean exceptionThrown = false;

        System.runAs(agent1) {
            try {
                RequestAssignmentService.assignRequest(
                    null,
                    agent2.Id
                );
            } catch (Exception e) {
                exceptionThrown = true;
            }
        }

        System.assertEquals(
            true,
            exceptionThrown,
            'Missing request ID should be rejected.'
        );
    }

    // Test missing new owner ID.
    @IsTest
    static void testMissingOwnerId() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            WHERE Subject__c = 'Assignment Test'
            LIMIT 1
        ];

        User agent1 = [
            SELECT Id
            FROM User
            WHERE LastName = 'One'
            AND FirstName = 'Agent'
            LIMIT 1
        ];

        Boolean exceptionThrown = false;

        System.runAs(agent1) {
            try {
                RequestAssignmentService.assignRequest(
                    request.Id,
                    null
                );
            } catch (Exception e) {
                exceptionThrown = true;
            }
        }

        System.assertEquals(
            true,
            exceptionThrown,
            'Missing owner ID should be rejected.'
        );
    }

    // Test invalid owner type.
    @IsTest
    static void testInvalidOwner() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            WHERE Subject__c = 'Assignment Test'
            LIMIT 1
        ];

        Account acc = [
            SELECT Id
            FROM Account
            WHERE Name = 'Assignment Test Account'
            LIMIT 1
        ];

        User agent1 = [
            SELECT Id
            FROM User
            WHERE LastName = 'One'
            AND FirstName = 'Agent'
            LIMIT 1
        ];

        Boolean exceptionThrown = false;

        System.runAs(agent1) {
            try {
                RequestAssignmentService.assignRequest(
                    request.Id,
                    acc.Id
                );
            } catch (Exception e) {
                exceptionThrown = true;
            }
        }

        System.assertEquals(
            true,
            exceptionThrown,
            'An Account cannot be used as a request owner.'
        );
    }

    // Test retrieving assignable agents.
    @IsTest
    static void testGetAssignableAgents() {

        User agent1 = [
            SELECT Id
            FROM User
            WHERE LastName = 'One'
            AND FirstName = 'Agent'
            LIMIT 1
        ];

        User agent2 = [
            SELECT Id
            FROM User
            WHERE LastName = 'Two'
            AND FirstName = 'Agent'
            LIMIT 1
        ];

        System.runAs(agent1) {

            Test.startTest();

            List<User> agents =
                RequestAssignmentService.getAssignableAgents();

            Test.stopTest();

            Set<Id> returnedIds = new Set<Id>();

            for (User agent : agents) {
                returnedIds.add(agent.Id);
            }

            System.assert(
                returnedIds.contains(agent1.Id),
                'First agent should be in the assignable list.'
            );

            System.assert(
                returnedIds.contains(agent2.Id),
                'Second agent should be in the assignable list.'
            );
        }
    }
}
