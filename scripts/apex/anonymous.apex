System.schedule(
    'Hourly SLA Escalation',
    '0 0 * * * ?',
    new RequestEscalationScheduler()
);