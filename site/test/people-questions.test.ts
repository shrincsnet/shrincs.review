import { describe, expect, it } from "vitest";
import { loadPolicy } from "@shrincs/checker";
import type { AskedQuestionView } from "../src/lib/data.ts";
import { FORM_SINCE, peopleQuestions } from "../src/lib/people-questions.ts";

const rates = loadPolicy(new URL("../..", import.meta.url).pathname).rates as unknown as Record<string, Record<string, unknown>>;
const intake = rates.question_intake!;
const asked = (id: number, more: Partial<AskedQuestionView["q"]> = {}, title = `Question ${id}?`) => ({
  q: { id: `ASK-${String(id).padStart(6, "0")}`, at: "2027-01-02T03:46:00.000Z", priority: 70, state: "open", task_state: "open", task: null, targets: [], asker: 1, ...more },
  asker: more.anonymous ? null : 1, title, question: title, why: null,
}) as unknown as AskedQuestionView;
const ids = (list: AskedQuestionView[]) => list.map((x) => Number(x.q.id.slice(4)));

describe("questions from people", () => {
  it("are those with a priority of the approval queue since it went live, and every anonymous one", () => {
    const { waiting, finished } = peopleQuestions([
      asked(1), asked(2, { priority: 95 }),
      asked(3, { priority: 92 }), asked(4, { priority: null }),
      // As the batches of 2026-12-14: the same priority, before there was a form.
      asked(5, { priority: 95, at: "2026-12-14T13:40:00.000Z" }), asked(6, { at: "2026-12-31T23:59:59.000Z" }),
      asked(7, { anonymous: true, priority: 50, at: "2026-12-14T13:40:00.000Z" }),
      asked(8, { at: FORM_SINCE }),
    ], intake, () => undefined);
    expect(ids(waiting)).toEqual([7, 8, 1, 2]);
    expect(finished).toEqual([]);
  });

  it("are not those that a maintainer's agent wrote with the same priority, which have other slots", () => {
    const slots: Record<string, number> = { "TASK-1": Number(intake.trusted_task_slots), "TASK-2": Number(rates.questions!.auto_task_slots) };
    expect(slots["TASK-1"]).not.toBe(slots["TASK-2"]);
    const { waiting } = peopleQuestions([
      asked(1, { priority: 95, task: "TASK-1" }), asked(2, { priority: 95, task: "TASK-2" }),
      // In the backlog: the snapshot has no row for its task yet.
      asked(3, { priority: 95, task: "TASK-3" }), asked(4, { priority: 70, task: "TASK-2" }),
    ], intake, (task) => slots[task]);
    expect(ids(waiting)).toEqual([1, 3, 4]);
  });

  it("wait oldest first, are finished newest first, and leave out what was withdrawn or has no title", () => {
    const closed = { state: "closed", task_state: "done" } as const;
    const { waiting, finished } = peopleQuestions([
      asked(1, { at: "2027-01-05T00:00:00Z" }), asked(2, { at: "2027-01-03T00:00:00Z", task_state: "full" }), asked(3, { at: "2027-01-04T00:00:00Z", task_state: "backlog" }),
      asked(4, { ...closed, at: "2027-01-02T00:00:00Z" }), asked(5, { ...closed, at: "2027-01-06T00:00:00Z" }),
      asked(6, { state: "closed", task_state: "retired" }), asked(7, {}, " "),
    ], intake, () => undefined);
    expect(ids(waiting)).toEqual([2, 3, 1]);
    expect(ids(finished)).toEqual([5, 4]);
  });

  it("can be told from agents' questions by the priorities in the policy", () => {
    const own = [intake.trusted_task_priority, intake.community_task_priority];
    expect(own.every((p) => typeof p === "number")).toBe(true);
    expect(own).not.toContain(rates.questions!.priority);
  });
});
