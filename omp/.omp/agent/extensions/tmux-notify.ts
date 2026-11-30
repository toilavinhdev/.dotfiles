/**
 * tmux notify extension for oh-my-pi
 *
 * Marks the tmux window that runs omp so you can see, from another window,
 * that the agent finished (green) or is waiting for an approval (red).
 *
 * The flag is written to the tmux window option @agent_status, which
 * tmux.conf renders in its window-status-format. Any other agent/tool can
 * use the same option (done | ask) and get the same badges.
 *
 * The window clears itself when selected (tmux.conf hook
 * after-select-window), so switching to the window = "read". If the window
 * is already active, nothing is set.
 *
 * This is the omp port of the Pi tmux-notify extension:
 * - `agent_settled`  -> `agent_end`
 * - `ui_prompt_start/end` -> `tool_approval_requested/resolved`
 * - handlers ignore subagent sessions so a child does not paint the parent
 */

import type { ExtensionAPI } from "@oh-my-pi/pi-coding-agent";
import { execFile } from "node:child_process";

const PANE = process.env.TMUX_PANE;

type Status = "done" | "ask" | null;

function tmux(args: string[]): Promise<string> {
	const { promise, resolve } = Promise.withResolvers<string>();
	execFile("tmux", args, { timeout: 2000 }, (error, stdout) => {
		resolve(error ? "" : stdout.trim());
	});
	return promise;
}

async function setStatus(state: Status): Promise<void> {
	if (!PANE) return;

	const window = await tmux(["display-message", "-p", "-t", PANE, "#{window_id}"]);
	if (!window) return;

	if (state === null) {
		await tmux(["set-option", "-w", "-t", window, "-u", "@agent_status"]);
		return;
	}

	// already looking at this window: nothing to highlight
	const active = await tmux(["display-message", "-p", "-t", PANE, "#{window_active}"]);
	if (active === "1") {
		await tmux(["set-option", "-w", "-t", window, "-u", "@agent_status"]);
		return;
	}

	await tmux(["set-option", "-w", "-t", window, "@agent_status", state]);
}

export default function (pi: ExtensionAPI) {
	// approvals currently waiting for the user, by tool call id
	const pending = new Set<string>();

	pi.on("agent_start", async (_event, ctx) => {
		if (ctx.agent.kind !== "main") return;
		pending.clear();
		await setStatus(null);
	});

	pi.on("tool_approval_requested", async (event, ctx) => {
		if (ctx.agent.kind !== "main") return;
		pending.add(event.toolCallId);
		await setStatus("ask");
	});

	pi.on("tool_approval_resolved", async (event, ctx) => {
		if (ctx.agent.kind !== "main") return;
		pending.delete(event.toolCallId);
		if (pending.size === 0) await setStatus(null);
	});

	pi.on("agent_end", async (_event, ctx) => {
		if (ctx.agent.kind !== "main") return;
		pending.clear();
		await setStatus("done");
	});

	pi.on("session_shutdown", async (_event, ctx) => {
		if (ctx.agent.kind !== "main") return;
		pending.clear();
		await setStatus(null);
	});
}
