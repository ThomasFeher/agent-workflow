// workflows/plan-scouts.js
// Durable-subagents workflow: run scout questions with configurable
// concurrency.
// Scouts are read-only, so every call sets writer:false to opt out of the
// per-worktree writer lock (otherwise DSA infers a writer from the scout's
// unrestricted Pi toolset and serializes the scouts).
// Default: standard behavior (no artificial concurrency limit).
// Caller may pass args.maxParallel (positive integer) to limit concurrency for
// this workflow.
// For host-wide durable-subagents concurrency,
// prefer DSA config `maxRunning` (or `maxWipPerOrigin`).

const questions = Array.isArray(args.questions) ? args.questions : [];
const maxParallelRaw = args.maxParallel;
const maxParallel =
  maxParallelRaw === undefined || maxParallelRaw === null || maxParallelRaw === ""
    ? Infinity
    : Math.max(1, Math.floor(Number(maxParallelRaw)));

if (!Number.isFinite(maxParallel) && maxParallel !== Infinity) {
  return { ok: false, status: "failed", error: "args.maxParallel must be a positive integer" };
}
if (questions.length === 0) {
  return { ok: false, status: "failed", error: "args.questions[] required" };
}

const normalize = (q, i) => {
  if (!q || typeof q !== "object") return { id: `S${i + 1}`, task: "" };
  const id = String(q.id ?? `S${i + 1}`);
  const task = String(q.task ?? q.question ?? "").trim();
  return { id, task };
};

const items = questions.map(normalize);
if (items.some((q) => !q.task)) {
  return { ok: false, status: "failed", error: "each question needs id and task/question" };
}

const context = typeof args.context === "string" ? args.context.trim() : "";
const agent = typeof args.agent === "string" && args.agent.trim() ? args.agent.trim() : "scout";
const cwd = typeof args.cwd === "string" && args.cwd.trim() ? args.cwd.trim() : undefined;

const findings = new Array(items.length);
let next = 0;
let failed = null;

const runOne = async (index) => {
  if (failed) return;
  const { id, task } = items[index];
  emit({ phase: "scout:start", id, index: index + 1, total: items.length });

  const spec = {
    agent,
    task: context ? `${context}\n\n${task}` : task,
    writer: false,
  };
  if (cwd) spec.cwd = cwd;

  const r = await runs.run(id, spec);

  findings[index] = {
    id,
    ok: !!r.ok,
    status: r.status,
    output: r.output ?? "",
    data: r.data ?? null,
  };
  emit({ phase: "scout:done", id, ok: !!r.ok, status: r.status });

  if (!r.ok && !failed) {
    failed = { index, id, status: r.status };
  }
};

const worker = async () => {
  while (!failed) {
    const i = next++;
    if (i >= items.length) return;
    await runOne(i);
  }
};

const workerCount = Math.min(
  items.length,
  maxParallel === Infinity ? items.length : maxParallel,
);
await Promise.all(Array.from({ length: workerCount }, () => worker()));

if (failed) {
  return {
    ok: false,
    status: "blocked",
    error: `Scout ${failed.id} ended with ${failed.status}`,
    maxParallel: maxParallel === Infinity ? "unlimited" : maxParallel,
    findings: findings.filter(Boolean),
  };
}

return {
  ok: true,
  status: "done",
  maxParallel: maxParallel === Infinity ? "unlimited" : maxParallel,
  scoutsRun: findings.length,
  findings,
};
