import stylesheet from './mobile.css?url';

// Append after the legacy styles. Keeping this as a URL asset prevents Vite's
// shared-chunk extraction from placing phone overrides before desktop rules.
const link = document.createElement('link');
link.rel = 'stylesheet';
link.href = stylesheet;
document.head.append(link);
