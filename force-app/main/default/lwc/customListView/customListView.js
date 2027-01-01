import { LightningElement, wire } from "lwc";

import { NavigationMixin } from "lightning/navigation";

import { refreshApex } from "@salesforce/apex";

import getContacts from "@salesforce/apex/CustomListViewController.getContacts";

const PAGE_SIZE = 10;

// Actions available for each Contact.
const ROW_ACTIONS = [
  {
    label: "View",
    name: "view"
  },
  {
    label: "Edit",
    name: "edit"
  }
];

// Columns displayed in the table.
const COLUMNS = [
  {
    label: "Name",
    fieldName: "Name",
    type: "text",
    sortable: true
  },
  {
    label: "Account Name",
    fieldName: "accountName",
    type: "text"
  },
  {
    label: "Email",
    fieldName: "Email",
    type: "email",
    sortable: true
  },
  {
    label: "Phone",
    fieldName: "Phone",
    type: "phone",
    sortable: true
  },
  {
    label: "Title",
    fieldName: "Title",
    type: "text",
    sortable: true
  },
  {
    type: "action",
    typeAttributes: {
      rowActions: ROW_ACTIONS
    }
  }
];

export default class CustomListView extends NavigationMixin(LightningElement) {
  // Table columns.
  columns = COLUMNS;

  // Contact records.
  contacts = [];

  // Records displayed on the current page.
  visibleContacts = [];

  // Search and sorting values.
  searchKey = "";
  sortBy = "Name";
  sortDirection = "ASC";

  // Pagination.
  currentPage = 1;
  pageSize = PAGE_SIZE;

  // Selected records.
  selectedRows = [];

  // Error information.
  error;

  // Stores the Apex wire result for refreshing.
  wiredContactsResult;

  // Retrieve Contacts from Apex.
  @wire(getContacts, {
    searchKey: "$searchKey",
    sortBy: "$sortBy",
    sortDirection: "$sortDirection"
  })
  wiredContacts(result) {
    this.wiredContactsResult = result;

    const { data, error } = result;

    if (data) {
      this.contacts = data.map((contact) => {
        return {
          ...contact,

          accountName: contact.Account ? contact.Account.Name : ""
        };
      });

      this.error = undefined;

      this.currentPage = 1;

      this.selectedRows = [];

      this.updateVisibleContacts();
    } else if (error) {
      this.contacts = [];

      this.visibleContacts = [];

      this.error = error;
    }
  }

  // Check whether records are available.
  get hasContacts() {
    return this.visibleContacts.length > 0;
  }

  // Check whether any rows are selected.
  get hasSelection() {
    return this.selectedRows.length > 0;
  }

  // Number of selected records.
  get selectedCount() {
    return this.selectedRows.length;
  }

  // Calculate total pages.
  get totalPages() {
    return Math.max(1, Math.ceil(this.contacts.length / this.pageSize));
  }

  // Check first page.
  get isFirstPage() {
    return this.currentPage === 1;
  }

  // Check last page.
  get isLastPage() {
    return this.currentPage >= this.totalPages;
  }

  // Search Contacts.
  handleSearch(event) {
    this.searchKey = event.target.value;

    this.currentPage = 1;

    this.selectedRows = [];
  }

  // Sort table columns.
  handleSort(event) {
    this.sortBy = event.detail.fieldName;

    this.sortDirection = event.detail.sortDirection.toUpperCase();

    this.currentPage = 1;
  }

  // Handle row selection.
  handleRowSelection(event) {
    this.selectedRows = event.detail.selectedRows;
  }

  // Update records shown on the current page.
  updateVisibleContacts() {
    const start = (this.currentPage - 1) * this.pageSize;

    const end = start + this.pageSize;

    this.visibleContacts = this.contacts.slice(start, end);
  }

  // Go to previous page.
  handlePrevious() {
    if (!this.isFirstPage) {
      this.currentPage--;

      this.updateVisibleContacts();
    }
  }

  // Go to next page.
  handleNext() {
    if (!this.isLastPage) {
      this.currentPage++;

      this.updateVisibleContacts();
    }
  }

  // Refresh Contact records.
  handleRefresh() {
    this.selectedRows = [];

    return refreshApex(this.wiredContactsResult);
  }

  // Open the New Contact page.
  handleNew() {
    this[NavigationMixin.Navigate]({
      type: "standard__objectPage",

      attributes: {
        objectApiName: "Contact",

        actionName: "new"
      }
    });
  }

  // Handle View and Edit actions.
  handleRowAction(event) {
    const actionName = event.detail.action.name;

    const contact = event.detail.row;

    const pageAction = actionName === "edit" ? "edit" : "view";

    this[NavigationMixin.Navigate]({
      type: "standard__recordPage",

      attributes: {
        recordId: contact.Id,

        objectApiName: "Contact",

        actionName: pageAction
      }
    });
  }
}
