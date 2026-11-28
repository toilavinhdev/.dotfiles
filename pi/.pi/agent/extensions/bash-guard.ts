/**
 * Bash guard extension
 *
 * Requires explicit approval before Pi runs risky shell commands:
 * git push, rm, git reset --hard, git clean -f, git stash drop/clear,
 * sudo, stow -D, disk/format tools, chmod -R 777.
 *
 * Behavior:
 * - interactive: dialog with "Allow once" / "Allow for session" / "Deny"
 * - non-interactive (print/json/rpc): blocked by default (fail-safe)
 * - approvals are per pi process (session approvals reset on restart)
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

type Rule = { label: string; pattern: RegExp };

const RULES: Rule[] = [
	{ label: "git push", pattern: /\bgit\b[^\n]*\bpush\b(?![^\n]*--dry-run)/ },
	{ label: "git reset --hard", pattern: /\bgit\b[^\n]*\breset\b[^\n]*--hard\b/ },
	{ label: "git clean -f", pattern: /\bgit\b[^\n]*\bclean\b[^\n]*\s-[a-zA-Z]*f/ },
	{ label: "git checkout/restore .", pattern: /\bgit\b[^\n]*\b(checkout|restore)\b[^\n]*(\s--\s+\.|\s\.\s*$)/ },
	{ label: "git branch -D", pattern: /\bgit\b[^\n]*\bbranch\b[^\n]*\s-D\b/ },
	{ label: "git stash drop/clear", pattern: /\bgit\b[^\n]*\bstash\b[^\n]*\b(drop|clear)\b/ },
	{ label: "rm", pattern: /\brm\b/ },
	{ label: "sudo", pattern: /\bsudo\b/ },
	{ label: "stow -D", pattern: /\bstow\b[^\n]*\s-[a-zA-Z]*D\b/ },
	{ label: "disk/format", pattern: /\b(mkfs(\.\w+)?|dd|shred|truncate|wipefs)\b/ },
	{ label: "chmod -R 777", pattern: /\bchmod\b[^\n]*\s-R\b[^\n]*777/ },
];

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
