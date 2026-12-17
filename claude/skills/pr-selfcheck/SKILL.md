---
name: pr-selfcheck
description: Perform a self-review of a PR before requesting human review. TRIGGER when user invokes /pr-selfcheck or when a workflow calls for a self-review after PR creation. Accepts a PR number as an argument.
model: sonnet
effort: high
context: fork
agent: general-purpose
---

# PR Self-Check

Perform a self-review of the specified PR to catch issues before a human reviewer sees it.

## Steps

1. Retrieve PR metadata:
   `gh pr view <number> --json title,body,url,additions,deletions,files,commits,labels,headRefName,baseRefName`
1. Retrieve the diff:
   `gh pr diff <number>`
1. When verifying a body claim needs file contents at the PR head,
   run `git fetch origin pull/<number>/head` once and read via
   `git show FETCH_HEAD:<path>`. When a body claim asserts repository
   state at the PR head and shows the query it rests on, re-run that
   query with `FETCH_HEAD` as its tree-ish argument
   (`git grep <pattern> FETCH_HEAD`). A result that contradicts the
   claim is a Fix; incidental differences such as line numbers or
   unrelated new hits are not a contradiction. A query that takes no
   tree-ish argument cannot be re-run at the PR head, and the claim
   resting on it is unverifiable. Do not create local branches and do
   not run `git branch -D`/`-d` (branch deletion blocks on a permission
   prompt)
1. When a check needs a file as it stood before the change, read it at
   the merge base of the PR head and the PR's own base branch. Run
   `git fetch origin <baseRefName>` with the value the metadata step
   returned and capture `git rev-parse FETCH_HEAD` as the base tip, then
   run `git fetch origin pull/<number>/head`. Take
   `git merge-base <base tip> FETCH_HEAD` and read through
   `git show <merge base>:<path>`. Keep that order: each fetch repoints
   `FETCH_HEAD`, and ending on the head is what leaves the form above
   reading the head for every later check. The default branch is not
   that merge base once anything has landed since the branch was cut,
   and a change already merged there reads as text the diff did not add
1. Invoke the `pr-issue-writing` skill to load the five properties
   the PR body is judged against
1. For each URL the PR body cites for a claim, read it through the
   sources below in order until one returns its content, and compare
   that content against the claim. A Fix only when the content
   contradicts the citation. A link that supports no claim, such as an
   attribution footer, takes no read
   - A GitHub URL (github.com, gist.github.com,
     raw.githubusercontent.com): `gh`, which reads a private
     repository with the user's authentication
   - A URL of a product that a connected MCP server reads (Notion,
     Slack, Datadog, Figma, etc.): that server
   - Any URL the sources above leave without its content: WebFetch, or
     the `web-fetch` subagent when WebFetch is not among the tools
     - WebFetch reads without the user's sign-ins, so a correct link to
       a private page answers with a 401, 403, or 404 or a login page,
       which is no evidence that the link is broken
   - A URL WebFetch leaves without usable content, such as an
     authentication error, a 401, 403, or 404, a redirect to a sign-in
     host, a login page, a notice to enable JavaScript, or a 5xx:
     Chrome, through the Claude in Chrome tools loaded with ToolSearch,
     opening the URL in a new tab and reading it with `get_page_text`
     or `read_page`
     - Click, type, or run JavaScript on the page only when the user
       asks, since every action on the page runs as the user's own
       account
   - A permission denial on any source, a domain `WebFetch` is denied
     included, ends the reading of that URL, since reading it through
     the next source would route around the denial
     - A denial whose message names the condition for issuing the call
       again is retried under that condition, since the message itself
       permits it
   - The URL is unverifiable when its reading ends without comparable
     content: the last source it reaches fails, as Chrome does at a
     login page, a CAPTCHA, or a 5xx; ToolSearch finds no Claude in
     Chrome tools; or a permission denial ends it
     - Leave a Chrome login page or CAPTCHA as it is and move on to the
       next URL, since the check runs in the background while the user
       works
1. Walk the five properties one at a time, in the order the
   `pr-issue-writing` skill states them, judging the PR against that
   property's rules and the severity table below
1. Run the density pass described below over the body's list items and
   paragraphs. It is a count, not a judgement, and it does not depend
   on the body's language
1. Invoke the `technical-writing` skill and read the title and every
   paragraph and top-level list item of the body against it, reporting
   each finding under the `Prose` label
   - The five properties judge what the body carries, and this pass
     judges how its sentences and paragraphs are built, so a body can
     pass every property and still be hard to read
   - Walk the whole body. Reading a sample reports a clean pass on a
     body that is defective throughout
   - Every violation of a rule the skill states is a Fix
     - Prose the reviewer works through costs them attention the change
       itself should have had, whether or not they still reach the
       right decision
   - The length of a list item belongs to the density pass, so a
     two-sentence item is reported there and not here
