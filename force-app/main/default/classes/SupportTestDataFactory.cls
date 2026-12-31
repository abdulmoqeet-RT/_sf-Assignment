
@IsTest
public class SupportTestDataFactory {

    // Creates an Account for test records.
    public static Account createAccount() {
        Account acc = new Account(
            Name = 'Test Customer Account'
        );
        insert acc;
        return acc;
    }

    // Creates a Contact connected to the Account.
   
public static Contact createContact(Id accountId) {

    String uniqueValue = String.valueOf(accountId);

    Contact con = new Contact(
        FirstName = 'Test',
        LastName = 'Customer ' + uniqueValue,
        AccountId = accountId,
        Email = 'testcustomer.' + uniqueValue + '@example.com'
    );

    insert con;
    return con;
}

    // Creates a Support Request with valid field values.
    public static Support_Request__c createRequest(
        Id accountId,
        Id contactId
    ) {
        Support_Request__c request = new Support_Request__c(
            Subject__c = 'Test Support Request',
            Description__c = 'This is a test support request.',
            Category__c = 'Technical',
            Priority__c = 'High',
            Account__c = accountId,
            Contact__c = contactId,
            Status__c = 'New',
            SLA_Deadline__c = System.now().addHours(8),
            Escalated__c = false
        );

        insert request;
        return request;
    }

    // Creates a comment on a Support Request.
    public static Request_Comment__c createComment(
        Id requestId,
        String visibility
    ) {
        Request_Comment__c comment = new Request_Comment__c(
            Support_Request__c = requestId,
            Comment_Body__c = 'This is a test comment.',
            Visibility__c = visibility
        );

        insert comment;
        return comment;
    }
}
