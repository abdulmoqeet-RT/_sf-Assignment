
import { LightningElement, wire } from 'lwc';

import getDashboardData
    from '@salesforce/apex/SupportManagerDashboardController.getDashboardData';

export default class SupportManagerDashboard extends LightningElement {

    dashboard;
    isLoading = true;
    error;

    // Get dashboard information from Apex
    @wire(getDashboardData)
    wiredDashboard({ data, error }) {

        if (data) {
            this.dashboard = data;
            this.error = undefined;
            this.isLoading = false;

        } else if (error) {
            this.dashboard = undefined;
            this.error =
                error.body?.message ||
                'Unable to load manager dashboard.';

            this.isLoading = false;
        }
    }

    // Dashboard counts
    get totalCount() {
        return this.dashboard?.totalCount ?? 0;
    }

    get assignedCount() {
        return this.dashboard?.assignedCount ?? 0;
    }

    get unassignedCount() {
        return this.dashboard?.unassignedCount ?? 0;
    }

    get completedCount() {
        return this.dashboard?.completedCount ?? 0;
    }

    get overdueCount() {
        return this.dashboard?.overdueCount ?? 0;
    }

    // Request lists
    get assignedRequests() {
        return this.dashboard?.assignedRequests || [];
    }

    get unassignedRequests() {
        return this.dashboard?.unassignedRequests || [];
    }

    get completedRequests() {
        return this.dashboard?.completedRequests || [];
    }

    get overdueRequests() {
        return this.dashboard?.overdueRequests || [];
    }
}
