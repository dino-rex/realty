export const dashboard = [
  { label: "Active locations", value: "18", note: "from GetLocationData" },
  { label: "Current tenants", value: "24", note: "from GetTenantData" },
  { label: "Open contracts", value: "21", note: "from GetContractData" },
  { label: "Rent due", value: "$4,820", note: "from rent receipt flow" },
];

export const locations = [
  {
    id: 1,
    address: "4 Garden Street",
    suburb: "Parramatta NSW",
    status: "Active",
    rent: "$520 / week",
    rooms: "3",
    manager: "Phil Goodman",
    image: "/Files/L/4/IMG_7968.JPG",
  },
  {
    id: 2,
    address: "12 Station Road",
    suburb: "Strathfield NSW",
    status: "Active",
    rent: "$460 / week",
    rooms: "2",
    manager: "Realty Admin",
    image: "/Files/T/3/IMG_7968.JPG",
  },
  {
    id: 3,
    address: "8 Market Lane",
    suburb: "Bankstown NSW",
    status: "Vacant",
    rent: "$390 / week",
    rooms: "1",
    manager: "Phil Goodman",
    image: "/Files/L/4/TimThumb02-MSN.jpg",
  },
];

export const tenants = [
  { id: 1, name: "Ava Williams", phone: "0400 100 210", email: "ava@example.com", currentLocation: "4 Garden Street", status: "Current" },
  { id: 2, name: "Noah Brown", phone: "0400 210 450", email: "noah@example.com", currentLocation: "12 Station Road", status: "Current" },
  { id: 3, name: "Mia Taylor", phone: "0400 310 620", email: "mia@example.com", currentLocation: "8 Market Lane", status: "Applicant" },
];

export const contracts = [
  { id: 1, tenant: "Ava Williams", location: "4 Garden Street", startDate: "01/02/2026", endDate: "31/01/2027", status: "Active", bond: "$2,080" },
  { id: 2, tenant: "Noah Brown", location: "12 Station Road", startDate: "15/03/2026", endDate: "14/03/2027", status: "Active", bond: "$1,840" },
  { id: 3, tenant: "Mia Taylor", location: "8 Market Lane", startDate: "Pending", endDate: "Pending", status: "Draft", bond: "$1,560" },
];

export const payments = [
  { id: 1, tenant: "Ava Williams", location: "4 Garden Street", period: "Jun 2026", amount: "$2,080.00", method: "Bank transfer", status: "Ready" },
  { id: 2, tenant: "Noah Brown", location: "12 Station Road", period: "Jun 2026", amount: "$1,840.00", method: "Direct debit", status: "Ready" },
  { id: 3, tenant: "Mia Taylor", location: "8 Market Lane", period: "Jun 2026", amount: "$900.00", method: "Cash", status: "Review" },
];

export const users = [
  { id: 1, name: "Phil Goodman", login: "phil", role: "Administrator", lastLogin: "24/06/2026", status: "Active" },
  { id: 2, name: "Realty Clerk", login: "clerk", role: "Operator", lastLogin: "21/06/2026", status: "Active" },
  { id: 3, name: "Report Viewer", login: "viewer", role: "Read only", lastLogin: "18/06/2026", status: "Inactive" },
];

export const manifestItems = [
  { version: "1.110428", category: "Legacy", description: "ASP.NET Web Forms baseline", status: "Imported" },
  { version: "0.1.0", category: "React", description: "Migration preview shell", status: "Draft" },
  { version: "API TBD", category: "SQL Express", description: "Waiting on Phil's database export", status: "Blocked" },
];
