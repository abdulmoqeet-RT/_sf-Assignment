// Text columns sort alphabetically; these fields have a meaningful order instead.
const PRIORITY_RANK = { Critical: 1, High: 2, Medium: 3, Low: 4 };
const STATUS_RANK = {
  New: 1,
  "In Progress": 2,
  "Waiting on Customer": 3,
  Resolved: 4,
  Closed: 5
};
const DATE_FIELDS = ["SLA_Deadline__c", "CreatedDate"];

// Converts a field value into something that can be compared with < and >.
// Returns null for empty values so the caller can push them to the bottom.
function sortValue(row, field) {
  const value = row[field];

  if (value === undefined || value === null || value === "") {
    return null;
  }
  if (field === "Priority__c") {
    return PRIORITY_RANK[value] ?? 99;
  }
  if (field === "Status__c") {
    return STATUS_RANK[value] ?? 99;
  }
  if (DATE_FIELDS.includes(field)) {
    return new Date(value).getTime();
  }
  return String(value).toLowerCase();
}

// Sorts a copy of the rows, so read-only wire data is never modified.
// Empty values always go to the bottom, whichever way we sort.
export function sortRequests(rows, fieldName, direction) {
  const multiplier = direction === "asc" ? 1 : -1;

  return [...rows].sort((a, b) => {
    const first = sortValue(a, fieldName);
    const second = sortValue(b, fieldName);

    if (first === null && second === null) return 0;
    if (first === null) return 1;
    if (second === null) return -1;

    if (first < second) return -1 * multiplier;
    if (first > second) return 1 * multiplier;
    return 0;
  });
}
