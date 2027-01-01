public with sharing class CustomListViewController {
  @AuraEnabled(cacheable=true)
  public static List<Contact> getContacts(
    String searchKey,
    String sortBy,
    String sortDirection
  ) {
    // Fields allowed for sorting.
    Set<String> allowedSortFields = new Set<String>{
      'Name',
      'FirstName',
      'LastName',
      'Email',
      'Phone',
      'Title'
    };

    // Use Name as the default sorting field.
    if (String.isBlank(sortBy) || !allowedSortFields.contains(sortBy)) {
      sortBy = 'Name';
    }

    // Allow only ASC or DESC.
    sortDirection = sortDirection != null &&
      sortDirection.toUpperCase() == 'DESC'
      ? 'DESC'
      : 'ASC';

    String query =
      'SELECT Id, Name, FirstName, LastName, ' +
      'Email, Phone, Title, Account.Name ' +
      'FROM Contact ';

    Map<String, Object> bindValues = new Map<String, Object>();

    // Search Contacts if a search value is provided.
    if (!String.isBlank(searchKey)) {
      query +=
        'WHERE Name LIKE :searchPattern ' +
        'OR Email LIKE :searchPattern ' +
        'OR Phone LIKE :searchPattern ';

      bindValues.put('searchPattern', '%' + searchKey.trim() + '%');
    }

    // Sort results and limit the number of records.
    query +=
      'ORDER BY ' +
      sortBy +
      ' ' +
      sortDirection +
      ' NULLS LAST LIMIT 200';

    // Execute while respecting the current user's permissions.
    return Database.queryWithBinds(query, bindValues, AccessLevel.USER_MODE);
  }
}
