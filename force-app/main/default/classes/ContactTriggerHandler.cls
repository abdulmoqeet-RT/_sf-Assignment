public class ContactTriggerHandler {
  public static void handleAfterInsert(List<Contact> contacts) {
    Set<Id> contactIds = new Set<Id>();

    for (Contact con : contacts) {
      // Every Contact with an Account
      // should get an external User.
      if (con.AccountId != null) {
        contactIds.add(con.Id);
      }
    }

    // Start a separate transaction for User creation.
    if (!contactIds.isEmpty()) {
      System.enqueueJob(new CustomerUserQueueable(contactIds));
    }
  }
}
