public without sharing class CustomerUserQueueable implements Queueable {
  private Set<Id> contactIds;

  // Replace with your actual external-user profile name.
  private static final String PROFILE_NAME = 'Customer Community User';

  // Temporary testing email.
  private static final String TEST_EMAIL = 'abdulmoqeet@rolustech.com';

  public CustomerUserQueueable(Set<Id> contactIds) {
    this.contactIds = contactIds;
  }

  public void execute(QueueableContext context) {
    // 1. Retrieve the Contacts.
    List<Contact> contacts = [
      SELECT Id, FirstName, LastName, AccountId
      FROM Contact
      WHERE Id IN :contactIds
    ];

    // 2. Find the external-user Profile.
    List<Profile> profiles = [
      SELECT Id, Name, UserLicense.Name
      FROM Profile
      WHERE Name = :PROFILE_NAME
      LIMIT 1
    ];

    if (profiles.isEmpty()) {
      System.debug(
        LoggingLevel.ERROR,
        'External-user Profile not found: ' + PROFILE_NAME
      );
      return;
    }

    Id externalProfileId = profiles[0].Id;

    // 3. Find Contacts that already have a User.
    Set<Id> existingContactIds = new Set<Id>();

    for (User existingUser : [
      SELECT ContactId
      FROM User
      WHERE ContactId IN :contactIds
    ]) {
      existingContactIds.add(existingUser.ContactId);
    }

    // 4. Prepare the new User records.
    List<User> usersToCreate = new List<User>();

    for (Contact con : contacts) {
      if (existingContactIds.contains(con.Id)) {
        continue;
      }

      if (String.isBlank(con.LastName) || con.AccountId == null) {
        continue;
      }

      String firstName = String.isBlank(con.FirstName) ? '' : con.FirstName;

      User newUser = new User();

      newUser.FirstName = firstName;
      newUser.LastName = con.LastName;

      // Same email for testing.
      newUser.Email = TEST_EMAIL;

      // Unique Salesforce username.
      newUser.Username = 'portal.' + String.valueOf(con.Id) + '@rolustech.com';

      newUser.Alias = 'p' + String.valueOf(con.Id).right(7);

      newUser.CommunityNickname = 'portal' + String.valueOf(con.Id);

      newUser.ProfileId = externalProfileId;

      // Link the external User to the Contact.
      newUser.ContactId = con.Id;

      newUser.EmailEncodingKey = 'UTF-8';
      newUser.LanguageLocaleKey = 'en_US';
      newUser.LocaleSidKey = 'en_US';
      newUser.TimeZoneSidKey = 'Asia/Karachi';

      newUser.IsActive = true;

      // Request Salesforce's standard user email notification.
      Database.DMLOptions options = new Database.DMLOptions();

      options.EmailHeader.triggerUserEmail = true;

      newUser.setOptions(options);

      usersToCreate.add(newUser);
    }

    // 5. Insert all prepared Users.
    if (!usersToCreate.isEmpty()) {
      Database.SaveResult[] results = Database.insert(usersToCreate, false);

      // 6. Check the results.
      for (Integer i = 0; i < results.size(); i++) {
        if (results[i].isSuccess()) {
          System.debug('User created successfully: ' + results[i].getId());
        } else {
          for (Database.Error err : results[i].getErrors()) {
            System.debug(
              LoggingLevel.ERROR,
              'User creation failed: ' + err.getMessage()
            );
          }
        }
      }
    }
  }
}
