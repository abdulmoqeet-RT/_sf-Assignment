import { LightningElement, api } from 'lwc';

import createRequest
    from '@salesforce/apex/SupportRequestController.createRequest';

export default class SupportRequestForm extends LightningElement {

    @api accountId;
    @api contactId;

    isSaving = false;
    error;
    requestCreated = false;
    createdRequestId;

    get categoryOptions() {
        return [
            { label: 'Technical', value: 'Technical' },
            { label: 'Billing', value: 'Billing' },
            { label: 'Account Access', value: 'Account Access' },
            { label: 'Bug Report', value: 'Bug Report' },
            { label: 'General Inquiry', value: 'General Inquiry' }
        ];
    }

    get priorityOptions() {
        return [
            { label: 'Critical', value: 'Critical' },
            { label: 'High', value: 'High' },
            { label: 'Medium', value: 'Medium' },
            { label: 'Low', value: 'Low' }
        ];
    }

    async handleSubmit() {

        const inputs = [
            ...this.template.querySelectorAll(
                'lightning-input, lightning-textarea, lightning-combobox'
            )
        ];

        const isValid = inputs.reduce((valid, input) => {
            input.reportValidity();
            return valid && input.checkValidity();
        }, true);

        if (!isValid) {
            return;
        }

        this.isSaving = true;
        this.error = undefined;

        try {

                const subject = inputs.find(
            input => input.name === 'subject'
        ).value;

        const description = inputs.find(
            input => input.name === 'description'
        ).value;

        const category = inputs.find(
            input => input.name === 'category'
        ).value;

        const priority = inputs.find(
            input => input.name === 'priority'
        ).value;

            this.createdRequestId = await createRequest({
            subject,
            description,
            category,
            priority
        });

            this.requestCreated = true;

        } 
        
         catch (error) {

    console.error('Create Request Error:', JSON.stringify(error));

    this.error =
        error.body?.message ||
        error.message ||
        JSON.stringify(error) ||
        'Unable to create support request.';

}
        finally {

            this.isSaving = false;

        }
    }

    handleUploadFinished(event) {

        const uploadedFiles = event.detail.files;

        console.log(
            'Uploaded files:',
            uploadedFiles.length
        );
    }

    handleFinish() {

        this.dispatchEvent(
            new CustomEvent('requestcreated')
        );

    }
}