
@IsTest
private class SupportRequestServiceTest {

    @TestSetup
    static void setupData() {
        Account acc = SupportTestDataFactory.createAccount();
        Contact con = SupportTestDataFactory.createContact(acc.Id);

        SupportTestDataFactory.createRequest(acc.Id, con.Id);
    }

    // Test SLA deadline calculation.
    @IsTest
    static void testCalculateSlaDeadline() {

        Datetime beforeCalculation = System.now();

        Datetime deadline =
            SupportRequestService.calculateSlaDeadline('High');

        Datetime afterCalculation = System.now();

        System.assertNotEquals(
            null,
            deadline,
            'SLA deadline should be calculated.'
        );

        System.assert(
            deadline >= beforeCalculation.addHours(8) &&
            deadline <= afterCalculation.addHours(8),
            'High priority should have an 8-hour SLA.'
        );
    }

    // Test successful request creation.
    @IsTest
    static void testCreateRequest() {

        Account acc = SupportTestDataFactory.createAccount();
        Contact con = SupportTestDataFactory.createContact(acc.Id);

        Support_Request__c request = new Support_Request__c(
            Subject__c = 'New Test Request',
            Description__c = 'Testing request creation.',
            Category__c = 'Technical',
            Priority__c = 'Critical',
            Account__c = acc.Id,
            Contact__c = con.Id
        );

        Test.startTest();

        Id requestId =
            SupportRequestService.createRequest(request);

        Test.stopTest();

        Support_Request__c savedRequest = [
            SELECT Id, Status__c, Priority__c,
                   Escalated__c, SLA_Deadline__c
            FROM Support_Request__c
            WHERE Id = :requestId
        ];

        System.assertEquals(
            'New',
            savedRequest.Status__c
        );

        System.assertEquals(
            'Critical',
            savedRequest.Priority__c
        );

        System.assertEquals(
            false,
            savedRequest.Escalated__c
        );

        System.assertNotEquals(
            null,
            savedRequest.SLA_Deadline__c
        );
    }

    // Test rejection when subject is missing.
    @IsTest
    static void testCreateRequestWithoutSubject() {

        Account acc = SupportTestDataFactory.createAccount();
        Contact con = SupportTestDataFactory.createContact(acc.Id);

        Support_Request__c request = new Support_Request__c(
            Description__c = 'Missing subject.',
            Category__c = 'Technical',
            Priority__c = 'High',
            Account__c = acc.Id,
            Contact__c = con.Id
        );

        Boolean exceptionThrown = false;

        Test.startTest();

        try {
            SupportRequestService.createRequest(request);
        } catch (Exception e) {
            exceptionThrown = true;
        }

        Test.stopTest();

        System.assertEquals(
            true,
            exceptionThrown,
            'Creation should fail when subject is missing.'
        );
    }

    // Test valid status transitions.
    @IsTest
    static void testValidStatusTransitions() {

        Test.startTest();

        SupportRequestService.validateStatusTransition(
            'New',
            'In Progress'
        );

        SupportRequestService.validateStatusTransition(
            'In Progress',
            'Waiting on Customer'
        );

        SupportRequestService.validateStatusTransition(
            'In Progress',
            'Resolved'
        );

        SupportRequestService.validateStatusTransition(
            'Resolved',
            'Closed'
        );

        Test.stopTest();

        System.assert(true, 'Valid transitions should succeed.');
    }

    // Test invalid status transition.
    @IsTest
    static void testInvalidStatusTransition() {

        Boolean exceptionThrown = false;

        Test.startTest();

        try {
            SupportRequestService.validateStatusTransition(
                'New',
                'Closed'
            );
        } catch (Exception e) {
            exceptionThrown = true;
        }

        Test.stopTest();

        System.assertEquals(
            true,
            exceptionThrown,
            'New to Closed should not be allowed.'
        );
    }

    // Test missing priority during SLA calculation.
    @IsTest
    static void testCalculateSlaWithoutPriority() {

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.calculateSlaDeadline(null);
        } catch (Exception e) {
            exceptionThrown = true;
        }

