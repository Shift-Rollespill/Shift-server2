type CollisionEntry = {
  resource: string;
  path: string;
  encryption?: {
    status?: 'encrypted' | 'ignored' | 'none' | 'unknown';
    label?: string;
    reason?: string;
  };
};

type DuplicateGroup = {
  fileName: string;
  count: number;
  entries: CollisionEntry[];
};

type ScanReport = {
  duplicates: DuplicateGroup[];
  extensions?: string[];
  duplicateGroups: number;
  canceled?: boolean;
  scannedResources: number;
  scannedRoots: number;
  totalRoots?: number;
  scannedPaths: number;
};

type ScanResponse =
  | { ok: true; report: ScanReport }
  | { ok: false; error?: string };

type LastReportResponse =
  | { ok: true; report?: ScanReport | null }
  | { ok: false; error?: string };

type CancelScanResponse =
  | { ok: true; message?: string }
  | { ok: false; error?: string };

type ScanProgress = {
  phase?: 'running' | 'complete' | 'canceled';
  scannedRoots?: number;
  totalRoots?: number;
  scannedResources?: number;
  totalResources?: number;
  duplicateGroups?: number;
  scannedPaths?: number;
};

export {};

declare global {
  interface Window {
    GetParentResourceName?: () => string;
  }
}

const resourceName = window.GetParentResourceName?.() ?? 'clx_collisiondetector';

const scanButton = document.querySelector<HTMLButtonElement>('#scanButton');
const closeButton = document.querySelector<HTMLButtonElement>('#closeButton');
const statusBar = document.querySelector<HTMLElement>('#statusBar');
const progressPanel = document.querySelector<HTMLElement>('#progressPanel');
const progressLabel = document.querySelector<HTMLElement>('#progressLabel');
const etaValue = document.querySelector<HTMLElement>('#etaValue');
const progressBar = document.querySelector<HTMLElement>('#progressBar');
const statsPanel = document.querySelector<HTMLElement>('#statsPanel');
const resourcesValue = document.querySelector<HTMLElement>('#resourcesValue');
const pathsValue = document.querySelector<HTMLElement>('#pathsValue');
const duplicatesValue = document.querySelector<HTMLElement>('#duplicatesValue');
const duplicateList = document.querySelector<HTMLElement>('#duplicateList');
const searchInput = document.querySelector<HTMLInputElement>('#searchInput');
const assetFilter = document.querySelector<HTMLElement>('#assetFilter');
const assetFilterButton = document.querySelector<HTMLButtonElement>('#assetFilterButton');
const assetFilterLabel = document.querySelector<HTMLElement>('#assetFilterLabel');
const assetFilterMenu = document.querySelector<HTMLElement>('#assetFilterMenu');
const extensionFilter = document.querySelector<HTMLElement>('#extensionFilter');
const extensionFilterButton = document.querySelector<HTMLButtonElement>('#extensionFilterButton');
const extensionFilterLabel = document.querySelector<HTMLElement>('#extensionFilterLabel');
const extensionFilterMenu = document.querySelector<HTMLElement>('#extensionFilterMenu');
const filterCount = document.querySelector<HTMLElement>('#filterCount');

const encryptionBadgeClasses = {
  encrypted: 'encryption-badge encryption-badge-encrypted',
  ignored: 'encryption-badge encryption-badge-ignored',
  none: 'encryption-badge encryption-badge-none',
  unknown: 'encryption-badge encryption-badge-unknown',
} as const;

const scanningBaseMessage = 'Please be patient';
const scanningMessages: readonly string[] = [
  'Go and touch some grass while your waiting',
  'Get a cup of coffee while your waiting',
  'Stay hydrated!',
  'How was your day?',
  'BOO! Did I scare you?',
];

