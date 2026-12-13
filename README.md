# From optical interference to a Bell violation in Lean 4

Two independent sources each prepare a spin entangled with the early or late emission time of a photon. At a balanced beam splitter, one early detection and one late detection in different outputs announce success. This central record is the **herald**. With the specified phases and indistinguishable alternatives, Lean derives the conditional spin singlet, a herald probability of **1/4**, and **CHSH = 5/2** for four fixed setting pairs.

The calculation starts with the local preparations, splitter signs and measurement effects. The Bell probabilities are outputs. No single finite mixture of deterministic local answers with nonnegative integer weights and positive total mass reproduces all 16 probabilities.

**Lean 4.28.0 · v0.9.0 · 179 audited declarations**<br>
[Build and audit](#build-and-audit) · [Optical proofs](docs/preparation.md) · [Manuscript concordance](docs/manuscript-concordance.md) · [Scope and dependencies](ENTANGLEMENT_BOUNDARY_COMPATIBILITY_STATUS.md)

## What fixes the state and the rate?

1. **Two alternatives in one record.** In [`Preparation.spin_branches`](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L77) the early–late and late–early alternatives contribute with opposite signs. Reversing the output order reverses the entire spin vector. Each order contributes probability 2/16. Their density matrices add to give the same [normalized singlet](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L122).
2. **Three zero probabilities.** Test the same device on early–early, late–late and the coherent product `++`, with each `+` the equal superposition of early and late. [`HeraldEffect.nulls_iff`](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L130) forces every accepted row to have the form `(0, z, −z, 0)`. Given positive herald weight, [`calibrated_density`](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L250) fixes the conditional singlet for every represented device.
3. **One more probability.** Accepting just one port order [halves the rate](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L240) to 1/8 and leaves the normalized state unchanged. The fourth reading, success probability 1/2 on early–late, [fixes the absolute effect](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L199) and the ideal rate of 1/4.

**Why coherence matters.** An unobserved record that perfectly identifies the emitter preserves all four optical basis rates and perfect opposition along Z. It removes the interference term. Equal signs along X then occur with probability 1/2 instead of zero, and the optical `++` probe succeeds with probability 1/4 instead of zero. See [`marker_control`](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L175) and [`plus_probe`](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L195).

## The signed table

Alice measures X or Y. Bob measures along (−5, −5, √14)/8 or (−5, 5, √14)/8. [`HeraldBell.conditioned_cells`](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldBell.lean#L65) evaluates the local effects on the heralded state. Divide each displayed weight by 32.

| Settings | ++ | +− | −+ | −− | Correlator × 32 |
|:--|--:|--:|--:|--:|--:|
| 00 | 13 | 3 | 3 | 13 | 20 |
| 01 | 13 | 3 | 3 | 13 | 20 |
| 10 | 13 | 3 | 3 | 13 | 20 |
| 11 | 3 | 13 | 13 | 3 | −20 |

[`raw_chsh`](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldBell.lean#L91) keeps the positive herald mass explicit. After normalization the signed sum is (20 + 20 + 20 − (−20))/32 = 5/2. A common list of local assignments has absolute score at most 2 after normalization. [`no_local_list`](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldBell.lean#L102) excludes an exact fit for any positive total mass in that model. [`Mixture.distance_lower`](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Mixture.lean#L108) and [`Mixture.attained`](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Mixture.lean#L135) also give a sharp integer error bound, equivalent to a minimum mean total variation distance of 1/16 across the four settings.

## What no-signaling means here

- **Local signs.** Sum over the other outcome. Each marginal is 16/32 for either remote setting. The [Alice](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L167) and [Bob](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L197) proofs use the same-sign and opposite-sign weights. The same central selection rule applies at every setting pair.
- **The full receiver transcript in the paper.** Section 5 and Appendix L.2 state the apparatus conditions and prove the quantum result. Keep the preparation and Bob’s isolated local instrument fixed. Alice can choose any local trace-preserving operation. With no communication, further cross-wing coupling or filtering on Alice’s or joint records, the law of Bob’s entire local transcript stays fixed, including failures. No decoder can distinguish Alice’s choice from that record.
- **The finite result in Lean.** [`BellRepair.LocalProtocol.normalized_score_eq`](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L437) proves the corresponding invariance for a classical record of positive initial mass. Every branch retains the remote history and the outgoing weights have the same positive total at every local input. [Selective filtering](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L451) can change a conditional frequency from 1/2 to 1.

The [`VectorBornNoSignalingEndpoint`](MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L693) declaration packages wider conclusions through two [explicit bridges](docs/manuscript-concordance.md#the-conditional-interpretation). They specify which implications the code takes as inputs. The quantum transcript proof is in the paper. Establishing that a particular experiment meets its conditions is an empirical question outside this Lean project.

## Build and audit

Install Lean through [Elan](https://github.com/leanprover/elan). The [pin](lean-toolchain) selects Lean 4.28.0. The project uses the standard library and needs no experimental data. From the repository root run

```sh
lake build
lake env lean Main.lean
lake env lean Checks/Axiom/QuantumEntanglementBoundaryCompatibilityAxiomCheck.lean
```

Run the automated comparison with PowerShell 7

```powershell
pwsh -NoProfile -File scripts/check-entanglement-boundary-compatibility-audit.ps1
```

Or with Windows PowerShell 5.1

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check-entanglement-boundary-compatibility-audit.ps1
```

The [audit script](scripts/check-entanglement-boundary-compatibility-audit.ps1) checks the compiler, scans Lean sources, builds the library and compares each printed dependency report with the [ledger](Checks/Axiom/expected-axioms.txt). Success ends with `179 unique reports match the ledger.` Of these, 52 report no axioms, 93 use only `propext`, one uses only `Quot.sound` and 33 use both. Explicit hypotheses remain part of each statement.

## Manuscript and scope

Amos Jay Maley, *What Explains “Spooky Action at a Distance”?*<br>
*Bell-Nonlocal Quantum Entanglement as Boundary-Level Compatibility* · 13 December 2026 · 136 pages

[Appendix F](docs/manuscript-concordance.md) accounts for 137 declarations. The [42 additional theorems](docs/preparation.md#declaration-register) address Proposition 1.1, the finite implications of Theorem 1.2 and the signed comparison in §§2 and 10.2. The optical proofs use finite lists of complex amplitudes with integer components after a common rescaling. General complex instruments, arbitrary axes, adaptive probe minima and stability bounds remain manuscript results. The code does not validate Delft hardware, event registration or measured data.

The December manuscript is separate. The [July paper bundle](https://github.com/somamaley-ux/quantum-entanglement-boundary-compatibility/tree/v0.8.3/paper/quantum_entanglement_boundary_compatibility) is a historical reference. See the [edition and checksum note](ENTANGLEMENT_BOUNDARY_COMPATIBILITY_STATUS.md#historical-paper) and [release history](RELEASE_NOTES.md).
