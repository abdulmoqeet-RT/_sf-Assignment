import { createElement } from "@lwc/engine-dom";
import { registerApexTestWireAdapter } from "@salesforce/sfdx-lwc-jest";
import SupportRequestList from "c/supportRequestList";
import getRequests from "@salesforce/apex/SupportRequestController.getRequests";

const getRequestsAdapter = registerApexTestWireAdapter(getRequests);

const MOCK_REQUESTS = [
  {
    Id: "a01000000000001",
    Request_Number__c: "SR-0001",
    Subject__c: "Printer broken",
    Priority__c: "Low",
    Status__c: "New",
    CreatedDate: "2026-01-01T10:00:00.000Z"
  },
  {
    Id: "a01000000000002",
    Request_Number__c: "SR-0002",
    Subject__c: "Cannot log in",
    Priority__c: "Critical",
    Status__c: "In Progress",
    CreatedDate: "2026-01-03T10:00:00.000Z"
  },
  {
    Id: "a01000000000003",
    Request_Number__c: "SR-0003",
    Subject__c: "Billing question",
    Priority__c: "High",
    Status__c: "Resolved",
    CreatedDate: "2026-01-02T10:00:00.000Z"
  }
];

const flushPromises = () => Promise.resolve();

function createList() {
  const element = createElement("c-support-request-list", {
    is: SupportRequestList
  });
  document.body.appendChild(element);
  return element;
}

function getTable(element) {
  return element.shadowRoot.querySelector("lightning-datatable");
}

function rowIds(element) {
  return getTable(element).data.map((row) => row.Id);
}

describe("c-support-request-list", () => {
  afterEach(() => {
    // The jsdom instance is shared across test cases in a single file so reset the DOM
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
  });

  it("shows requests in a datatable, newest first by default", async () => {
    const element = createList();
    getRequestsAdapter.emit(MOCK_REQUESTS);
    await flushPromises();

    const table = getTable(element);
    expect(table).not.toBeNull();
    expect(table.sortedBy).toBe("CreatedDate");
    expect(table.sortedDirection).toBe("desc");
    expect(rowIds(element)).toEqual([
      "a01000000000002",
      "a01000000000003",
      "a01000000000001"
    ]);
  });

  it("marks the data columns as sortable", async () => {
    const element = createList();
    getRequestsAdapter.emit(MOCK_REQUESTS);
    await flushPromises();

    const dataColumns = getTable(element).columns.filter(
      (col) => col.fieldName
    );
    expect(dataColumns.length).toBeGreaterThan(0);
    dataColumns.forEach((col) => expect(col.sortable).toBe(true));
  });

  it("sorts by priority severity, not alphabetically", async () => {
    const element = createList();
    getRequestsAdapter.emit(MOCK_REQUESTS);
    await flushPromises();

    getTable(element).dispatchEvent(
      new CustomEvent("sort", {
        detail: { fieldName: "Priority__c", sortDirection: "asc" }
      })
    );
    await flushPromises();

    // Critical, High, Low
    expect(rowIds(element)).toEqual([
      "a01000000000002",
      "a01000000000003",
      "a01000000000001"
    ]);
    expect(getTable(element).sortedBy).toBe("Priority__c");
  });

  it("reverses the order when sorted descending", async () => {
    const element = createList();
    getRequestsAdapter.emit(MOCK_REQUESTS);
    await flushPromises();

    getTable(element).dispatchEvent(
      new CustomEvent("sort", {
        detail: { fieldName: "Request_Number__c", sortDirection: "desc" }
      })
    );
    await flushPromises();

    expect(rowIds(element)).toEqual([
      "a01000000000003",
      "a01000000000002",
      "a01000000000001"
    ]);
  });

  it("keeps the sort order when the search text changes", async () => {
    const element = createList();
    getRequestsAdapter.emit(MOCK_REQUESTS);
    await flushPromises();

    getTable(element).dispatchEvent(
      new CustomEvent("sort", {
        detail: { fieldName: "Subject__c", sortDirection: "asc" }
      })
    );
    await flushPromises();

    const search = element.shadowRoot.querySelector("lightning-input");
    search.value = "SR-000";
    search.dispatchEvent(new CustomEvent("change"));
    await flushPromises();

    // Billing, Cannot, Printer
    expect(rowIds(element)).toEqual([
      "a01000000000003",
      "a01000000000002",
      "a01000000000001"
    ]);
  });

  it("fires requestselect with the request id when View Details is clicked", async () => {
    const element = createList();
    getRequestsAdapter.emit(MOCK_REQUESTS);
    await flushPromises();

    const handler = jest.fn();
    element.addEventListener("requestselect", handler);

    getTable(element).dispatchEvent(
      new CustomEvent("rowaction", {
        detail: {
          action: { name: "view" },
          row: MOCK_REQUESTS[0]
        }
      })
    );

    expect(handler).toHaveBeenCalledTimes(1);
    expect(handler.mock.calls[0][0].detail.requestId).toBe("a01000000000001");
  });

  it("shows an empty message when there are no requests", async () => {
    const element = createList();
    getRequestsAdapter.emit([]);
    await flushPromises();

    expect(getTable(element)).toBeNull();
    expect(element.shadowRoot.textContent).toContain(
      "No support requests found."
    );
  });

  it("shows an error and no table when the wire fails", async () => {
    const element = createList();
    getRequestsAdapter.error();
    await flushPromises();

    expect(getTable(element)).toBeNull();
    expect(element.shadowRoot.textContent).toContain(
      "Unable to load support requests."
    );
  });
});
