# Smart Codex v1 usage

1. Say “我有个想法，帮我判断是否值得做” to enter Idea Gate.
2. After a `PROCEED` decision, approve requirements and design before implementation.
3. Say “继续” in an adopted project window; confirm the concise state recovery.
4. Before delivery, review the evidence record and Review Board result.

Use `scripts\init-project.ps1` only after a read-only project audit and confirmation. Use `scripts\check.ps1` before claiming the project state is valid.

## V1 pilots

### Pilot A: idea decision

Use a real idea and request an Idea Gate. Pass when the decision record contains evidence, alternatives, assumptions, re-review conditions, and one explicit outcome: `STOP`, `VALIDATE_FIRST`, or `PROCEED`.

### Pilot B: resumed small project change

Adopt a low-risk real project only after a read-only audit and confirmation. Approve a compact contract, interrupt work, then say “继续”. Pass when recovery identifies the correct project, state, contract, Git evidence, blocker, and next work unit before execution resumes.
