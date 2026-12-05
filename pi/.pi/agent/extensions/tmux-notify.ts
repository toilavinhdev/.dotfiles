/**
 * tmux notify extension
 *
 * Marks the tmux window that runs pi so you can see, from another window, that
 * the agent finished (green ✔) or is waiting for an approval/answer (red ●).
 *
 * The flag is written to the tmux window option @agent_status, which tmux.conf
 * renders in its window-status-format. Any other agent/tool can use the same
 * option (done | ask) and get the same badges.
 *
 * The window clears itself when selected (tmux.conf hook after-select-window),
 * so switching to the window = "read". If the window is already active,
 * nothing is set and no sound is played.
 *
 * A notification sound (sounds/dingdong.wav) plays whenever a badge is set,
 * using the first available player (paplay, pw-play, ffplay, aplay, afplay).
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { execFile } from "node:child_process";
import { fileURLToPath } from "node:url";

const PANE = process.env.TMUX_PANE;
const SOUND = fileURLToPath(new URL("./sounds/dingdong.wav", import.meta.url));

type Status = "done" | "ask" | null;

function tmux(args: string[]): Promise<string> {
	return new Promise((resolve) => {
		execFile("tmux", args, { timeout: 2000 }, (error, stdout) => {
			resolve(error ? "" : stdout.trim());
		});
	});
}

// try to play a file with the first player that exists; resolves true on success
function tryPlay(cmd: string, args: string[]): Promise<boolean> {
	return new Promise((resolve) => {
		execFile(cmd, args, { timeout: 4000 }, (error) => resolve(!error));
	});
}

async function playSound(): Promise<void> {
	const players: [string, string[]][] = [
		["paplay", [SOUND]],
		["pw-play", [SOUND]],
		["ffplay", ["-nodisp", "-autoexit", "-loglevel", "error", SOUND]],
		["aplay", ["-q", SOUND]],
		["afplay", [SOUND]], // macOS
	];
	for (const [cmd, args] of players) {
		if (await tryPlay(cmd, args)) return;
	}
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
	// fire-and-forget so we never delay the event handler
	void playSound();
}

export default function (pi: ExtensionAPI) {
	pi.on("agent_start", async () => {
		await setStatus(null);
	});

	pi.on("ui_prompt_start", async () => {
		await setStatus("ask");
	});

	pi.on("ui_prompt_end", async () => {
		await setStatus(null);
	});

	pi.on("agent_settled", async () => {
		await setStatus("done");
	});

	pi.on("session_shutdown", async () => {
		await setStatus(null);
	});
}
