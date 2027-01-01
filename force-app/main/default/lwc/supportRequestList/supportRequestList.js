import { LightningElement, api, wire } from "lwc";
import { refreshApex } from "@salesforce/apex";
import getRequests from "@salesforce/apex/SupportRequestController.getRequests";
import { sortRequests } from "c/requestSortUtils";

const COLUMNS = [
  {
    label: "Request #",
    fieldName: "Request_Number__c",
    type: "text",
    sortable: true,
    initialWidth: 130
  },
  {
    label: "Subject",
    fieldName: "Subject__c",
    type: "text",
    sortable: true,
    wrapText: true
  },
  {
    label: "Priority",
    fieldName: "Priority__c",
    type: "text",
    sortable: true,
    initialWidth: 110
  },
  {
    label: "Status",
    fieldName: "Status__c",
    type: "text",
    sortable: true,
    initialWidth: 170
  },
  {
    label: "SLA Deadline",
    fieldName: "SLA_Deadline__c",
    type: "date",
    sortable: true,
    typeAttributes: {
      year: "numeric",
      month: "short",
      day: "2-digit",
      hour: "2-digit",
      minute: "2-digit"
    }
  },
  {
    label: "Created",
    fieldName: "CreatedDate",
    type: "date",
    sortable: true,
    typeAttributes: {
      year: "numeric",
      month: "short",
      day: "2-digit",
      hour: "2-digit",
      minute: "2-digit"
    }
  },
  {
    type: "button",
    initialWidth: 130,
    typeAttributes: {
      label: "View Details",
      name: "view",
      variant: "neutral"
    }
  }
];

export default class SupportRequestList extends LightningElement {
  columns = COLUMNS;
  requests = [];
  filteredRequests = [];
  searchKey = "";
  selectedStatus = "";
  selectedPriority = "";
  isLoading = true;
  error;

  // Same default order as the Apex query: newest first.
  sortedBy = "CreatedDate";
  sortedDirection = "desc";

  wiredRequestsResult;

  @api
  set refreshToken(value) {
    this._refreshToken = value;

    if (this.wiredRequestsResult) {
      refreshApex(this.wiredRequestsResult);
    }
  }

  get refreshToken() {
    return this._refreshToken;
  }

  @wire(getRequests)
  wiredRequests(result) {
    this.wiredRequestsResult = result;

    if (result.data) {
      this.requests = result.data;
      this.error = undefined;
      this.applyFilters();
    } else if (result.error) {
      this.error = result.error;
      this.requests = [];
      this.filteredRequests = [];
    }

    this.isLoading = false;
  }

  handleSearch(event) {
    this.searchKey = event.target.value.toLowerCase();
    this.applyFilters();
  }

  handleStatusChange(event) {
    this.selectedStatus = event.detail.value;
    this.applyFilters();
  }

  handlePriorityChange(event) {
    this.selectedPriority = event.detail.value;
    this.applyFilters();
  }

  handleSort(event) {
    this.sortedBy = event.detail.fieldName;
    this.sortedDirection = event.detail.sortDirection;
    this.applyFilters();
  }

  applyFilters() {
    const filtered = this.requests.filter((request) => {
      const matchesSearch =
        (request.Subject__c || "").toLowerCase().includes(this.searchKey) ||
        (request.Request_Number__c || "")
          .toLowerCase()
          .includes(this.searchKey);

      const matchesStatus =
        !this.selectedStatus || request.Status__c === this.selectedStatus;

      const matchesPriority =
        !this.selectedPriority || request.Priority__c === this.selectedPriority;

      return matchesSearch && matchesStatus && matchesPriority;
    });

    this.filteredRequests = sortRequests(
      filtered,
      this.sortedBy,
      this.sortedDirection
    );
  }

  get statusOptions() {
    return [
      { label: "All Statuses", value: "" },
      { label: "New", value: "New" },
      { label: "In Progress", value: "In Progress" },
      { label: "Waiting on Customer", value: "Waiting on Customer" },
      { label: "Resolved", value: "Resolved" },
      { label: "Closed", value: "Closed" }
    ];
  }

  get priorityOptions() {
    return [
      { label: "All Priorities", value: "" },
      { label: "Critical", value: "Critical" },
      { label: "High", value: "High" },
      { label: "Medium", value: "Medium" },
      { label: "Low", value: "Low" }
    ];
  }

  handleRowAction(event) {
    if (event.detail.action.name !== "view") {
      return;
    }

    this.dispatchEvent(
      new CustomEvent("requestselect", {
        detail: { requestId: event.detail.row.Id }
      })
    );
  }

  get hasRequests() {
    return this.filteredRequests.length > 0;
  }

  get showTable() {
    return !this.isLoading && this.hasRequests;
  }

  get showEmptyMessage() {
    return !this.isLoading && !this.error && !this.hasRequests;
  }

  get summaryText() {
    const count = this.filteredRequests.length;
    const column = COLUMNS.find((col) => col.fieldName === this.sortedBy);
    const label = column ? column.label : this.sortedBy;
    const itemWord = count === 1 ? "item" : "items";
    const direction =
      this.sortedDirection === "asc" ? "ascending" : "descending";

    return `${count} ${itemWord} • Sorted by ${label} (${direction})`;
  }
}
