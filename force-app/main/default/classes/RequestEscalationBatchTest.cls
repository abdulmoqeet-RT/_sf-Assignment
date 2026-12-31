
@IsTest
private class RequestEscalationBatchTest {

    // Test that only eligible overdue requests are escalated.
    @IsTest
    static void testEscalatesOnlyEligibleRequests() {

        // Create test Account.
        Account acc = new Account(
            Name = 'Escalation Test Account'
        );
        insert acc;

        // Create test Contact.
        Contact con = new Contact(
            FirstName = 'Escalation',
            LastName = 'Customer',
            AccountId = acc.Id,
            Email = 'escalation.customer@example.com'
        );
        insert con;

        Datetime pastDeadline = System.now().addHours(-2);
        Datetime futureDeadline = System.now().addHours(5);

        // Create different types of support requests.
        List<Support_Request__c> requests =
            new List<Support_Request__c>{

                // Overdue and still open: should be escalated.
                new Support_Request__c(
                    Subject__c = 'Overdue New',
                    Description__c = 'Overdue active request.',
                    Category__c = 'Technical',
                    Priority__c = 'High',
                    Account__c = acc.Id,
                    Contact__c = con.Id,
                    Status__c = 'New',
                    SLA_Deadline__c = pastDeadline,
                    Escalated__c = false
                ),

                // Future deadline: should not be escalated.
                new Support_Request__c(
                    Subject__c = 'Future New',
                    Description__c = 'Request within SLA.',
                    Category__c = 'Technical',
                    Priority__c = 'High',
                    Account__c = acc.Id,
                    Contact__c = con.Id,
                    Status__c = 'New',
                    SLA_Deadline__c = futureDeadline,
                    Escalated__c = false
                ),

                // Resolved request: should not be escalated.
                new Support_Request__c(
                    Subject__c = 'Overdue Done',
                    Description__c = 'Already resolved request.',
                    Category__c = 'Technical',
                    Priority__c = 'High',
                    Account__c = acc.Id,
                    Contact__c = con.Id,
                    Status__c = 'Resolved',
                    SLA_Deadline__c = pastDeadline,
                    Escalated__c = false
                ),

                // Closed request: should not be escalated.
                new Support_Request__c(
                    Subject__c = 'Overdue Closed',
                    Description__c = 'Already closed request.',
                    Category__c = 'Technical',
                    Priority__c = 'High',
                    Account__c = acc.Id,
                    Contact__c = con.Id,
                    Status__c = 'Closed',
                    SLA_Deadline__c = pastDeadline,
                    Escalated__c = false
                ),

                // Already escalated: should remain unchanged.
                new Support_Request__c(
                    Subject__c = 'Already Escalated',
                    Description__c = 'Previously escalated request.',
                    Category__c = 'Technical',
                    Priority__c = 'High',
                    Account__c = acc.Id,
                    Contact__c = con.Id,
                    Status__c = 'New',
                    SLA_Deadline__c = pastDeadline,
                    Escalated__c = true
                )
            };

        insert requests;

        // Execute the batch.
        Test.startTest();

        Database.executeBatch(
            new RequestEscalationBatch(),
            200
        );

        Test.stopTest();

        // Retrieve updated records.
        Map<String, Support_Request__c> results =
            new Map<String, Support_Request__c>();

        for (Support_Request__c request : [
            SELECT Subject__c, Escalated__c
            FROM Support_Request__c
            WHERE Id IN :requests
        ]) {
            results.put(request.Subject__c, request);
        }

        // Verify overdue active request was escalated.
        System.assertEquals(
            true,
            results.get('Overdue New').Escalated__c,
            'Overdue active request should be escalated.'
        );

        // Verify future request was not escalated.
        System.assertEquals(
            false,
            results.get('Future New').Escalated__c,
            'Request with a future deadline should not be escalated.'
        );

        // Verify resolved request was not escalated.
        System.assertEquals(
            false,
            results.get('Overdue Done').Escalated__c,
            'Resolved request should not be escalated.'
        );

        // Verify closed request was not escalated.
        System.assertEquals(
            false,
            results.get('Overdue Closed').Escalated__c,
            'Closed request should not be escalated.'
        );

        // Verify previously escalated request remains escalated.
        System.assertEquals(
            true,
            results.get('Already Escalated').Escalated__c,
            'Previously escalated request should remain escalated.'
        );
    }
}
