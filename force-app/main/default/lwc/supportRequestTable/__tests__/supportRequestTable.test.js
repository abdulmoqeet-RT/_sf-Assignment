import { createElement } from "@lwc/engine-dom";
import SupportRequestTable from "c/supportRequestTable";

const REQUESTS = [
  {
    Id: "a01000000000001",
    Request_Number__c: "SR-0001",
    Priority__c: "Low",
    Owner: { Name: "Zed Agent" },
    CreatedDate: "2026-01-01T10:00:00.000Z"
  },
  {
    Id: "a01000000000002",
    Request_Number__c: "SR-0002",
    Priority__c: "Critical",
    Owner: { Name: "Amy Agent" },
    CreatedDate: "2026-01-03T10:00:00.000Z"
  }
];

const flushPromises = () => Promise.resolve();

function createTable(props = {}) {
  const element = createElement("c-support-request-table", {
    is: SupportRequestTable
  });
  Object.assign(element, props);
  document.body.appendChild(element);
  return element;
}

const getTable = (element) =>
  element.shadowRoot.querySelector("lightning-datatable");

describe("c-support-request-table", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
  });

  it("shows the title with the number of requests", async () => {
    const element = createTable({ title: "Assigned", requests: REQUESTS });
    await flushPromises();

    const card = element.shadowRoot.querySelector("lightning-card");
    expect(card.title).toBe("Assigned (2)");
  });

  it("starts sorted newest first", async () => {
    const element = createTable({ title: "Assigned", requests: REQUESTS });
    await flushPromises();

    const table = getTable(element);
    expect(table.sortedBy).toBe("CreatedDate");
    expect(table.sortedDirection).toBe("desc");
    expect(table.data.map((row) => row.Id)).toEqual([
      "a01000000000002",
      "a01000000000001"
    ]);
  });

  it("honours a custom starting sort", async () => {
    const element = createTable({
      title: "Overdue",
      requests: REQUESTS,
      defaultSortedBy: "Priority__c",
      defaultSortDirection: "asc"
    });
    await flushPromises();

    const table = getTable(element);
    expect(table.sortedBy).toBe("Priority__c");
    expect(table.data[0].Id).toBe("a01000000000002");
  });

  it("flattens Owner.Name so the datatable can show it", async () => {
    const element = createTable({ title: "Assigned", requests: REQUESTS });
    await flushPromises();

    const names = getTable(element).data.map((row) => row.OwnerName);
    expect(names).toEqual(["Amy Agent", "Zed Agent"]);
  });

  it("re-sorts when a column header is clicked", async () => {
    const element = createTable({ title: "Assigned", requests: REQUESTS });
    await flushPromises();

    getTable(element).dispatchEvent(
      new CustomEvent("sort", {
        detail: { fieldName: "OwnerName", sortDirection: "desc" }
      })
    );
    await flushPromises();

    expect(getTable(element).data.map((row) => row.OwnerName)).toEqual([
      "Zed Agent",
      "Amy Agent"
    ]);
  });

  it("shows the empty message and no table when there are no requests", async () => {
    const element = createTable({
      title: "Overdue",
      requests: [],
      emptyMessage: "No overdue requests."
    });
    await flushPromises();

    expect(getTable(element)).toBeNull();
    expect(element.shadowRoot.textContent).toContain("No overdue requests.");
  });

  it("keeps each table's sort independent of the others", async () => {
    const first = createTable({ title: "A", requests: REQUESTS });
    const second = createTable({ title: "B", requests: REQUESTS });
    await flushPromises();

    getTable(first).dispatchEvent(
      new CustomEvent("sort", {
        detail: { fieldName: "Priority__c", sortDirection: "asc" }
      })
    );
    await flushPromises();

    expect(getTable(first).sortedBy).toBe("Priority__c");
    expect(getTable(second).sortedBy).toBe("CreatedDate");
  });
});
