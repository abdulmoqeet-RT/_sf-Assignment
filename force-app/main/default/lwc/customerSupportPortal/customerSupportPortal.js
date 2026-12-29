import { LightningElement } from 'lwc';

export default class CustomerSupportPortal extends LightningElement {

    selectedRequestId = null;
    showForm = false;
    refreshToken = 0;

    // Open the request creation form
    handleNewRequest() {
        this.showForm = true;
        this.selectedRequestId = null;
    }

    // A request was successfully created
    handleRequestCreated() {
        this.showForm = false;
        this.refreshToken++;
    }

    // Customer selects a request from the list
    handleRequestSelect(event) {
        this.selectedRequestId = event.detail.requestId;
        this.showForm = false;
    }

    // Return to the request list
    handleBack() {
        this.selectedRequestId = null;
        this.showForm = false;
    }
}