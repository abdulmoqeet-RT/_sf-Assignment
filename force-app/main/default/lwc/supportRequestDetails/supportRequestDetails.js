
import { LightningElement, api, wire } from 'lwc';

import getRequestDetails
    from '@salesforce/apex/SupportRequestController.getRequestDetails';

export default class SupportRequestDetails extends LightningElement {

    @api requestId;

    request;
    isLoading = true;
    error;

    @wire(getRequestDetails, { requestId: '$requestId' })
    wiredRequest({ data, error }) {

        this.isLoading = false;

        if (data) {
            this.request = data;
            this.error = undefined;
        } else if (error) {
            this.error = error.body?.message ||
                'Unable to load request details.';
            this.request = undefined;
        }
    }

    handleBack() {
        this.dispatchEvent(
            new CustomEvent('back')
        );
    }
}
