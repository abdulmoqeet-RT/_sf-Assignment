
import { LightningElement, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';

// Apex methods
import getRequestDetails
    from '@salesforce/apex/SupportRequestController.getRequestDetails';

import updateRequestStatus
    from '@salesforce/apex/SupportRequestController.updateRequestStatus';

import updateRequestPriority
    from '@salesforce/apex/SupportRequestController.updateRequestPriority';

import getAssignableAgents
    from '@salesforce/apex/SupportRequestController.getAssignableAgents';

import assignRequest
    from '@salesforce/apex/SupportRequestController.assignRequest';

export default class SupportAgentRequestDetails extends LightningElement {

    @api requestId;

    // Request information
    request;

    // Selected values
    selectedStatus;
    selectedPriority;
    selectedAgentId;

    // Available agents
    agents = [];

    // Loading states
    isLoading = true;
    isSaving = false;
    isSavingPriority = false;
    isAssigning = false;

    // Messages
    error;
    successMessage;

    // Store wired request result for refreshApex
    wiredRequestResult;

    // Retrieve request details
    @wire(getRequestDetails, { requestId: '$requestId' })
    wiredRequest(result) {

        this.wiredRequestResult = result;

        if (result.data) {

            this.request = result.data;

            this.selectedStatus = result.data.Status__c;
            this.selectedPriority = result.data.Priority__c;

            this.error = undefined;

        } else if (result.error) {

            this.request = undefined;

            this.error = result.error.body?.message ||
                'Unable to load request details.';
        }

        this.isLoading = false;
    }

    // Retrieve available support agents
    @wire(getAssignableAgents)
    wiredAgents({ data, error }) {

        if (data) {

            this.agents = data;

        } else if (error) {

            this.error = error.body?.message ||
                'Unable to load support agents.';
        }
    }

    // Available status options
    get statusOptions() {

        return [
            { label: 'New', value: 'New' },
            { label: 'In Progress', value: 'In Progress' },
            { label: 'Waiting on Customer', value: 'Waiting on Customer' },
            { label: 'Resolved', value: 'Resolved' },
            { label: 'Closed', value: 'Closed' }
        ];
    }

    // Available priority options
    get priorityOptions() {

        return [
            { label: 'Critical', value: 'Critical' },
            { label: 'High', value: 'High' },
            { label: 'Medium', value: 'Medium' },
            { label: 'Low', value: 'Low' }
        ];
    }

    // Convert agents into dropdown options
    get agentOptions() {

        return this.agents.map(agent => ({
            label: agent.Name,
            value: agent.Id
        }));
    }

    // Handle status selection
    handleStatusChange(event) {

        this.selectedStatus = event.detail.value;

        this.error = undefined;
        this.successMessage = undefined;
    }

    // Update request status
    async handleStatusUpdate() {

        this.isSaving = true;
        this.error = undefined;
        this.successMessage = undefined;

        try {

            await updateRequestStatus({
                requestId: this.requestId,
                newStatus: this.selectedStatus
            });

            await refreshApex(this.wiredRequestResult);

            this.successMessage =
                'Request status updated successfully.';

        } catch (error) {

            this.error = error.body?.message ||
                'Unable to update request status.';

        } finally {

            this.isSaving = false;
        }
    }

    // Handle priority selection
    handlePriorityChange(event) {

        this.selectedPriority = event.detail.value;

        this.error = undefined;
        this.successMessage = undefined;
    }

    // Update priority and SLA deadline
    async handlePriorityUpdate() {

        this.isSavingPriority = true;
        this.error = undefined;
        this.successMessage = undefined;

        try {

            await updateRequestPriority({
                requestId: this.requestId,
                newPriority: this.selectedPriority
            });

            await refreshApex(this.wiredRequestResult);

            this.successMessage =
                'Priority and SLA deadline updated successfully.';

        } catch (error) {

            this.error = error.body?.message ||
                'Unable to update request priority.';

        } finally {

            this.isSavingPriority = false;
        }
    }

    // Handle agent selection
    handleAgentChange(event) {

        this.selectedAgentId = event.detail.value;

        this.error = undefined;
        this.successMessage = undefined;
    }

    // Assign or reassign request
    async handleAssignment() {

        if (!this.selectedAgentId) {

            this.error = 'Please select a support agent.';
            return;
        }

        this.isAssigning = true;
        this.error = undefined;
        this.successMessage = undefined;

        try {

            await assignRequest({
                requestId: this.requestId,
                newOwnerId: this.selectedAgentId
            });

            await refreshApex(this.wiredRequestResult);

            this.successMessage =
                'Support request assigned successfully.';

        } catch (error) {

            this.error = error.body?.message ||
                'Unable to assign support request.';

        } finally {

            this.isAssigning = false;
        }
    }
}
