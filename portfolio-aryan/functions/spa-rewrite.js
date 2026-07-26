function buildQueryString(qs) {
  var parts = [];
  for (var key in qs) {
    var param = qs[key];
    if (param.value !== undefined) {
      parts.push(param.value === '' ? key : key + '=' + param.value);
    }
    if (param.multiValue) {
      for (var i = 0; i < param.multiValue.length; i++) {
        parts.push(key + '=' + param.multiValue[i].value);
      }
    }
  }
  return parts.join('&');
}

function handler(event) {
  var req = event.request;

  var host = req.headers.host && req.headers.host.value;
  if (host === 'aryanthakur.dev') {
    var qs = buildQueryString(req.querystring);
    var location = 'https://www.aryanthakur.dev' + req.uri + (qs ? '?' + qs : '');
    return {
      statusCode: 301,
      statusDescription: 'Moved Permanently',
      headers: {
        location: { value: location }
      }
    };
  }

  var uri = req.uri;
  if (!uri.includes('.')) {
    req.uri = '/index.html';
  }
  return req;
}
