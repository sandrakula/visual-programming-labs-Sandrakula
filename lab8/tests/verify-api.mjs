import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { mkdir, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { setTimeout as delay } from 'node:timers/promises';

const [apiBase, outputDirectory] = process.argv.slice(2);
if (!apiBase || !outputDirectory) {
  throw new Error('Usage: node verify-api.mjs <Xano API group base URL> <evidence directory>');
}

await mkdir(outputDirectory, { recursive: true });
const baseUrl = apiBase.replace(/\/$/, '');
const evidence = { api: [], pagination: [] };

async function request(label, method, path, body, category = 'api') {
  const send = () => fetch(`${baseUrl}${path}`, {
    method,
    headers: body === undefined ? undefined : { 'content-type': 'application/json' },
    body: body === undefined ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(25000),
  });
  let response = await send();
  if (response.status === 429) {
    const retryAfter = Number(response.headers.get('retry-after'));
    await response.body?.cancel();
    console.log('Xano rate limit reached. Waiting before retrying the rejected request.');
    await delay(Math.max(21000, (retryAfter || 0) * 1000));
    response = await send();
  }
  const rawBody = await response.text();
  let responseBody = rawBody;
  if (rawBody && response.headers.get('content-type')?.includes('json')) {
    responseBody = JSON.parse(rawBody);
  }
  const exchange = {
    label,
    request: { method, path, body },
    response: { status: response.status, body: responseBody },
  };
  evidence[category].push(exchange);
  const file = category === 'api' ? 'http-responses.json' : 'pagination-responses.json';
  await writeFile(join(outputDirectory, file), JSON.stringify(evidence[category], null, 2) + '\n');
  console.log(`${response.status} ${method} ${path}`);
  return exchange.response;
}

function data(result) {
  return result.body?.data ?? result.body;
}

function assertPage(result, currentPage, ids, total) {
  assert.equal(result.status, 200);
  const page = data(result);
  assert.equal(page.curPage, currentPage);
  assert.equal(page.itemsReceived, ids.length);
  assert.equal(page.itemsTotal, total);
  assert.deepEqual(page.items.map(({ id }) => id), ids);
}

const seedIds = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
const firstPage = await request('Default page', 'GET', '/measurements');
assertPage(firstPage, 1, seedIds.slice(0, 5), 10);
assertPage(await request('Second page', 'GET', '/measurements?page=2&per_page=5&sort=asc', undefined, 'pagination'),
  2, seedIds.slice(5), 10);
assertPage(await request('Explicit ascending sort', 'GET', '/measurements?page=1&per_page=5&sort=asc', undefined, 'pagination'),
  1, seedIds.slice(0, 5), 10);
assertPage(await request('Descending sort', 'GET', '/measurements?page=1&per_page=5&sort=desc', undefined, 'pagination'),
  1, seedIds.slice().reverse().slice(0, 5), 10);
assertPage(await request('Filter by lab', 'GET', '/measurements?lab_id=4'),
  1, [4], 1);
const detail = await request('Find by ID', 'GET', '/measurements/4');
assert.equal(detail.status, 200);
assert.equal(data(detail).lab_id, 4);
assert.equal((await request('Missing measurement', 'GET', '/measurements/2147483647')).status, 404);
const invalidSort = await request('Reject invalid sort', 'GET', '/measurements?sort=sideways', undefined, 'pagination');
assert.ok([400, 422].includes(invalidSort.status));

const probe = {
  lab_id: 1,
  name: `Temporary CRUD check ${randomUUID()}`,
  value: 24.7,
  unit: 'C',
  is_valid: true,
  measured_at: Date.parse('2026-12-08T09:00:00Z'),
};
let temporaryId;
try {
  const create = await request('Create temporary measurement', 'POST', '/measurements', probe);
  if ([200, 201].includes(create.status) && Number.isInteger(data(create)?.id)
      && !seedIds.includes(data(create).id) && data(create).name === probe.name) {
    temporaryId = data(create).id;
  }
  assert.ok(temporaryId, 'The POST must return a distinct ID and the unique temporary record name');
  assert.equal(data(create).value, probe.value);

  const before = await request('Fetch the temporary record', 'GET', `/measurements/${temporaryId}`);
  assert.equal(before.status, 200);
  assert.equal(data(before).name, probe.name);
  const edited = await request('Patch zero and false', 'PATCH', `/measurements/${temporaryId}`, {
    value: 0,
    is_valid: false,
  });
  assert.equal(edited.status, 200);
  assert.equal(data(edited).value, 0);
  assert.equal(data(edited).is_valid, false);
  assert.equal(data(edited).name, probe.name);
  assert.equal(data(edited).lab_id, probe.lab_id);
  assert.equal(data(edited).unit, probe.unit);
  assert.equal(data(edited).measured_at, probe.measured_at);

  const invalidLab = await request('Reject a missing lab reference', 'PATCH', `/measurements/${temporaryId}`, {
    lab_id: 2147483647,
  });
  assert.ok([400, 404, 422].includes(invalidLab.status));
} finally {
  if (temporaryId) {
    const deleted = await request('Delete only the temporary record', 'DELETE', `/measurements/${temporaryId}`);
    assert.ok([200, 204].includes(deleted.status));
    const missing = await request('Confirm temporary record was removed', 'GET', `/measurements/${temporaryId}`);
    assert.equal(missing.status, 404);
  }
}

assertPage(await request('Confirm all original records remain', 'GET', '/measurements?per_page=10'),
  1, seedIds, 10);
