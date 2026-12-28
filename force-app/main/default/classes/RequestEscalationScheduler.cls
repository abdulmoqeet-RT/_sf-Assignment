public with sharing class RequestEscalationScheduler
    implements Schedulable {

    public void execute(SchedulableContext sc) {

        RequestEscalationBatch escalationBatch =
            new RequestEscalationBatch();

        Database.executeBatch(escalationBatch, 200);
    }
}