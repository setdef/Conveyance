# Security policy

## Report a vulnerability privately

Report a vulnerability in Conveyance through GitHub's private vulnerability reporting, never on [the forum](https://forum.setdef.com/c/conveyance), in an email thread, or anywhere else others can read it:

1. Open [the repository's Security tab](https://github.com/setdef/Conveyance/security) and choose **Report a vulnerability**, or go straight to [a new private advisory](https://github.com/setdef/Conveyance/security/advisories/new).
2. Fill in the form. Only the project's maintainers can see what you send.

If you aren't sure that a problem is a vulnerability, report it privately anyway. Conveyance rewrites a project's files, so a fault that lets it write outside the project, or run a project's code, is a vulnerability.

## What to include

- What `conveyance --version` prints: the version of Conveyance, and the Ruby that it runs on.
- Your system: its operating system and processor. For a JavaScript project, also your versions of Node.js and TypeScript.
- How to reproduce the problem: the language and files involved, the command you ran, and what happened.

## Which versions get fixes

[The README's Compatibility section](README.md#compatibility) lists the systems and languages that Conveyance supports, and their versions. It makes no promise that an earlier release gets a fix. A fix ships in a new release, so install [the latest release](https://github.com/setdef/Conveyance/releases/latest).
