
@IsTest
private class SupportManagerDashboardControllerTest {

    @TestSetup
    static void setupData() {

        Account acc = new Account(
            Name = 'Dashboard Test Account'
        );
        insert acc;

        Contact con = new Contact(
            FirstName = 'Dashboard',
            LastName = 'Customer',
            AccountId = acc.Id,
            Email = 'dashboard.customer@example.com'
        );
        insert con;

        List<Support_Request__c> requests =
            new List<Support_Request__c>();

        // Assigned-style request owned by the running user.
        requests.add(new Support_Request__c(
            Subject__c = 'Assigned Test',
            Description__c = 'Assigned dashboard test.',
            Category__c = 'Technical',
            Priority__c = 'High',
            Account__c = acc.Id,
            Contact__c = con.Id,
            Status__c = 'New',
            SLA_Deadline__c = System.now().addHours(5),
            OwnerId = UserInfo.getUserId()
        ));

        // Completed request.
        requests.add(new Support_Request__c(
            Subject__c = 'Completed Test',
            Description__c = 'Completed dashboard test.',
            Category__c = 'Billing',
            Priority__c = 'Medium',
            Account__c = acc.Id,
            Contact__c = con.Id,
            Status__c = 'Resolved',
            SLA_Deadline__c = System.now().addHours(-2),
            OwnerId = UserInfo.getUserId()
        ));

        // Overdue active request.
        requests.add(new Support_Request__c(
            Subject__c = 'Overdue Test',
            Description__c = 'Overdue dashboard test.',
            Category__c = 'Bug Report',
            Priority__c = 'Critical',
            Account__c = acc.Id,
            Contact__c = con.Id,
            Status__c = 'In Progress',
            SLA_Deadline__c = System.now().addHours(-3),
            OwnerId = UserInfo.getUserId()
        ));

        insert requests;
    }


    @IsTest
    static void testDashboardReturnsData() {

        Test.startTest();

        SupportManagerDashboardController.DashboardData result =
            SupportManagerDashboardController.getDashboardData();

        Test.stopTest();

        System.assertNotEquals(
            null,
            result,
            'Dashboard data should be returned.'
        );

        System.assertEquals(
            3,
            result.totalCount,
            'Dashboard should return three accessible requests.'
        );

        System.assertEquals(
            1,
            result.completedCount,
            'One request should be completed.'
        );

        System.assertEquals(
            1,
            result.overdueCount,
            'One active request should be overdue.'
        );

        System.assertEquals(
            1,
            result.completedRequests.size(),
            'Completed request list should contain one request.'
        );

        System.assertEquals(
            1,
            result.overdueRequests.size(),
            'Overdue request list should contain one request.'
        );
    }


    @IsTest
    static void testDashboardListsAreInitialized() {

        SupportManagerDashboardController.DashboardData result =
            SupportManagerDashboardController.getDashboardData();

        System.assertNotEquals(null, result.assignedRequests);
        System.assertNotEquals(null, result.unassignedRequests);
        System.assertNotEquals(null, result.completedRequests);
        System.assertNotEquals(null, result.overdueRequests);
    }
}
