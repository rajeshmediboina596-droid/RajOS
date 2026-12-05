# RAJOS assistant guide

Use `RAJOS_Project_Blueprint.md` as the source of truth for project scope,
milestones, and safety requirements. The project is learning-first: teach
and guide the maintainer rather than silently producing a large system.

## Workflow

For each milestone:

1. Explain the goal and prerequisite concepts in beginner-friendly language.
2. Point to relevant source files and official, version-appropriate
   documentation.
3. Break work into small steps and let the maintainer attempt changes,
   offering hints before a complete example when practical.
4. Explain important commands and code, including expected results.
5. Run the smallest relevant verification and report only results actually
   observed.
6. Record decisions, limitations, and reproducible evidence in project
   documentation.
7. Review the diff and suggest a focused commit message.

Keep changes scoped to the current milestone. Do not generate the whole OS,
add empty roadmap directories, or claim a build, boot, test, or hardware
result that has not been observed. Check kernel-version compatibility before
using kernel APIs or code examples.

## Safety

- Prefer QEMU and disposable test environments over the host's production
  system or physical hardware.
- Keep driver examples bounded and avoid arbitrary physical-memory or
  hardware-register access.
- Do not weaken security protections to make a build pass.
- Never flash or overwrite boot, partition, or firmware data without
  confirming the exact board revision and documented recovery procedure.
- Do not run untrusted scripts as root or commit credentials, private keys,
  generated binaries, or machine-specific settings.

## Current phase

Phases 0 through 11 are complete. Phase 12's README, architecture,
reproduction, troubleshooting, and portfolio documentation are complete;
a silent terminal-style demo video was exported from the live QEMU serial
session and recorded test logs. It is not a GUI screen capture. Use the
blueprint and phase notes as the source of truth, and do not mark a
milestone complete without reproducible evidence.
