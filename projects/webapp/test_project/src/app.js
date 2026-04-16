const STORAGE_KEY = "switchboard-qa-demo-state-v1";
const STATUS_ORDER = ["Open", "In Progress", "Blocked", "Ready"];

const initialRequests = [
  {
    id: crypto.randomUUID(),
    title: "Login button fails on Safari",
    owner: "Maya",
    status: "Open",
    priority: "High",
    tags: ["auth", "safari"],
    summary: "Primary sign-in CTA does not trigger the modal on first tap."
  },
  {
    id: crypto.randomUUID(),
    title: "Usage chart needs loading skeleton",
    owner: "Jordan",
    status: "In Progress",
    priority: "Medium",
    tags: ["ui", "analytics"],
    summary: "Dashboard jumps noticeably before metrics are hydrated."
  },
  {
    id: crypto.randomUUID(),
    title: "Billing export sample file",
    owner: "Priya",
    status: "Blocked",
    priority: "High",
    tags: ["billing", "csv"],
    summary: "Need a sanitized fixture for export validation in QA."
  },
  {
    id: crypto.randomUUID(),
    title: "Mobile nav spacing review",
    owner: "Alex",
    status: "Ready",
    priority: "Low",
    tags: ["mobile", "layout"],
    summary: "Final responsive pass before the next round of visual regression tests."
  }
];

const initialActivity = [
  "Seeded demo data loaded.",
  "Try the filters, create a request, or advance statuses."
];

const state = loadState();

const statsGrid = document.querySelector("#stats-grid");
const requestList = document.querySelector("#request-list");
const activityLog = document.querySelector("#activity-log");
const searchInput = document.querySelector("#search-input");
const statusFilter = document.querySelector("#status-filter");
const priorityFilter = document.querySelector("#priority-filter");
const requestForm = document.querySelector("#request-form");
const resetButton = document.querySelector("#reset-demo");
const requestTemplate = document.querySelector("#request-item-template");

searchInput.addEventListener("input", render);
statusFilter.addEventListener("change", render);
priorityFilter.addEventListener("change", render);

requestForm.addEventListener("submit", (event) => {
  event.preventDefault();
  const formData = new FormData(requestForm);
  const nextRequest = {
    id: crypto.randomUUID(),
    title: formData.get("title").toString().trim(),
    owner: formData.get("owner").toString().trim(),
    status: formData.get("status").toString(),
    priority: formData.get("priority").toString(),
    tags: formData.get("tags").toString().split(",").map((tag) => tag.trim()).filter(Boolean),
    summary: formData.get("summary").toString().trim()
  };

  state.requests.unshift(nextRequest);
  appendActivity(`Created request: ${nextRequest.title}`);
  requestForm.reset();
  saveState();
  render();
});

resetButton.addEventListener("click", () => {
  state.requests = structuredClone(initialRequests);
  state.activity = [...initialActivity];
  appendActivity("Demo data reset.");
  saveState();
  render();
});

function loadState() {
  const stored = window.localStorage.getItem(STORAGE_KEY);

  if (!stored) {
    return {
      requests: structuredClone(initialRequests),
      activity: [...initialActivity]
    };
  }

  try {
    return JSON.parse(stored);
  } catch {
    return {
      requests: structuredClone(initialRequests),
      activity: [...initialActivity]
    };
  }
}

function saveState() {
  window.localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
}

function appendActivity(message) {
  state.activity.unshift(`${new Date().toLocaleTimeString([], { hour: "numeric", minute: "2-digit" })} - ${message}`);
  state.activity = state.activity.slice(0, 8);
}

function getFilteredRequests() {
  const query = searchInput.value.trim().toLowerCase();

  return state.requests.filter((request) => {
    const matchesQuery = !query || [
      request.title,
      request.owner,
      request.summary,
      ...request.tags
    ].some((value) => value.toLowerCase().includes(query));

    const matchesStatus = statusFilter.value === "all" || request.status === statusFilter.value;
    const matchesPriority = priorityFilter.value === "all" || request.priority === priorityFilter.value;

    return matchesQuery && matchesStatus && matchesPriority;
  });
}

function renderStats() {
  const openCount = state.requests.filter((request) => request.status === "Open").length;
  const blockedCount = state.requests.filter((request) => request.status === "Blocked").length;
  const readyCount = state.requests.filter((request) => request.status === "Ready").length;

  const stats = [
    { label: "Total Requests", value: state.requests.length },
    { label: "Open", value: openCount },
    { label: "Blocked", value: blockedCount },
    { label: "Ready", value: readyCount }
  ];

  statsGrid.innerHTML = "";

  stats.forEach((stat) => {
    const block = document.createElement("div");
    block.className = "stat-block";
    block.innerHTML = `<p class="stat-label">${stat.label}</p><p class="stat-value">${stat.value}</p>`;
    statsGrid.append(block);
  });
}

function renderRequests() {
  requestList.innerHTML = "";
  const filteredRequests = getFilteredRequests();

  if (!filteredRequests.length) {
    requestList.innerHTML = `<div class="empty-state">No requests match the current filters.</div>`;
    return;
  }

  filteredRequests.forEach((request) => {
    const fragment = requestTemplate.content.cloneNode(true);
    const container = fragment.querySelector(".request-item");

    fragment.querySelector(".request-title").textContent = request.title;
    fragment.querySelector(".request-summary").textContent = request.summary;
    fragment.querySelector(".owner-label").textContent = `Owner: ${request.owner}`;
    fragment.querySelector(".tag-list").textContent = request.tags.length
      ? `Tags: ${request.tags.join(", ")}`
      : "Tags: none";

    const priorityPill = fragment.querySelector(".priority-pill");
    priorityPill.textContent = request.priority;
    priorityPill.classList.add(`priority-${request.priority.toLowerCase()}`);

    const statusPill = fragment.querySelector(".status-pill");
    statusPill.textContent = request.status;
    statusPill.classList.add(`status-${request.status.toLowerCase().replace(/\s+/g, "-")}`);

    fragment.querySelector(".cycle-status").addEventListener("click", () => {
      request.status = STATUS_ORDER[(STATUS_ORDER.indexOf(request.status) + 1) % STATUS_ORDER.length];
      appendActivity(`Advanced "${request.title}" to ${request.status}`);
      saveState();
      render();
    });

    fragment.querySelector(".remove-request").addEventListener("click", () => {
      state.requests = state.requests.filter((item) => item.id !== request.id);
      appendActivity(`Removed request: ${request.title}`);
      saveState();
      render();
    });

    requestList.append(container);
  });
}

function renderActivity() {
  activityLog.innerHTML = "";

  state.activity.forEach((entry) => {
    const item = document.createElement("li");
    item.textContent = entry;
    activityLog.append(item);
  });
}

function render() {
  renderStats();
  renderRequests();
  renderActivity();
}

render();
