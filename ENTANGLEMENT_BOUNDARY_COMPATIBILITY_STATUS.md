# Formal scope and edition

**What Explains “Spooky Action at a Distance”?**<br>
*Bell-Nonlocal Quantum Entanglement as Boundary-Level Compatibility*<br>
Amos Jay Maley · 13 December 2026 · 136 pages

The reference edition contains Proposition 1.1 and Theorem 1.2 on pp. 4–7. Its reference PDF inside the source package has SHA-256 `d431421edfe3be9d9eb3316545c527f2b1d836a5496c270cd16c4a8853d42085`. The [concordance](docs/manuscript-concordance.md) uses its printed pagination. This edition is separate from the repository.

## What the proofs establish

| Question | Direct result | Inputs and limits |
|---|---|---|
| What prepares the singlet? | [`Preparation`](docs/preparation.md#proposition-11-and-the-emitter-record) computes the opposite spin amplitudes and the total herald probability 1/4. | Equal coherent local amplitudes, matched phases, balanced splitter signs and resolved output patterns. An orthogonal emitter record keeps the Z statistics and changes the X statistics. |
| Which optical readings fix it? | [`HeraldEffect`](docs/preparation.md#theorem-12-on-a-finite-amplitude-representation) proves the transpose identity. Three nulls and positive trace force the normalized singlet. A fourth reading fixes the absolute effect. | One device throughout, finite lists of Gaussian integers at common scale, optical output discarded. An explicit complete alternative halves the rate. |
| Can one list of local answers fit all settings? | [`HeraldBell`](docs/preparation.md#signed-settings-and-the-bell-score) derives the 16 cells, CHSH 5/2 and exact exclusion. [`Mixture`](docs/manuscript-concordance.md#one-source-for-all-four-contexts) gives the sharp error bound. | The fixed axes and local measurement effects. A common list of deterministic assignments with nonnegative integer weights and positive total mass. |
| Which laws stay invariant? | [Checks 72–73](docs/manuscript-concordance.md#marginal-identities-and-the-geometry-interface) prove both marginal invariances. [Checks 101–105](docs/manuscript-concordance.md#complete-local-processing) distinguish complete local processing from conditioning. | Fixed herald selection for the sign table. The separate classical protocol retains every local branch and the named remote record, with a common positive total at each step. |
| What can an untimed receiver recover? | [`Admission`](docs/manuscript-concordance.md#the-joint-receipt) characterizes the protected replies. [`Cut`](docs/manuscript-concordance.md#the-delayed-joint-test) identifies the additional function needed for future two-route tests. | The issued keys, command system and allowed continuations are inputs. Identifying actual detector tokens requires independent registration. |

## Dependencies under Lean 4.28.0

The [build and audit instructions](README.md#build-and-audit) apply to both the checkout and the Lean-only release archive. Each named item occurs once in the [audit](Checks/Axiom/QuantumEntanglementBoundaryCompatibilityAxiomCheck.lean). Columns count mutually exclusive dependency sets. The last column is the sum across each row. The [expected output](Checks/Axiom/expected-axioms.txt) records each exact report with two-item lists on one line.

| Checks | Module group | None | `propext` only | `Quot.sound` only | Both | Total |
|---|---|---:|---:|---:|---:|---:|
| 1–91 | Original Bell core | 42 | 49 | 0 | 0 | 91 |
| 92–110 | BellRepair | 5 | 5 | 1 | 8 | 19 |
| 111–121 | Admission | 0 | 11 | 0 | 0 | 11 |
| 122–128 | Mixture | 0 | 2 | 0 | 5 | 7 |
| 129–137 | Cut | 0 | 9 | 0 | 0 | 9 |
| **1–137** | **Paper, Appendix F** | **47** | **76** | **1** | **13** | **137** |
| 138–153 | Preparation | 4 | 12 | 0 | 0 | 16 |
| 154–171 | HeraldEffect | 0 | 3 | 0 | 15 | 18 |
| 172–179 | HeraldBell | 1 | 2 | 0 | 5 | 8 |
| **1–179** | **Repository** | **52** | **93** | **1** | **33** | **179** |

The Appendix F register contains 133 theorems and four definitions. Checks 87–89 are proof-valued. Check 93, `BellRepair.Practice.stepOnClasses`, defines an operation on transcript classes. The repository adds 42 named theorems. Dependency lists contain only the two indicated standard Lean principles where used. No new axioms or compiled decision shortcuts are required. The audit compares the named reports and scans the source. It does not enumerate every helper in the environment.

## How the projects fit together

The baseline is [v0.8.3](https://github.com/somamaley-ux/quantum-entanglement-boundary-compatibility/commit/b7eab250131f07320059b413b70294345c436b69). Before integration the 13 Lean sources and four ancillary files in `formal-july` agreed byte for byte with the corresponding files at this commit and the archived v0.8.0 blob list. The paper's 19 Lean files consist of those 13, four in `formal` and two in `cert`. Two of the four files under `formal` contain queries. The package builds temporary projects and runs five check groups.

The integrated project has 20 Lean files and one default Lake target. Its umbrella import and central check file extend the earlier ones. The nine original paper implementation modules and the two top-level Lean files are unchanged. BellRepair and Admission come from `formal`. Mixture and Cut come from `cert`. Cut imports Admission at its integrated module path. The two inline query groups and the two companion check files are consolidated in the central checker. The declarations retain their original namespaces. The three new modules use the existing Bell namespace. No import changes are needed for clients of `MaleyLean`.

## How the paper and code divide the argument

Section 5 and Appendix L.2 prove invariance of the **complete receiver transcript** under a local trace-preserving operation on the other wing. The paper specifies the fixed preparation, isolated receiver and absence of communication, cross-wing interaction or remote-conditioned filtering. The [finite classical proof in Lean](docs/manuscript-concordance.md#complete-local-processing) covers the corresponding record model. Its scope limits what the code checks. The laboratory conditions themselves require experimental evidence.

- [The preparation results](docs/preparation.md) assume the specified coherent local source, signed axes, optical alternatives and measurement effects. The finite proof does not identify a laboratory instrument. It neither estimates the actual Delft fidelity nor verifies the acquisition or timing of any trial.
- The original `vectorBorn_flagship_spine` establishes finite arithmetic. The aggregate envelope compares CHSH values. `Mixture.no_exact_fit` separately quantifies over a single list with natural masses for all contexts. The transition to arbitrary real mixtures uses the manuscript's convexity argument.
- The endpoint in `reasonableDeepestFiniteEntanglement_spine` is conditional on the supplied bridges. `VectorBornDynamicsReadyFromBridge` returns `FiniteOperationalDynamicsReady M`. It does not prove the extra `M.table = concreteCHSHTable` field of `VectorBornDynamicsReady`. In `VectorBornNoSignalingEndpoint`, `VectorBornOperationalBridge` supplies the operational premises and `OperationalDynamicsBridge` supplies the implications to all seven endpoint fields. A physical application must justify these inputs and any identification of the model table.
- Full causal interpretations, the general quantum and operator results, complete physical signal tests, the Delft trial replay, extraction of markers from the published Geneva figure, and finite enumerations external to Lean retain the scopes given in the paper. See the [concordance](docs/manuscript-concordance.md) for the actual receiving and continuation theorems.

## Historical paper

The July [v0.8.3 release](https://github.com/somamaley-ux/quantum-entanglement-boundary-compatibility/releases/tag/v0.8.3) includes the v0.19.0 manuscript. All 19 files in the original release ZIP match the [archived directory](https://github.com/somamaley-ux/quantum-entanglement-boundary-compatibility/tree/v0.8.3/paper/quantum_entanglement_boundary_compatibility) byte for byte. The historical checksum list has one discrepancy among 18 entries.

| July `main.pdf` (67 pages) | SHA-256 |
|---|---|
| PDF in both the tag and release ZIP | `d000fa50be21609ff7874476fa3cdee0cf7fd80fa7016be1d1e56ca24c5a2386` |
| Digest printed in the July checksum list | `1464d4903ce951cd98b51615192b645e3a31c71aae6a5b5ddda51bfaffb06ff6` |

The historical files remain unchanged. The Lean build and dependency checks read neither the paper nor its checksums.
