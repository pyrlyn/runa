---
title: Remaining work
tags:
  - runa
  - reference
---

# Remaining work

As of 2026-12-31 all phases of [PLAN.md](../PLAN.md) are implemented, and runa works when built from
source (see [[Status]]). There is no release yet. What is left is the release itself, the parts the
plan marks "later", and checks that need hardware or models nobody has run.

## P1: blocks the next release or keeps main red

- [ ] **Make a release possible and publish the first one.** Users can install runa without building
  it. The script and the docs describe `bump.yml` and `release.yml`, but neither workflow exists and
  the shared ones they called are gone. Done when a release workflow is in the repository and
  `scripts/release.sh` starts it; a tagged release has signed archives for every enabled target; the
  install script and the Homebrew formula install a working `runa`; `runa --version` matches the
  tag. Depends on: a macOS runner and signing credentials. Source: [[Build]],
  [PLAN.md, phase 10](../PLAN.md).
- [ ] **Get the macOS checks to run again.** The newest commits on `main` are not verified on macOS,
  because `macos-15 (macosArm64)` never gets a runner and is cancelled. Done when the check run
  finishes green on the head of `main`, macOS included. Depends on: an available macOS runner.
  Source: [run 52732041019](https://github.com/pyrlyn/runa/actions/runs/52732041019).

## P2: planned scope

- [ ] **Finish the "later" part of hardware support (phase 9).** Faster answers and GPU use beyond
  Metal. Done when `--draft-model` turns on speculative decoding; `--reasoning` controls exist and
  the reasoning is kept apart from the answer; CUDA and Vulkan builds are separate release variants;
  `runa runtime ls` lists what the binary was built with. Depends on: the first release for the
  variants; a decision on GPU backends for 1.0. Source: [PLAN.md, phase 9 step 3](../PLAN.md).
- [ ] **Support Windows, or drop it.** `mingwX64` only compiles, behind `-Pruna.mingw=true`. Done
  when it is decided whether 1.0 needs Windows; if yes, llama.cpp builds for it, a CI job runs its
  tests and a release archive exists. Depends on: the decision (question 2 of the plan). Source:
  [PLAN.md, phase 11 and section 13](../PLAN.md).
- [ ] **Decode requests to one model together.** Requests to one loaded model run one after another;
  `--parallel` only bounds how many wait. Done when several requests to one instance are decoded in
  one batch; a test shows that answers are the same as one by one; [[Overview]] no longer lists the
  limit. Source: [[Overview]], [PLAN.md, phase 6](../PLAN.md).
- [ ] **Run the checks the plan still owes.** Some claims rest on faked data or a busy machine. Done
  when speed against llama.cpp is measured on an idle machine; a real embedding model and a
  reasoning model have been run; the hardware survey has been tried on Linux with an NVIDIA and an
  AMD card; start-up time is measured on Linux x64. Depends on: an idle machine and Linux machines
  with GPUs. Source: [PLAN.md, phases 4, 6, 9 and 11](../PLAN.md).

## P3: polish

- [ ] **Recall earlier input in the chat.** `runa chat` has no history on the arrow keys. Done when
  the arrow keys bring back earlier lines; multi-line input still works. Source: [[Overview]].
- [ ] **Bring PLAN.md up to date.** Section 13 still says that CI runs only on Linux and that
  packaging must settle the Linux libraries. Done when both risks are removed or rewritten; the five
  open questions are answered or marked as after 1.0. Depends on: answers of the maintainers.
  Source: [PLAN.md, section 13](../PLAN.md).

## In progress

- [#188](https://github.com/pyrlyn/runa/issues/188): SonarCloud workflow and settings.

## Open on paper, done in the code

- [#165](https://github.com/pyrlyn/runa/issues/165) and
  [#166](https://github.com/pyrlyn/runa/issues/166): split models with impossible part numbers, and
  upper-case `.GGUF` names. Both are handled since
  [#179](https://github.com/pyrlyn/runa/issues/179); the issues only need a check and closing.
