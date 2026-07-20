#!/usr/bin/env node

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));

const pluginRoot = process.env.PLUGIN_ROOT || path.resolve(__dirname, "..");
const skillPath = path.join(
  pluginRoot,
  "skills",
  "using-supercoder",
  "SKILL.md",
);

function stripFrontmatter(markdown) {
  return markdown.replace(/^---\r?\n[\s\S]*?\r?\n---\r?\n/, "").trim();
}

try {
  const skill = stripFrontmatter(fs.readFileSync(skillPath, "utf8"));
  const additionalContext = [
    "<SUPERCODER_SESSION_START>",
    "The Supercoder unified entry skill `using-supercoder` is already loaded below.",
    "Use it only for software-development work and route simple tasks through its fast path.",
    skill,
    "</SUPERCODER_SESSION_START>",
  ].join("\n\n");

  process.stdout.write(
    JSON.stringify({
      hookSpecificOutput: {
        hookEventName: "SessionStart",
        additionalContext,
      },
    }),
  );
} catch (error) {
  process.stderr.write(`Supercoder startup hook failed: ${error.message}\n`);
  process.exitCode = 1;
}
