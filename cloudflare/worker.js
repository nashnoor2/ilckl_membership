const UPSTREAM_BASE = "https://events.ilckl.org.my";

const ALLOWED_GET_PATTERNS = [
  /^\/api\/v1\/?$/,
  /^\/api\/v1\/events\/?$/,
  /^\/api\/v1\/events\/[A-Za-z0-9._-]+\/?$/,
  /^\/api\/v1\/me\/?$/,
  /^\/api\/v1\/me\/tickets\/?$/,
];

const REGISTER_POST_PATTERN = /^\/api\/v1\/events\/[A-Za-z0-9._-]+\/register\/?$/;

function jsonResponse(body, status, extraHeaders = {}) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": "no-store",
      ...extraHeaders,
    },
  });
}

function isAllowedIncomingOrigin(request, requestUrl) {
  const origin = request.headers.get("Origin");
  if (origin) {
    return origin === requestUrl.origin;
  }
  const secFetchSite = request.headers.get("Sec-Fetch-Site");
  if (secFetchSite) {
    return secFetchSite === "same-origin" || secFetchSite === "none";
  }
  return true;
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (url.pathname === "/api/v1" || url.pathname.startsWith("/api/v1/")) {
      return handleEventsApiProxy(request, url);
    }

    return env.ASSETS.fetch(request);
  },
};

async function handleEventsApiProxy(request, url) {
  const method = request.method.toUpperCase();
  const pathname = url.pathname;

  if (method === "OPTIONS") {
    return new Response(null, {
      status: 204,
      headers: {
        Allow: "GET, POST, OPTIONS",
      },
    });
  }

  const isAllowedGet =
    method === "GET" && ALLOWED_GET_PATTERNS.some((re) => re.test(pathname));
  const isAllowedPost = method === "POST" && REGISTER_POST_PATTERN.test(pathname);

  if (!isAllowedGet && !isAllowedPost) {
    return jsonResponse(
      { error: "Endpoint not available via membership portal proxy." },
      method === "GET" || method === "POST" ? 404 : 405,
    );
  }

  if (isAllowedPost && !isAllowedIncomingOrigin(request, url)) {
    return jsonResponse({ error: "Cross-origin registration blocked." }, 403);
  }

  // Forward only safe explicit headers (never spoof Origin, Referer, or client IP).
  const upstreamHeaders = new Headers();
  upstreamHeaders.set("Accept", "application/json");

  const auth = request.headers.get("Authorization");
  if (auth) {
    upstreamHeaders.set("Authorization", auth);
  }

  let body;
  if (isAllowedPost) {
    upstreamHeaders.set("Content-Type", "application/json");
    body = await request.text();
  }

  const upstreamUrl = `${UPSTREAM_BASE}${pathname}${url.search}`;

  try {
    const upstreamRes = await fetch(upstreamUrl, {
      method,
      headers: upstreamHeaders,
      body,
    });

    const responseHeaders = new Headers();
    const contentType = upstreamRes.headers.get("Content-Type");
    if (contentType) {
      responseHeaders.set("Content-Type", contentType);
    }
    const retryAfter = upstreamRes.headers.get("Retry-After");
    if (retryAfter) {
      responseHeaders.set("Retry-After", retryAfter);
    }
    responseHeaders.set("Cache-Control", "no-store");
    responseHeaders.set("X-Content-Type-Options", "nosniff");

    return new Response(upstreamRes.body, {
      status: upstreamRes.status,
      headers: responseHeaders,
    });
  } catch {
    return jsonResponse(
      { error: "Unable to reach ILCKL Events service." },
      502,
    );
  }
}
