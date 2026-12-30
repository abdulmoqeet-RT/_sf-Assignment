
import { LightningElement, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';

import getComments
    from '@salesforce/apex/SupportRequestController.getComments';

import createComment
    from '@salesforce/apex/SupportRequestController.createComment';

export default class RequestCommentPanel extends LightningElement {

    @api requestId;

    // Determines whether this is the internal agent console
    @api internalMode = false;

    comments = [];
    commentBody = '';

    // Default visibility is Public
    visibility = 'Public';

    isLoading = true;
    isSaving = false;
    error;

    wiredCommentsResult;

    // Visibility dropdown options
    get visibilityOptions() {
        return [
            { label: 'Public - Customer can see', value: 'Public' },
            { label: 'Internal - Agents only', value: 'Internal' }
        ];
    }

    // Retrieve comments for the selected support request
    @wire(getComments, { requestId: '$requestId' })
    wiredComments(result) {

        this.wiredCommentsResult = result;

        if (result.data) {
            this.comments = result.data;
            this.error = undefined;

        } else if (result.error) {
            this.error =
                result.error.body?.message ||
                'Unable to load comments.';

            this.comments = [];
        }

        this.isLoading = false;
    }

    // Store entered comment text
    handleCommentChange(event) {
        this.commentBody = event.target.value;
    }

    // Store selected visibility
    handleVisibilityChange(event) {
        this.visibility = event.detail.value;
    }

    // Submit comment
    async handleSubmit() {

        if (!this.commentBody.trim()) {
            this.error = 'Please enter a comment.';
            return;
        }

        this.isSaving = true;
        this.error = undefined;

        try {

            await createComment({
                requestId: this.requestId,
                commentBody: this.commentBody,
                visibility: this.internalMode
                    ? this.visibility
                    : 'Public'
            });

            this.commentBody = '';

            // Refresh comments after successful submission
            await refreshApex(this.wiredCommentsResult);

        } catch (error) {

            this.error =
                error.body?.message ||
                'Unable to submit comment.';

        } finally {

            this.isSaving = false;
        }
    }

    // Check whether comments exist
    get hasComments() {
        return this.comments.length > 0;
    }
}
