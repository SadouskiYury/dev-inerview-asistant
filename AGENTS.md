# Project workflow

## Changelog for every contributor

Every agent and subagent that changes project files must update the root
`CHANGELOG.md` before handing off work. This applies to code, content, tests,
configuration and documentation. Read-only reviews need no entry.

- Write in English under `## Unreleased`, using the relevant `### Added`,
  `### Changed`, `### Fixed`, `### Removed` or `### Security` section.
- Add a separate bullet for your own work. Use the format
  `- **[agent-name]** Describe the change and its observable effect.`
  Use your task name or a short descriptive role. Keep related edits in one bullet.
- Read the latest file immediately before editing. Preserve other contributors'
  entries, including parallel changes. If an edit conflicts, reread and reapply
  only your bullet. Never replace the file with an older copy.
- Include your entry with your changes in the same commit when committing.
  If another agent handles commits, mention your entry in the handoff.
- Keep private examples, personal details, credentials and local paths out of the log.
  Do not open a release section or move unreleased entries unless asked.

The coordinating agent checks the final diff for missing or duplicate entries
before committing. A changelog-only edit does not need a recursive entry.

## Language and verification

Keep UI and public learning materials available in English and Russian. Preserve common technical terms such as SOLID, CAP and ACID. Keep answer IDs and scoring positions identical across locales. Never translate or commit private user answers.

Run the relevant tests before committing. Use a feature branch and a pull request for changes spanning multiple parts of the application. Report separately which checks ran locally and which ran in GitHub Actions.
