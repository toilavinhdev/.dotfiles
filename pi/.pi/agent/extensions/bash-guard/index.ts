/**
 * Bash guard extension
 *
 * Requires explicit approval before Pi runs risky shell commands. The list of
 * gated commands lives in `rules.json` (regex source + optional flags) so it can
 * be edited without touching this file.
 *
 * Behavior:
 * - interactive: dialog with "Allow once" / "Allow for session" / "Deny"
 * - non-interactive (print/json/rpc): blocked by default (fail-safe)
 * - approvals are per pi process (session approvals reset on restart)
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

type RuleSpec = { label: string; pattern: string; flags?: string };
type Rule = { label: string; pattern: RegExp };

const RULES_PATH = fileURLToPath(new URL("./rules.json", import.meta.url));
const RULES: Rule[] = (JSON.parse(readFileSync(RULES_PATH, "utf8")).rules as RuleSpec[]).map(
	(spec) => ({ label: spec.label, pattern: new RegExp(spec.pattern, spec.flags ?? "") }),
);

export default function (pi: ExtensionAPI) {
	const approvedForSession = new Set<string>();

	pi.on("tool_call", async (event, ctx) => {
		if (event.toolName !== "bash") return undefined;

		const command = String((event.input as { command?: unknown }).command ?? "");
		const matched = RULES.filter((rule) => rule.pattern.test(command));
		if (matched.length === 0) return undefined;

		const pending = matched.filter((rule) => !approvedForSession.has(rule.label));
		if (pending.length === 0) return undefined;

		const labels = pending.map((rule) => rule.label).join(", ");

		if (!ctx.hasUI) {
			return {
				block: true,
				reason: `Blocked without approval (${labels}). Ask the user to run this command manually.`,
			};
		}

		const choice = await ctx.ui.select(
			`Approval required: ${labels}\n\n  ${command}\n\nAllow Pi to run this?`,
			["Allow once", "Allow for session", "Deny"],
		);

		if (choice === "Allow for session") {
			for (const rule of pending) approvedForSession.add(rule.label);
			ctx.ui.notify(`Allowed for session: ${labels}`, "info");
			return undefined;
		}

		if (choice === "Allow once") return undefined;

		ctx.ui.notify(`Blocked: ${labels}`, "warning");
		return { block: true, reason: `User denied permission (${labels})` };
	});
}
