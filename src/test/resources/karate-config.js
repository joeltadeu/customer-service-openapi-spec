function fn() {
    const config= {};
    config.showLog = 'true';
    config.connectTimeout = 120000;
    config.readTimeout = 120000;

    config.env = karate.env ? karate.env : "local";
    config.customerServiceUrl = `http://localhost:${karate.properties['port']}`;

    const defaults = read('classpath:karate/_defaults.json');
    config.uri = defaults.uri;

    return config;
}