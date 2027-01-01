import { sortRequests } from "c/requestSortUtils";

const ROWS = [
  { Id: "1", Priority__c: "Low", Status__c: "Closed", Subject__c: "banana" },
  { Id: "2", Priority__c: "Critical", Status__c: "New", Subject__c: "Cherry" },
  {
    Id: "3",
    Priority__c: "Medium",
    Status__c: "Resolved",
    Subject__c: "apple"
  },
  { Id: "4", Priority__c: "High", Status__c: "In Progress", Subject__c: "" }
];

const ids = (rows) => rows.map((row) => row.Id);

describe("requestSortUtils.sortRequests", () => {
  it("sorts priority by severity, not alphabetically", () => {
    expect(ids(sortRequests(ROWS, "Priority__c", "asc"))).toEqual([
      "2",
      "4",
      "3",
      "1"
    ]);
  });

  it("sorts status by workflow order", () => {
    expect(ids(sortRequests(ROWS, "Status__c", "asc"))).toEqual([
      "2",
      "4",
      "3",
      "1"
    ]);
  });

  it("sorts text without regard to case", () => {
    const result = sortRequests(ROWS, "Subject__c", "asc");
    expect(ids(result).slice(0, 3)).toEqual(["3", "1", "2"]);
  });

  it("reverses the order when descending", () => {
    expect(ids(sortRequests(ROWS, "Priority__c", "desc"))).toEqual([
      "1",
      "3",
      "4",
      "2"
    ]);
  });

  it("keeps empty values at the bottom in both directions", () => {
    expect(ids(sortRequests(ROWS, "Subject__c", "asc")).pop()).toBe("4");
    expect(ids(sortRequests(ROWS, "Subject__c", "desc")).pop()).toBe("4");
  });

  it("sorts dates by time", () => {
    const rows = [
      { Id: "a", CreatedDate: "2026-03-01T00:00:00.000Z" },
      { Id: "b", CreatedDate: "2026-01-01T00:00:00.000Z" },
      { Id: "c", CreatedDate: "2026-02-01T00:00:00.000Z" }
    ];
    expect(ids(sortRequests(rows, "CreatedDate", "asc"))).toEqual([
      "b",
      "c",
      "a"
    ]);
  });

  it("does not modify the array it was given", () => {
    const input = Object.freeze([...ROWS]);
    expect(() => sortRequests(input, "Priority__c", "asc")).not.toThrow();
    expect(ids(input)).toEqual(["1", "2", "3", "4"]);
  });
});
