import { LightningElement, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getRequests from '@salesforce/apex/SupportRequestController.getRequests';

export default class SupportRequestList extends LightningElement {
    requests = [];
    filteredRequests = [];
    searchKey = '';
    selectedStatus = '';
    selectedPriority = '';
    isLoading = true;
    error;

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

    applyFilters() {
        this.filteredRequests = this.requests.filter(request => {
            const matchesSearch =
                (request.Subject__c || '').toLowerCase().includes(this.searchKey) ||
                (request.Request_Number__c || '').toLowerCase().includes(this.searchKey);

            const matchesStatus =
                !this.selectedStatus || request.Status__c === this.selectedStatus;

            const matchesPriority =
                !this.selectedPriority || request.Priority__c === this.selectedPriority;

            return matchesSearch && matchesStatus && matchesPriority;
        });
    }

    get statusOptions() {
        return [
            { label: 'All Statuses', value: '' },
            { label: 'New', value: 'New' },
            { label: 'In Progress', value: 'In Progress' },
            { label: 'Waiting on Customer', value: 'Waiting on Customer' },
            { label: 'Resolved', value: 'Resolved' },
            { label: 'Closed', value: 'Closed' }
        ];
    }

    get priorityOptions() {
        return [
            { label: 'All Priorities', value: '' },
            { label: 'Critical', value: 'Critical' },
            { label: 'High', value: 'High' },
            { label: 'Medium', value: 'Medium' },
            { label: 'Low', value: 'Low' }
        ];
    }

    handleRequestSelect(event) {
        const requestId = event.currentTarget.dataset.id;

        this.dispatchEvent(
            new CustomEvent('requestselect', {
                detail: { requestId }
            })
        );
    }

    get hasRequests() {
        return this.filteredRequests.length > 0;
    }
}