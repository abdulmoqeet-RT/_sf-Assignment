
import { LightningElement } from 'lwc';

export default class SupportAgentConsole extends LightningElement {

    selectedRequestId = null;

    // Agent selects a request from the list
    handleRequestSelect(event) {
        this.selectedRequestId = event.detail.requestId;
    }

    // Return to the request list
    handleBack() {
        this.selectedRequestId = null;
    }
}
