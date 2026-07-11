export async function loadRealtyData(fallbackData) {
  const baseUrl = import.meta.env.VITE_API_BASE_URL?.replace(/\/$/, "");
  if (!baseUrl) return fallbackData;

  try {
    const [locations, tenants, contracts, payments, users, manifestItems] = await Promise.all([
      fetchJson(`${baseUrl}/api/locations`),
      fetchJson(`${baseUrl}/api/tenants`),
      fetchJson(`${baseUrl}/api/contracts`),
      fetchJson(`${baseUrl}/api/rent-collection`),
      fetchJson(`${baseUrl}/api/users`),
      fetchJson(`${baseUrl}/api/manifests`),
    ]);

    return {
      ...fallbackData,
      locations,
      tenants,
      contracts,
      payments,
      users,
      manifestItems,
      source: "api",
    };
  } catch (error) {
    console.warn("Using sample Realty data because API loading failed.", error);
    return { ...fallbackData, source: "sample" };
  }
}

async function fetchJson(url) {
  const response = await fetch(url, { credentials: "include" });
  if (!response.ok) {
    throw new Error(`${response.status} ${response.statusText}`);
  }
  return response.json();
}