        System.assertEquals(
            true,
            exceptionThrown,
            'Priority is required.'
        );
    }


    // Test null request.
    @IsTest
    static void testCreateRequestWithNullRecord() {

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.createRequest(null);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(true, exceptionThrown);
    }


    // Test missing description.
    @IsTest
    static void testCreateRequestWithoutDescription() {

        Account acc = SupportTestDataFactory.createAccount();
        Contact con = SupportTestDataFactory.createContact(acc.Id);

        Support_Request__c request = new Support_Request__c(
            Subject__c = 'Missing Description',
            Category__c = 'Technical',
            Priority__c = 'High',
            Account__c = acc.Id,
            Contact__c = con.Id
        );

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.createRequest(request);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(true, exceptionThrown);
    }


    // Test missing category.
    @IsTest
    static void testCreateRequestWithoutCategory() {

        Account acc = SupportTestDataFactory.createAccount();
        Contact con = SupportTestDataFactory.createContact(acc.Id);

        Support_Request__c request = new Support_Request__c(
            Subject__c = 'Missing Category',
            Description__c = 'Testing missing category.',
            Priority__c = 'High',
            Account__c = acc.Id,
            Contact__c = con.Id
        );

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.createRequest(request);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(true, exceptionThrown);
    }


    // Test missing priority.
    @IsTest
    static void testCreateRequestWithoutPriority() {

        Account acc = SupportTestDataFactory.createAccount();
        Contact con = SupportTestDataFactory.createContact(acc.Id);

        Support_Request__c request = new Support_Request__c(
            Subject__c = 'Missing Priority',
            Description__c = 'Testing missing priority.',
            Category__c = 'Technical',
            Account__c = acc.Id,
            Contact__c = con.Id
        );

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.createRequest(request);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(true, exceptionThrown);
    }


    // Test missing Account and Contact.
    @IsTest
    static void testCreateRequestWithoutAccountAndContact() {

        Support_Request__c request = new Support_Request__c(
            Subject__c = 'Missing Relationship',
            Description__c = 'Testing missing account and contact.',
            Category__c = 'Technical',
            Priority__c = 'High'
        );

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.createRequest(request);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(true, exceptionThrown);
    }


    // Test Contact belonging to a different Account.
    @IsTest
    static void testCreateRequestWithWrongContactAccount() {

        Account firstAccount = SupportTestDataFactory.createAccount();
        Account secondAccount = SupportTestDataFactory.createAccount();

        Contact contact =
            SupportTestDataFactory.createContact(secondAccount.Id);

        Support_Request__c request = new Support_Request__c(
            Subject__c = 'Wrong Contact Account',
            Description__c = 'Testing contact account validation.',
            Category__c = 'Technical',
            Priority__c = 'High',
            Account__c = firstAccount.Id,
            Contact__c = contact.Id
        );

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.createRequest(request);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(true, exceptionThrown);
    }


    // Test unknown SLA priority.
    @IsTest
    static void testCalculateSlaWithUnknownPriority() {

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.calculateSlaDeadline(
                'UnknownPriority'
            );
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(
            true,
            exceptionThrown,
            'Unknown priority should not have an SLA configuration.'
        );
    }


    // Test same-status transition.
    @IsTest
    static void testSameStatusTransition() {

        Test.startTest();

        SupportRequestService.validateStatusTransition(
            'In Progress',
            'In Progress'
        );

        Test.stopTest();

        System.assert(true, 'Same status should be allowed.');
    }


    // Test missing status values.
    @IsTest
    static void testStatusTransitionWithoutValues() {

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.validateStatusTransition(
                null,
                'In Progress'
            );
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(true, exceptionThrown);
    }


    // Test missing request ID when updating status.
    @IsTest
    static void testUpdateStatusWithoutRequestId() {

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.updateStatus(
                null,
                'In Progress'
            );
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(true, exceptionThrown);
    }


    // Test missing status when updating.
    @IsTest
    static void testUpdateStatusWithoutNewStatus() {

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.updateStatus(
                UserInfo.getUserId(),
                null
            );
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(true, exceptionThrown);
    }


    // Test missing request ID when updating priority.
    @IsTest
    static void testUpdatePriorityWithoutRequestId() {

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.updatePriority(
                null,
                'High'
            );
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(true, exceptionThrown);
    }


    // Test missing priority when updating.
    @IsTest
    static void testUpdatePriorityWithoutNewPriority() {

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.updatePriority(
                UserInfo.getUserId(),
                null
            );
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(true, exceptionThrown);
    }


    // Test unknown priority during request update.
    @IsTest
    static void testUpdatePriorityWithUnknownValue() {

        Support_Request__c request = [
            SELECT Id
            FROM Support_Request__c
            LIMIT 1
        ];

        Boolean exceptionThrown = false;

        try {
            SupportRequestService.updatePriority(
                request.Id,
                'UnknownPriority'
            );
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        System.assertEquals(true, exceptionThrown);
    }

}
