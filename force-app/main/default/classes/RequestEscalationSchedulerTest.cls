
@IsTest
private class RequestEscalationSchedulerTest {

    // Test that Salesforce can schedule our scheduler.
    @IsTest
    static void testSchedulerCanBeScheduled() {

        Test.startTest();

        String jobId = System.schedule(
            'Test SLA Escalation Scheduler',
            '0 0 0 1 1 ? 2099',
            new RequestEscalationScheduler()
        );

        Test.stopTest();

        CronTrigger scheduledJob = [
            SELECT Id, State
            FROM CronTrigger
            WHERE Id = :jobId
        ];

        System.assertNotEquals(
            null,
            scheduledJob.Id,
            'The scheduler should be registered successfully.'
        );
    }

    // Test that the scheduler launches the batch.
    @IsTest
    static void testSchedulerLaunchesBatch() {

        Account acc = new Account(
            Name = 'Scheduler Test Account'
        );
        insert acc;

        Contact con = new Contact(
            FirstName = 'Scheduler',
            LastName = 'Customer',
            AccountId = acc.Id,
            Email = 'scheduler.customer@example.com'
        );
        insert con;

        Support_Request__c request =
            new Support_Request__c(
                Subject__c = 'Scheduler Test',
                Description__c = 'Testing scheduled escalation.',
                Category__c = 'Technical',
                Priority__c = 'High',
                Account__c = acc.Id,
                Contact__c = con.Id,
                Status__c = 'New',
                SLA_Deadline__c = System.now().addHours(-2),
                Escalated__c = false
            );

        insert request;

        Test.startTest();

        // Directly invoke the scheduler's execute method.
        // This lets the test process the batch it launches.
        RequestEscalationScheduler scheduler =
            new RequestEscalationScheduler();

        scheduler.execute(null);

        Test.stopTest();

        Support_Request__c updatedRequest = [
            SELECT Escalated__c
            FROM Support_Request__c
            WHERE Id = :request.Id
        ];

        System.assertEquals(
            true,
            updatedRequest.Escalated__c,
            'The scheduler should launch the batch and escalate overdue requests.'
        );
    }
}