let currentReport: ScanReport | null = null;
let scanStartedAt = 0;
let isScanning = false;
let cancelRequested = false;
let scanningMessageInterval = 0;
let scanningMessageResetTimeout = 0;
let lastScanningMessageIndex = -1;
let cachedReportLoadId = 0;
let resolvedGroupKeys = new Set<string>();
let lastScanProgress: ScanProgress | null = null;
let selectedAssetFilter = '';
let assetFilterOptions: string[] = [];
let selectedExtensionFilter = '';
let extensionFilterOptions: string[] = [];

async function nui<TResponse>(eventName: string, data: unknown = {}): Promise<TResponse> {
  const response = await fetch(`https://${resourceName}/${eventName}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: JSON.stringify(data),
  });

  return response.json() as Promise<TResponse>;
}

function setText(element: HTMLElement | null, value: string | number): void {
  if (!element) return;
  element.textContent = String(value);
}

function setErrorStatus(message: string): void {
  if (!statusBar) return;

  statusBar.className = 'clx-status-bar status-error';
  statusBar.textContent = message;
  statusBar.classList.remove('hidden');
}

function clearStatus(): void {
  if (!statusBar) return;

  statusBar.textContent = '';
  statusBar.classList.add('hidden');
}

function setLoading(isLoading: boolean, isCanceling = false): void {
  if (!scanButton) return;

  scanButton.disabled = isCanceling;
  scanButton.textContent = isCanceling ? 'Canceling...' : isLoading ? 'Cancel' : 'Scan';
  scanButton.classList.toggle('is-danger', isLoading && !isCanceling);
  scanButton.classList.toggle('is-pending', isCanceling);
}

function setStatsVisible(visible: boolean): void {
  statsPanel?.classList.toggle('hidden', !visible);
}

function resetStats(): void {
  setText(resourcesValue, 0);
  setText(pathsValue, 0);
  setText(duplicatesValue, 0);
}

function createEmptyRow(message: string): HTMLDivElement {
  const row = document.createElement('div');
  row.className = 'result-row-muted';
  row.textContent = message;
  return row;
}

function createScanningRow(): HTMLDivElement {
  const row = document.createElement('div');
  row.className = 'result-row-loading';

  const content = document.createElement('div');
  content.className = 'loading-content';

  const title = document.createElement('div');
  title.className = 'loading-title';
  title.append('Scanning');

  for (let index = 0; index < 3; index += 1) {
    const dot = document.createElement('span');
    dot.className = 'loading-dot';
    dot.textContent = '.';
    title.appendChild(dot);
  }

  const hint = document.createElement('p');
  hint.id = 'scanningHint';
  hint.className = 'loading-hint';
  hint.textContent = scanningBaseMessage;

  content.append(title, hint);
  row.appendChild(content);
  return row;
}

function getGroupKey(group: DuplicateGroup): string {
  const entryKey = group.entries
    .map((entry) => `${entry.resource}\u0000${entry.path}`)
    .sort((left, right) => left.localeCompare(right))
    .join('\u0001');

  return `${group.fileName}\u0002${entryKey}`;
}

function stopScanningMessages(): void {
  window.clearInterval(scanningMessageInterval);
  window.clearTimeout(scanningMessageResetTimeout);

  scanningMessageInterval = 0;
  scanningMessageResetTimeout = 0;
  lastScanningMessageIndex = -1;
}

function getNextScanningMessage(): string {
  if (scanningMessages.length === 1) {
    lastScanningMessageIndex = 0;
    return scanningMessages[0];
  }

  let index = Math.floor(Math.random() * scanningMessages.length);

  while (index === lastScanningMessageIndex) {
    index = Math.floor(Math.random() * scanningMessages.length);
  }

  lastScanningMessageIndex = index;
  return scanningMessages[index];
}

function startScanningMessages(): void {
  stopScanningMessages();

  scanningMessageInterval = window.setInterval(() => {
    const hint = document.querySelector<HTMLElement>('#scanningHint');

    if (!hint || !isScanning) {
      stopScanningMessages();
      return;
    }

    hint.textContent = getNextScanningMessage();
    window.clearTimeout(scanningMessageResetTimeout);

    scanningMessageResetTimeout = window.setTimeout(() => {
      const currentHint = document.querySelector<HTMLElement>('#scanningHint');

      if (currentHint && isScanning) {
        currentHint.textContent = scanningBaseMessage;
      }
    }, 2600);
  }, 7200);
}

function formatDuration(milliseconds: number): string {
  if (!Number.isFinite(milliseconds) || milliseconds < 0) {
    return 'calculating';
  }

  const totalSeconds = Math.ceil(milliseconds / 1000);

  if (totalSeconds <= 0) {
    return '0s';
  }

  const minutes = Math.floor(totalSeconds / 60);
  const seconds = totalSeconds % 60;

  if (minutes <= 0) {
    return `${seconds}s`;
  }

  return `${minutes}m ${seconds.toString().padStart(2, '0')}s`;
}

function resetProgress(): void {
  scanStartedAt = 0;
  progressPanel?.classList.add('hidden');
  setText(progressLabel, 'Scan progress');
  setText(etaValue, 'Estimated remaining: calculating');

  if (progressBar) {
    progressBar.style.width = '0%';
  }
}

function renderScanProgress(progress: ScanProgress): void {
  const totalRoots = Math.max(0, progress.totalRoots ?? 0);
  const scannedRoots = Math.min(totalRoots, Math.max(0, progress.scannedRoots ?? 0));
  const totalResources = Math.max(0, progress.totalResources ?? 0);
  const scannedResources = Math.min(totalResources, Math.max(0, progress.scannedResources ?? 0));
  const duplicateGroups = Math.max(0, progress.duplicateGroups ?? currentReport?.duplicateGroups ?? 0);
  const scannedPaths = Math.max(0, progress.scannedPaths ?? 0);
  const percent = totalRoots > 0 ? Math.min(100, (scannedRoots / totalRoots) * 100) : 0;

  lastScanProgress = progress;

  if (scanStartedAt <= 0) {
    scanStartedAt = Date.now();
  }

  let remainingText = 'calculating';

  if (progress.phase === 'canceled') {
    remainingText = 'canceled';
  } else if (progress.phase === 'complete' || (totalRoots > 0 && scannedRoots >= totalRoots)) {
    remainingText = '0s';
  } else if (scannedRoots > 0 && totalRoots > scannedRoots) {
    const elapsed = Date.now() - scanStartedAt;
    const averageRootTime = elapsed / scannedRoots;
    remainingText = formatDuration(averageRootTime * (totalRoots - scannedRoots));
  }

  progressPanel?.classList.remove('hidden');
  const labelPrefix = progress.phase === 'canceled' ? 'Scan canceled' : 'Scan progress';
  setText(progressLabel, totalRoots > 0
    ? `${labelPrefix}: ${scannedRoots}/${totalRoots} roots, ${scannedPaths} files`
    : `${labelPrefix}: ${scannedPaths} files`);
  setText(etaValue, `Estimated remaining: ${remainingText}`);

  if (progressBar) {
    progressBar.style.width = `${percent}%`;
  }

  setStatsVisible(true);
  setText(resourcesValue, scannedResources);
  setText(pathsValue, scannedPaths);
  setText(duplicatesValue, duplicateGroups);
}

function resetFilters(): void {
  if (searchInput) {
    searchInput.value = '';
  }

  selectedAssetFilter = '';
  assetFilterOptions = [];
  selectedExtensionFilter = '';
  extensionFilterOptions = [];
  updateAssetFilterLabel();
  renderAssetFilterMenu();
  updateExtensionFilterLabel();
  renderExtensionFilterMenu();
  setAssetFilterOpen(false);
  setExtensionFilterOpen(false);

  setText(filterCount, '0 shown');
}

function renderInitialState(): void {
  currentReport = null;
  lastScanProgress = null;
  resetStats();
  setStatsVisible(false);

  if (duplicateList) {
    duplicateList.innerHTML = '';
    duplicateList.appendChild(createEmptyRow('No scan has been run yet.'));
  }

  resetFilters();
  resetProgress();

  clearStatus();
}

function collectAssetOptions(groups: DuplicateGroup[]): string[] {
  const values = new Set<string>();

  for (const group of groups) {
    for (const entry of group.entries) {
      if (entry.resource) {
        values.add(entry.resource);
      }
    }
  }

  return Array.from(values).sort((left, right) => left.localeCompare(right));
}

function getFileExtension(fileName: string): string {
  const normalizedName = fileName.toLowerCase();
  const lastDotIndex = normalizedName.lastIndexOf('.');

  if (lastDotIndex <= 0 || lastDotIndex >= normalizedName.length - 1) {
    return '';
  }

  return normalizedName.slice(lastDotIndex);
}

function normalizeExtension(value: string): string {
  const extension = value.trim().toLowerCase();

  if (!extension) {
    return '';
  }

  return extension.startsWith('.') ? extension : `.${extension}`;
}

function collectExtensionOptions(groups: DuplicateGroup[], configuredExtensions: string[] = []): string[] {
  const values = new Set<string>();

  for (const extension of configuredExtensions) {
    const normalizedExtension = normalizeExtension(extension);

    if (normalizedExtension) {
      values.add(normalizedExtension);
    }
  }

  for (const group of groups) {
    const extension = getFileExtension(group.fileName);

    if (extension) {
      values.add(extension);
    }
  }

  return Array.from(values).sort((left, right) => left.localeCompare(right));
}

function updateAssetFilterLabel(): void {
  setText(assetFilterLabel, selectedAssetFilter || 'All assets');
}

function setAssetFilterOpen(open: boolean): void {
  assetFilter?.classList.toggle('is-open', open);
  assetFilterMenu?.classList.toggle('hidden', !open);

  if (assetFilterButton) {
    assetFilterButton.setAttribute('aria-expanded', open ? 'true' : 'false');
  }

  if (open) {
    setExtensionFilterOpen(false);
  }
}

function renderAssetFilterMenu(): void {
  if (!assetFilterMenu) return;

  assetFilterMenu.innerHTML = '';

  const values = ['', ...assetFilterOptions];

  for (const value of values) {
    const option = document.createElement('button');
    option.className = 'clx-select-option';
    option.type = 'button';
    option.role = 'option';
    option.textContent = value || 'All assets';
    option.classList.toggle('is-selected', value === selectedAssetFilter);
    option.setAttribute('aria-selected', value === selectedAssetFilter ? 'true' : 'false');

    option.addEventListener('click', () => {
      selectedAssetFilter = value;
      updateAssetFilterLabel();
      renderAssetFilterMenu();
      setAssetFilterOpen(false);
      renderFilteredDuplicates();
    });

    assetFilterMenu.appendChild(option);
  }
}

function renderAssetOptions(groups: DuplicateGroup[]): void {
  const selectedValue = selectedAssetFilter;
  assetFilterOptions = collectAssetOptions(groups);
  selectedAssetFilter = selectedValue && assetFilterOptions.includes(selectedValue) ? selectedValue : '';
  updateAssetFilterLabel();
  renderAssetFilterMenu();
}

function updateExtensionFilterLabel(): void {
  setText(extensionFilterLabel, selectedExtensionFilter || 'All types');
}

function setExtensionFilterOpen(open: boolean): void {
  extensionFilter?.classList.toggle('is-open', open);
  extensionFilterMenu?.classList.toggle('hidden', !open);

  if (extensionFilterButton) {
    extensionFilterButton.setAttribute('aria-expanded', open ? 'true' : 'false');
  }

  if (open) {
    setAssetFilterOpen(false);
  }
}

function renderExtensionFilterMenu(): void {
  if (!extensionFilterMenu) return;

  extensionFilterMenu.innerHTML = '';

  const values = ['', ...extensionFilterOptions];

  for (const value of values) {
    const option = document.createElement('button');
    option.className = 'clx-select-option';
    option.type = 'button';
    option.role = 'option';
    option.textContent = value || 'All types';
    option.classList.toggle('is-selected', value === selectedExtensionFilter);
    option.setAttribute('aria-selected', value === selectedExtensionFilter ? 'true' : 'false');

    option.addEventListener('click', () => {
      selectedExtensionFilter = value;
      updateExtensionFilterLabel();
      renderExtensionFilterMenu();
      setExtensionFilterOpen(false);
      renderFilteredDuplicates();
    });

    extensionFilterMenu.appendChild(option);
  }
}

function renderExtensionOptions(report: ScanReport): void {
  const selectedValue = selectedExtensionFilter;
  extensionFilterOptions = collectExtensionOptions(report.duplicates, report.extensions ?? []);
  selectedExtensionFilter = selectedValue && extensionFilterOptions.includes(selectedValue) ? selectedValue : '';
  updateExtensionFilterLabel();
  renderExtensionFilterMenu();
}

function escapeRegExp(value: string): string {
  return value.replace(/[.+?^${}()|[\]\\]/g, '\\$&');
}

function createWildcardMatcher(searchValue: string): ((value: string) => boolean) {
  const value = searchValue.toLowerCase();

  if (!value.includes('*')) {
    return (candidate) => candidate.toLowerCase().includes(value);
  }

  const pattern = value
    .split('*')
    .map(escapeRegExp)
    .join('.*');
  const regex = new RegExp(pattern, 'i');

  return (candidate) => regex.test(candidate);
}

function groupMatchesSearch(group: DuplicateGroup, searchValue: string): boolean {
  if (!searchValue) return true;

  const matches = createWildcardMatcher(searchValue);

  if (matches(group.fileName)) {
    return true;
  }

  return group.entries.some((entry) => (
    matches(entry.resource) ||
    matches(entry.path) ||
    matches(entry.encryption?.label ?? '') ||
    matches(entry.encryption?.status ?? '')
  ));
}

function groupMatchesAsset(group: DuplicateGroup, resourceName: string): boolean {
  if (!resourceName) return true;

  return group.entries.some((entry) => entry.resource === resourceName);
}

function groupMatchesExtension(group: DuplicateGroup, extension: string): boolean {
  if (!extension) return true;

  return getFileExtension(group.fileName) === extension;
}

function getFilteredGroups(report: ScanReport): DuplicateGroup[] {
  const searchValue = searchInput?.value.trim() ?? '';

  return report.duplicates.filter((group) => (
    groupMatchesSearch(group, searchValue) &&
    groupMatchesAsset(group, selectedAssetFilter) &&
    groupMatchesExtension(group, selectedExtensionFilter)
  ));
}

function renderDuplicates(groups: DuplicateGroup[], emptyMessage: string): void {
  if (!duplicateList) return;

  duplicateList.innerHTML = '';

  if (groups.length === 0) {
    duplicateList.appendChild(createEmptyRow(emptyMessage));
    return;
  }

  for (const group of groups) {
    const groupKey = getGroupKey(group);
    const isResolved = resolvedGroupKeys.has(groupKey);
    const row = document.createElement('div');
    row.className = 'result-row';
    row.classList.toggle('is-resolved', isResolved);

    const header = document.createElement('div');
    header.className = 'flex items-center justify-between gap-3';

    const name = document.createElement('p');
    name.className = 'duplicate-title';
    name.textContent = group.fileName;

    const count = document.createElement('span');
    count.className = 'duplicate-count';
    count.textContent = `${group.count} copies`;

    const resolveRow = document.createElement('label');
    resolveRow.className = 'resolve-row';

    const checkbox = document.createElement('input');
    checkbox.type = 'checkbox';
    checkbox.checked = isResolved;
    checkbox.setAttribute('aria-label', `Mark ${group.fileName} as resolved`);

    const labelText = document.createElement('span');
    labelText.textContent = 'Resolved';

    checkbox.addEventListener('change', () => {
      if (checkbox.checked) {
        resolvedGroupKeys.add(groupKey);
      } else {
        resolvedGroupKeys.delete(groupKey);
      }

      renderFilteredDuplicates();
    });

    resolveRow.append(checkbox, labelText);

    const actions = document.createElement('div');
    actions.className = 'duplicate-actions';
    actions.append(resolveRow, count);

    header.append(name, actions);
    row.appendChild(header);

    for (const entry of group.entries) {
      const path = document.createElement('div');
      path.className = 'path-row';

      const text = document.createElement('div');
      text.className = 'min-w-0 flex-1';

      const meta = document.createElement('div');
      meta.className = 'entry-meta';

      const resource = document.createElement('p');
      resource.className = 'entry-resource';
      resource.textContent = entry.resource;

      const encryption = entry.encryption ?? {};
      const encryptionStatus = encryption.status ?? 'unknown';
      const encryptionLabel = encryption.label ?? 'Escrow unknown';
      const badge = document.createElement('span');
      badge.className = encryptionBadgeClasses[encryptionStatus] ?? encryptionBadgeClasses.unknown;
      badge.textContent = encryptionLabel;
      badge.title = encryption.reason ?? encryptionLabel;

      const filePath = document.createElement('p');
      filePath.className = 'entry-path';
      filePath.textContent = entry.path;

      meta.append(resource, badge);
      text.append(meta, filePath);
      path.appendChild(text);
      row.appendChild(path);
    }

    duplicateList.appendChild(row);
  }
}

function renderScanningState(): void {
  if (!duplicateList) return;

  setStatsVisible(true);
  resetStats();
  duplicateList.innerHTML = '';
  duplicateList.appendChild(createScanningRow());
  setText(filterCount, 'Scanning');
  startScanningMessages();
}

function renderFilteredDuplicates(): void {
  if (!currentReport) {
    renderDuplicates([], 'No scan has been run yet.');
    setText(filterCount, '0 shown');
    return;
  }

  const filteredGroups = getFilteredGroups(currentReport);
  const orderedGroups = filteredGroups
    .map((group, index) => ({
      group,
      index,
      resolved: resolvedGroupKeys.has(getGroupKey(group)),
    }))
    .sort((left, right) => {
      if (left.resolved !== right.resolved) {
        return left.resolved ? 1 : -1;
      }

      return left.index - right.index;
    })
    .map((entry) => entry.group);
  const totalGroups = currentReport.duplicates.length;

  setText(filterCount, `${filteredGroups.length} of ${totalGroups} shown`);

  const hasActiveFilters = (
    (searchInput?.value.trim() ?? '') !== '' ||
    selectedAssetFilter !== '' ||
    selectedExtensionFilter !== ''
  );
  const emptyMessage = hasActiveFilters
    ? 'No duplicate filenames match the current filters.'
    : 'No duplicated MLO, prop or collision filenames found.';

  renderDuplicates(orderedGroups, emptyMessage);
}

function renderReport(report: ScanReport): void {
  currentReport = report;
  setStatsVisible(true);
  setText(resourcesValue, report.scannedResources);
  setText(pathsValue, report.scannedPaths);
  setText(duplicatesValue, report.duplicateGroups);

  renderAssetOptions(report.duplicates);
  renderExtensionOptions(report);
  renderFilteredDuplicates();
}

async function loadCachedReport(): Promise<void> {
  const loadId = ++cachedReportLoadId;

  try {
    const response = await nui<LastReportResponse>('getLastReport');

    if (loadId !== cachedReportLoadId || isScanning) {
      return;
    }

    if (!response.ok) {
      setErrorStatus(response.error ?? 'Last scan could not be loaded.');
      return;
    }

    if (response.report) {
      renderReport(response.report);
    }
  } catch (error) {
    if (loadId !== cachedReportLoadId || isScanning) {
      return;
    }

    const message = error instanceof Error ? error.message : 'Unknown error.';
    setErrorStatus(message);
  }
}

async function runScan(): Promise<void> {
  isScanning = true;
  cancelRequested = false;
  currentReport = null;
  setLoading(true);
  clearStatus();
  renderScanningState();
  resetProgress();
  lastScanProgress = null;
  scanStartedAt = Date.now();

  try {
    const response = await nui<ScanResponse>('scan');

    if (!response.ok) {
      setErrorStatus(response.error ?? 'Scan failed.');
      renderFilteredDuplicates();
      return;
    }

    resolvedGroupKeys = new Set<string>();
    renderReport(response.report);
    renderScanProgress({
      phase: response.report.canceled ? 'canceled' : 'complete',
      scannedRoots: response.report.scannedRoots,
      totalRoots: response.report.totalRoots ?? response.report.scannedRoots,
      scannedResources: response.report.scannedResources,
      totalResources: response.report.scannedResources,
      duplicateGroups: response.report.duplicateGroups,
      scannedPaths: response.report.scannedPaths,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Unknown error.';
    setErrorStatus(message);
    renderFilteredDuplicates();
  } finally {
    stopScanningMessages();
    isScanning = false;
    cancelRequested = false;
    setLoading(false);
  }
}

async function cancelScan(): Promise<void> {
  if (!isScanning || cancelRequested) return;

  cancelRequested = true;
  setLoading(true, true);

  try {
    const response = await nui<CancelScanResponse>('cancelScan');

    if (!isScanning) {
      return;
    }

    if (!response.ok) {
      cancelRequested = false;
      setLoading(true);
      setErrorStatus(response.error ?? 'Scan could not be canceled.');
    }
  } catch (error) {
    if (!isScanning) {
      return;
    }

    cancelRequested = false;
    setLoading(true);
    const message = error instanceof Error ? error.message : 'Unknown error.';
    setErrorStatus(message);
  }
}

async function closeUi(): Promise<void> {
  cachedReportLoadId += 1;
  stopScanningMessages();
  document.body.classList.add('hidden');
  await nui('close');
}

window.addEventListener('message', (event: MessageEvent<{ action?: string; payload?: ScanProgress }>) => {
  if (event.data.action === 'open') {
    document.body.classList.remove('hidden');

    if (isScanning) {
      clearStatus();
      renderScanningState();
      if (lastScanProgress) {
        renderScanProgress(lastScanProgress);
      }
      return;
    }

    renderInitialState();
    void loadCachedReport();
  }

  if (event.data.action === 'close') {
    cachedReportLoadId += 1;
    stopScanningMessages();
    document.body.classList.add('hidden');
  }

  if (event.data.action === 'scanProgress') {
    renderScanProgress((event.data.payload ?? {}) as ScanProgress);
  }
});

scanButton?.addEventListener('click', () => {
  if (isScanning) {
    void cancelScan();
    return;
  }

  void runScan();
});

closeButton?.addEventListener('click', () => {
  void closeUi();
});

searchInput?.addEventListener('input', () => {
  renderFilteredDuplicates();
});

assetFilterButton?.addEventListener('click', (event) => {
  event.stopPropagation();
  setAssetFilterOpen(assetFilterMenu?.classList.contains('hidden') ?? true);
});

assetFilterMenu?.addEventListener('click', (event) => {
  event.stopPropagation();
});

extensionFilterButton?.addEventListener('click', (event) => {
  event.stopPropagation();
  setExtensionFilterOpen(extensionFilterMenu?.classList.contains('hidden') ?? true);
});

extensionFilterMenu?.addEventListener('click', (event) => {
  event.stopPropagation();
});

document.addEventListener('click', () => {
  setAssetFilterOpen(false);
  setExtensionFilterOpen(false);
});

window.addEventListener('keydown', (event) => {
  const hasOpenFilter = (
    (assetFilterMenu !== null && !assetFilterMenu.classList.contains('hidden')) ||
    (extensionFilterMenu !== null && !extensionFilterMenu.classList.contains('hidden'))
  );

  if (event.key === 'Escape' && hasOpenFilter) {
    setAssetFilterOpen(false);
    setExtensionFilterOpen(false);
    event.preventDefault();
    return;
  }

  if (event.key === 'Escape') {
    void closeUi();
  }
});

void nui('ready').catch(() => undefined);
