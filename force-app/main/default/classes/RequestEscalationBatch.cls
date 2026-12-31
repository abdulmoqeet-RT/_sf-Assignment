public without sharing class RequestEscalationBatch
    implements Database.Batchable<SObject> {

    // Find overdue requests
    public Database.QueryLocator start(Database.BatchableContext bc) {

        return Database.getQueryLocator([
            SELECT Id, Subject__c, Status__c,
                   Priority__c, SLA_Deadline__c, Escalated__c
            FROM Support_Request__c
            WHERE SLA_Deadline__c <= :System.now()
            AND Escalated__c = false
            AND Status__c != 'Resolved'
            AND Status__c != 'Closed'
        ]);
    }

    // Mark requests as escalated
    public void execute(
        Database.BatchableContext bc,
        List<SObject> scope
    ) {
        List<Support_Request__c> requestsToUpdate =
            new List<Support_Request__c>();

        for (SObject record : scope) {
            Support_Request__c request =
                (Support_Request__c) record;

            request.Escalated__c = true;
            requestsToUpdate.add(request);
        }

       Database.SaveResult[] results =
    Database.update(requestsToUpdate, false);
    }

    // Runs after all batches finish
    public void finish(Database.BatchableContext bc) {
        System.debug('Request escalation batch completed.');
    }
}