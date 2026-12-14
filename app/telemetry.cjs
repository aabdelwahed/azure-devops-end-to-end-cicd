// Optional: install and lock @azure/monitor-opentelemetry before enabling.
if (process.env.APPLICATIONINSIGHTS_CONNECTION_STRING) {
  require('@azure/monitor-opentelemetry').useAzureMonitor();
}
