
public with sharing class SupportManagerDashboardController {

    // Dashboard data returned to the LWC
    public class DashboardData {

        @AuraEnabled public Integer totalCount { get; set; }
        @AuraEnabled public Integer assignedCount { get; set; }
        @AuraEnabled public Integer unassignedCount { get; set; }
        @AuraEnabled public Integer completedCount { get; set; }
        @AuraEnabled public Integer overdueCount { get; set; }

        @AuraEnabled public List<Support_Request__c> assignedRequests { get; set; }
        @AuraEnabled public List<Support_Request__c> unassignedRequests { get; set; }
        @AuraEnabled public List<Support_Request__c> completedRequests { get; set; }
        @AuraEnabled public List<Support_Request__c> overdueRequests { get; set; }
    }


    // Retrieve dashboard information
    @AuraEnabled(cacheable=true)
    public static DashboardData getDashboardData() {

        DashboardData data = new DashboardData();

        data.totalCount = 0;
        data.assignedCount = 0;
        data.unassignedCount = 0;
        data.completedCount = 0;
        data.overdueCount = 0;

        data.assignedRequests = new List<Support_Request__c>();
        data.unassignedRequests = new List<Support_Request__c>();
        data.completedRequests = new List<Support_Request__c>();
        data.overdueRequests = new List<Support_Request__c>();


        // Retrieve requests accessible to the current manager
        List<Support_Request__c> requests = [
            SELECT Id,
                   Request_Number__c,
                   Subject__c,
                   Status__c,
                   Priority__c,
                   SLA_Deadline__c,
                   CreatedDate,
                   OwnerId,
                   Owner.Name
            FROM Support_Request__c
            WITH USER_MODE
            ORDER BY CreatedDate DESC
        ];

        data.totalCount = requests.size();


        // Collect request owner IDs
        Set<Id> ownerIds = new Set<Id>();

        for (Support_Request__c request : requests) {
            ownerIds.add(request.OwnerId);
        }


        // Identify Support Agent owners
        Set<Id> agentOwnerIds = new Set<Id>();

        if (!ownerIds.isEmpty()) {

            for (User agent : [
                SELECT Id
                FROM User
                WHERE Id IN :ownerIds
                AND UserRole.Name = 'Support Agent'
                AND Profile.Name = 'Support Agent Profile'
                WITH USER_MODE
            ]) {
                agentOwnerIds.add(agent.Id);
            }
        }


        // Identify external customer owners
        Set<Id> customerOwnerIds = new Set<Id>();

        if (!ownerIds.isEmpty()) {

            for (User owner : [
                SELECT Id, UserType
                FROM User
                WHERE Id IN :ownerIds
                WITH USER_MODE
            ]) {

                if (owner.UserType != 'Standard') {
                    customerOwnerIds.add(owner.Id);
                }
            }
        }


        Datetime currentTime = System.now();


        // Calculate counts and prepare request lists
        for (Support_Request__c request : requests) {

            Boolean isCompleted =
                request.Status__c == 'Resolved' ||
                request.Status__c == 'Closed';


            // Assigned to a Support Agent
            if (agentOwnerIds.contains(request.OwnerId)) {

                data.assignedCount++;
                data.assignedRequests.add(request);
            }


            // Still owned by a customer
            if (customerOwnerIds.contains(request.OwnerId)) {

                data.unassignedCount++;
                data.unassignedRequests.add(request);
            }


            // Completed requests
            if (isCompleted) {

                data.completedCount++;
                data.completedRequests.add(request);
            }


            // Overdue requests
            if (
                !isCompleted &&
                request.SLA_Deadline__c != null &&
                request.SLA_Deadline__c < currentTime
            ) {

                data.overdueCount++;
                data.overdueRequests.add(request);
            }
        }

        return data;
    }
}