1. Output the result in the format described below, reporting a line
   for each of the five properties and for Prose, including those with
   no finding

## Severity

| Severity | Condition |
| --- | --- |
| Fix | Acting on it is required before the PR is ready: a reviewer acting on the body would be misled about what the change does, would find in the diff a change the body did not prepare them for, would treat a claim the change rests on as settled when the body does not carry what settles it, or would spend attention on how the body is written that the change itself should have had |
| Note | Surfaced for the reader's judgement, and the reader decides whether to act: a blemish that changes nothing for the reviewer, or a finding the checker is not confident about, stated with the reason for the doubt. Carry the finding and that reason alone — a Note that also argues for or against acting on it answers the question it exists to hand over |
| Unverifiable | A check that produced nothing comparable against the claim (the `FETCH_HEAD` and URL steps above). Reported as unverifiable, never Fix |

## Hard-wrap detection (GitHub-posted markdown)

Conformant forbids hard-wrapping in GitHub-posted markdown. Apply this
parser rather than judging line breaks by eye. Each violation it finds
is a Fix.

A "block marker" below means a line starting with any of: `#`, `-`,
`*`, `+`, a digit followed by `.` (e.g. `1.`), `>`, `|`, four spaces
of indent, or a fenced code marker (``` or ~~~).

Violations:

- Two or more consecutive non-empty lines with no blank line between them, where neither line begins with a block marker (this catches paragraph-internal soft breaks while leaving tight lists, headings, and other block constructs alone)
- An indented continuation line directly following a list-item line (`- `, `* `, `+ `, or `N. `) with no blank line between them, where that indented line does not itself begin with `- `, `* `, `+ `, or `N. ` — a blank-line gap before the indent denotes a valid continuation paragraph and is not a violation

Excluded from detection to avoid false positives:

- Inside fenced code blocks (track open / close of paired ``` or ~~~ fences)
- GFM tables in either form: rows whose first and last non-whitespace characters are `|`, or pipeless rows recognized by the `---|---` divider line directly below the header row
- HTML comments (`<!-- ... -->`)
- Blockquotes (lines starting with `> `)

## Density pass

Decidable asks each item to carry one claim at the shortest length that
lands it. Apply the count below rather than judging length by eye. Each
violation it finds is a Fix.

Enumerate every list item in the body, top-level and nested alike, and
count each one. Sampling reports a clean pass on a body full of
violations, which is the failure this section exists to prevent. Start
from the mechanical over-count below and remove the items the exclusions
cover — do not start from the items that catch your eye.

```
grep -nE '^ *[-*+] ' <body file> | grep -cE '[.。!?！？].'
```

A sentence terminator is `.`, `。`, `!`, `?`, `！`, or `？`. A trailing
terminator does not count, so a one-sentence item counts zero.

Violation:

- A list item whose own text carries one or more sentence terminators after ignoring the trailing one — that is, two or more sentences

Excluded from detection:

- A terminator inside inline code, a fenced block, a URL, a version string, a decimal number, or material the item quotes as its evidence
- A `- [x]` or `- [ ]` item, whose extra sentences are the evidence Grounded requires it to carry
- Sub-bullets, which are counted as their own items rather than as part of the parent
- Fenced code blocks, GFM table rows, HTML comments, and blockquotes

Report the enumerated count alongside the findings, so a reader can see
the pass covered the whole body rather than a sample.

The companion rule — a paragraph enumerating three or more parallel
items of the same kind belongs in a list — takes judgement rather than a
count, so weigh it against the severity table instead of reporting it
from this pass.

## Output Format

```
## PR Self-Check Result

### Fix
- [<property or Prose>] <finding>

### Note
- [<property or Prose>] <finding>

### Unverifiable
- [<property>] <item, and why it could not be checked>

### Walk
- Decidable: <one line>
- Grounded: <one line>
- Necessary: <one line>
- Scoped: <one line>
- Conformant: <one line>
- Prose: <one line>

### Verdict
PASS | NEEDS_IMPROVEMENT
```

A Necessary finding names where the line's content already lives.

Write "None." under any of the three finding headings that has no
items, Unverifiable included. The verdict is NEEDS_IMPROVEMENT when any
Fix item is present, PASS otherwise.

## Important Notes

- This check may be re-run after fixes
- Focus on the PR as a communication artifact, not on code correctness (CI covers that)
