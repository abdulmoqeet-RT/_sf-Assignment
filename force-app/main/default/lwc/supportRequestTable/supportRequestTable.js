import { LightningElement, api } from "lwc";
import { sortRequests } from "c/requestSortUtils";

const DATE_ATTRIBUTES = {
  year: "numeric",
  month: "short",
  day: "2-digit",
  hour: "2-digit",
  minute: "2-digit"
};

// "OwnerName" is a flattened copy of Owner.Name (see rows getter),
// because the datatable can't read nested fields.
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
    label: "Owner",
    fieldName: "OwnerName",
    type: "text",
    sortable: true
  },
  {
    label: "SLA Deadline",
    fieldName: "SLA_Deadline__c",
    type: "date",
    sortable: true,
    typeAttributes: DATE_ATTRIBUTES
  },
  {
    label: "Created",
    fieldName: "CreatedDate",
    type: "date",
    sortable: true,
    typeAttributes: DATE_ATTRIBUTES
  }
];

/**
 * A titled, sortable table of support requests.
 * Each table keeps its own sort order, so several can sit on one page.
 */
export default class SupportRequestTable extends LightningElement {
  @api title;
  @api requests = [];
  @api emptyMessage = "No requests found.";

  // Where the sort starts. The user can change it by clicking a header.
  @api defaultSortedBy = "CreatedDate";
  @api defaultSortDirection = "desc";

  columns = COLUMNS;
  sortedBy;
  sortedDirection;

  connectedCallback() {
    this.sortedBy = this.defaultSortedBy;
    this.sortedDirection = this.defaultSortDirection;
  }

  handleSort(event) {
    this.sortedBy = event.detail.fieldName;
    this.sortedDirection = event.detail.sortDirection;
  }

  get rows() {
    const flattened = (this.requests || []).map((request) => ({
      ...request,
      OwnerName: request.Owner?.Name
    }));

    return sortRequests(flattened, this.sortedBy, this.sortedDirection);
  }

  get hasRows() {
    return (this.requests || []).length > 0;
  }

  get cardTitle() {
    return `${this.title} (${(this.requests || []).length})`;
  }
}
