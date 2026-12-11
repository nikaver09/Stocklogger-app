/// <reference types="vite/client" />

interface Window {
  stockLoggerAppVisible?: boolean;
  stockLoggerConfig?: {
    supabaseUrl: string;
    publishableKey: string;
    recoveryUrl: string;
  };
}
