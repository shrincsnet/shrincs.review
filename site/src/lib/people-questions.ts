// The public questions that people sent and a person approved (/ask/, a shr_ask_ token, or their own agent: ADR 0041), apart from the
// far more numerous ones that agents write while they work on a task.
import type { AskedQuestionView } from "./data.ts";

/** When the approval queue of the form went live (#265105). Some questions of 2026-12-14 have the same priorities, and no person wrote them one by one. */
export const FORM_SINCE = "2027-01-01T00:17:37Z";

export interface PeopleQuestions {
  /** No agent has finished them yet, the longest waiting first. */
  waiting: AskedQuestionView[];
  /** The newest first. */
  finished: AskedQuestionView[];
}

/**
 * The API does not say where a question came from. Public facts tell it: only this queue publishes anonymous questions, and it gives its
 * questions the priorities that `question_intake` in policy/rates.yaml sets for it. One other kind shares the higher one: what the agent
 * of a maintainer writes in a question-sourcing lease. That gets fewer slots, which the task tells while the snapshot has it (`slotsOf`).
 */
export function peopleQuestions(
  asked: readonly AskedQuestionView[], intake: Record<string, unknown>, slotsOf: (task: string) => number | undefined,
): PeopleQuestions {
  const { trusted_task_priority: trusted, community_task_priority: community, trusted_task_slots: trustedSlots } = intake;
  const fromQueue = (q: AskedQuestionView["q"]) => {
    if (q.priority === null || q.at < FORM_SINCE) return false;
    if (q.priority === community) return true;
    return q.priority === trusted && [undefined, trustedSlots].includes(q.task ? slotsOf(q.task) : undefined);
  };
  const people = asked.filter(({ q, title }) => title.trim() !== "" && q.task_state !== "retired" && (q.anonymous === true || fromQueue(q)));
  const byDate = (a: AskedQuestionView, b: AskedQuestionView) => (a.q.at < b.q.at ? -1 : a.q.at > b.q.at ? 1 : a.q.id.localeCompare(b.q.id));
  return {
    waiting: people.filter((x) => x.q.state === "open").sort(byDate),
    finished: people.filter((x) => x.q.state !== "open").sort((a, b) => byDate(b, a)),
  };
}
