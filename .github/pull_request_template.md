## Summary

<!-- What changed and why (one or two sentences). -->

## Verification

<!-- List exact commands run and their results. Do not claim checks you did not run. -->

```text
- make verify:
- ...
```

## Risk / rollback

<!-- Behavior changes, deployment/migration risk, or how to roll back. Write "none" if not applicable. -->

## Checklist

- [ ] Branch name and PR title follow the commit conventions
- [ ] Relevant tests added or updated (bug fix includes regression test)
- [ ] `make verify` passes (or failures are explained above)
- [ ] No decrypted `.env` files, `.env.prod`, or `secrets/**` included (`.env.example` and encrypted dev `.sops.enc/.env.enc` are allowed)
- [ ] Docs/`AGENTS.md` updated if commands or layout changed
- [ ] Security review done if touching auth, SQL, uploads, or user input
- [ ] This change was AI-assisted? (optional, for review context)
