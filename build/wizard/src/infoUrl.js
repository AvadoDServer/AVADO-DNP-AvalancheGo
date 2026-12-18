// The node's info API. An https page may not call an http address, so there the
// page's own web server forwards it (build/https/https.conf.template).
export const infoUrl = (onHttp) => window.location.protocol === "https:" ? `${window.location.origin}/api/ext/info` : onHttp;
