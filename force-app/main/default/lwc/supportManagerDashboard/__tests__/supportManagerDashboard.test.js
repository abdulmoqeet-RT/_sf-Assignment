import { createElement } from "@lwc/engine-dom";
import { registerApexTestWireAdapter } from "@salesforce/sfdx-lwc-jest";
import SupportManagerDashboard from "c/supportManagerDashboard";
import getDashboardData from "@salesforce/apex/SupportManagerDashboardController.getDashboardData";

const getDashboardAdapter = registerApexTestWireAdapter(getDashboardData);

const REQUEST = (id) => ({ Id: id, Request_Number__c: `SR-${id}` });

const DASHBOARD = {
  totalCount: 6,
  assignedCount: 2,
  unassignedCount: 1,
  completedCount: 2,
  overdueCount: 1,
  assignedRequests: [REQUEST("1"), REQUEST("2")],
  unassignedRequests: [REQUEST("3")],
  completedRequests: [REQUEST("4"), REQUEST("5")],
  overdueRequests: [REQUEST("6")]
};

const flushPromises = () => Promise.resolve();

function createDashboard() {
  const element = createElement("c-support-manager-dashboard", {
    is: SupportManagerDashboard
  });
  document.body.appendChild(element);
  return element;
}

const getTables = (element) => [
  ...element.shadowRoot.querySelectorAll("c-support-request-table")
];

describe("c-support-manager-dashboard", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
  });

  it("renders one table for each category", async () => {
    const element = createDashboard();
    getDashboardAdapter.emit(DASHBOARD);
    await flushPromises();

    const tables = getTables(element);
    expect(tables.map((table) => table.title)).toEqual([
      "Assigned Requests",
      "Unassigned Requests",
      "Completed Requests",
      "Overdue Requests"
    ]);
  });

  it("gives each table its own requests", async () => {
    const element = createDashboard();
    getDashboardAdapter.emit(DASHBOARD);
    await flushPromises();

    const counts = getTables(element).map((table) => table.requests.length);
    expect(counts).toEqual([2, 1, 2, 1]);
  });

  it("sorts the overdue table by SLA deadline, earliest first", async () => {
    const element = createDashboard();
    getDashboardAdapter.emit(DASHBOARD);
    await flushPromises();

    const overdue = getTables(element).find(
      (table) => table.title === "Overdue Requests"
    );
    expect(overdue.defaultSortedBy).toBe("SLA_Deadline__c");
    expect(overdue.defaultSortDirection).toBe("asc");
  });

  it("does not render the tables before data arrives", async () => {
    const element = createDashboard();
    await flushPromises();

    expect(getTables(element)).toHaveLength(0);
  });

  it("shows an error and no tables when loading fails", async () => {
    const element = createDashboard();
    getDashboardAdapter.error();
    await flushPromises();

    expect(getTables(element)).toHaveLength(0);
    // The dashboard shows the server's message when there is one.
    const message = element.shadowRoot.querySelector("[role='alert']");
    expect(message).not.toBeNull();
    expect(message.textContent).toContain("An internal server error");
  });
});
