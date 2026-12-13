# Manuscript concordance

**What Explains “Spooky Action at a Distance”?**<br>
*Bell-Nonlocal Quantum Entanglement as Boundary-Level Compatibility*<br>
Amos Jay Maley · 13 December 2026 · 136 pages

Page references follow the printed pagination of the reference PDF in the separate December source package. Its SHA-256 is `d431421edfe3be9d9eb3316545c527f2b1d836a5496c270cd16c4a8853d42085`. The keys in parentheses identify statements in the manuscript source.

## Finding a result

| Question | Manuscript | Lean checks |
|---|---|---|
| Which source yields the singlet, and which optical tests fix it? | Proposition 1.1 and Theorem 1.2, pp. 4–7 | [138–179, added in v0.9.0](preparation.md#declaration-register) |
| Which probabilities give the signed Bell violation? | Proposition 2.4, p. 9, and §10.2, pp. 65–67 | [31–86 and 90](#the-signed-bell-table) |
| How close can a common distribution over local answers come? | §10.2, p. 66, and Appendix L.4, pp. 108–109 | [122–128](#one-source-for-all-four-contexts) |
| What does a complete local operation preserve? | §5, pp. 15–17, and Appendix L.2, pp. 105–106 | [101–105](#complete-local-processing) |
| When can histories be merged or an extra step admitted? | Theorems 8.21 and 11.3, pp. 50–51 and 72–74, Appendices I–J, pp. 92–97 | [92–100 and 106–110](#licensed-tests-and-reachability) |
| Which records suffice for receipt and for a later clock test? | Appendix N, pp. 117–121 | [111–121](#the-joint-receipt) and [129–137](#the-delayed-joint-test) |
| Where does the operational interpretation enter? | §10.2, pp. 66–67, Theorem 11.3, pp. 72–74, and Theorem 12.2, p. 77 | [1–30 and 87–89, 91](#the-conditional-interpretation) |

A **direct proof** establishes the indicated statement on the types and operations in the linked source. A **conditional interpretation** applies implications supplied as data. A **manuscript link** identifies the mathematical argument or intended application, which can have additional hypotheses and conclusions. In particular, a Lean predicate named after a physical property can be a field of type `Prop`. Its name supplies no experimental warrant.

## Reading the audit

Appendix F, “Lean 4 mechanization ledger” (`app:leanledger`, pp. 87–88), counts 137 distinct declarations. The numbers below follow the line order of the companion’s `cert/axioms.txt`. They identify checks, independently of the order of imports or the manuscript’s theorem numbering. Each linked declaration includes its source line. Checks 1–91 omit the common prefix `MaleyLean.Papers.QuantumEntanglementBoundaryCompatibility.`, retaining `Surface.` where present. Checks 92–137 show their full names.

| Companion group | Checks | None | `propext` only | `Quot.sound` only | Both | Total |
|---|---:|---:|---:|---:|---:|---:|
| Bell v0.8.0 | 1–91 | 42 | 49 | 0 | 0 | 91 |
| Continuation | 92–110 | 5 | 5 | 1 | 8 | 19 |
| Protected receipt | 111–121 | 0 | 11 | 0 | 0 | 11 |
| Mixture | 122–128 | 0 | 2 | 0 | 5 | 7 |
| Cut | 129–137 | 0 | 9 | 0 | 0 | 9 |
| **Total** | | **47** | **76** | **1** | **13** | **137** |

The five rows agree with the companion output under Lean 4.28.0. The original Bell declarations retain their v0.8.0 namespaces. The separate companion modules `formal/BellRepair.lean`, `formal/Admission.lean`, `cert/Mixture.lean` and `cert/Cut.lean` appear here under the same four filenames. The repository collects the axiom queries in one file. In the register, **P** means `propext`, **Q** means `Quot.sound`, **P + Q** means both and **—** means an empty list. These are transitive axiom dependencies reported by `#print axioms`. Explicit inputs and structure fields remain hypotheses even when the list is empty. Four checks (87–89 and 93) are `def` declarations. The other 133 are declared with `theorem` and include projections and restatements.

The [repository audit](../scripts/check-entanglement-boundary-compatibility-audit.ps1) uses the [axiom check file](../Checks/Axiom/QuantumEntanglementBoundaryCompatibilityAxiomCheck.lean). To inspect the declarations from the repository root, use

```sh
lake build MaleyLean
lake env lean Checks/Axiom/QuantumEntanglementBoundaryCompatibilityAxiomCheck.lean
```

The [complete ledger](../Checks/Axiom/expected-axioms.txt) gives all 179 reports. The first 137 match the manuscript companion in name, order and dependencies. The [preparation work](preparation.md) for Proposition 1.1 (`prop:spin-source`, p. 4) and Theorem 1.2 (`thm:herald-tests`, p. 6) is separate from this ledger. The distinct measurement companion cited on p. 88 is also outside these 137 checks.

## The signed Bell table

**Direct proofs.** Proposition 2.4 (`prop:finitebelllocal`, p. 9) and Propositions 10.2–10.3 (`prop:structuralfinitenosig`, `prop:finitechshseparation`, p. 65) use context order 00, 01, 10, 11. In outcome order ++, +−, −+, −−, the first three contexts have weights (13, 3, 3, 13) and the last has (3, 13, 13, 3). Each sums to 32. Each single-outcome marginal has numerator 16. The signed correlator numerators are 20, 20, 20, −20. Subtracting the last gives 80, hence CHSH = 5/2.

### Concrete probabilities and deterministic answers

Checks 31–36 evaluate the specified cells. Checks 37–39 use one four-sign assignment across the settings. Its raw CHSH value is ±2, hence its scaled value is ±64. The conclusion at 39, [`ConcreteCHSHExceedsBellLocalEnvelope`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellLocalBound.lean#L67), bundles these extrema and the gap 16. Check 45 reuses that result. The mixture argument requires an additional step.

| Check | Declaration | Axioms |
|---:|---|---|
| 31 | [`concreteCHSH_normalized32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/ConcreteCHSHDerivation.lean#L72) | P |
| 32 | [`concreteCHSH_alice_no_signaling32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/ConcreteCHSHDerivation.lean#L89) | P |
| 33 | [`concreteCHSH_bob_no_signaling32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/ConcreteCHSHDerivation.lean#L97) | P |
| 34 | [`concreteCHSH_value32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/ConcreteCHSHDerivation.lean#L116) | P |
| 35 | [`concreteCHSH_exceeds_classical_bound_by_gap32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/ConcreteCHSHDerivation.lean#L120) | P |
| 36 | [`concreteCHSH_derived_facts`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/ConcreteCHSHDerivation.lean#L133) | P |
| 37 | [`deterministicCHSHRaw_is_plus_or_minus_two`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellLocalBound.lean#L40) | — |
| 38 | [`deterministicBellLocalBound32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellLocalBound.lean#L48) | — |
| 39 | [`concreteCHSH_exceeds_bell_local_envelope`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellLocalBound.lean#L72) | P |

### From vectors to the cells

Checks 40–45 evaluate the scaled singlet formula, 46–52 compare its axis profile and 53–62 calculate from integer plane vectors. The squared norms are 1 and 50. The correlation numerator is −4 times the dot product. The [additional optical proofs](preparation.md#signed-settings-and-the-bell-score) evaluate the three-dimensional axes on p. 66 using the supplied projective spin effects. The general angular law remains a manuscript result.

| Check | Declaration | Axioms |
|---:|---|---|
| 40 | [`singletBornWeight_matches_concreteCHSHWeight32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/SingletBornDerivation.lean#L68) | P |
| 41 | [`singletBorn_table_normalized32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/SingletBornDerivation.lean#L75) | P |
| 42 | [`singletBorn_alice_no_signaling32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/SingletBornDerivation.lean#L97) | P |
| 43 | [`singletBorn_bob_no_signaling32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/SingletBornDerivation.lean#L107) | P |
| 44 | [`singletBorn_derives_concreteCHSH_table`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/SingletBornDerivation.lean#L139) | P |
| 45 | [`singletBorn_derives_bell_local_gap`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/SingletBornDerivation.lean#L149) | P |
| 46 | [`finite_axis_singlet_correlation_matches_profile`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteGeometryProfile.lean#L33) | P |
| 47 | [`axisBornWeight_matches_singletBornWeight32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteGeometryProfile.lean#L47) | P |
| 48 | [`axisBornWeight_matches_concreteCHSHWeight32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteGeometryProfile.lean#L54) | P |
| 49 | [`axisBorn_table_normalized32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteGeometryProfile.lean#L62) | P |
| 50 | [`axisBorn_alice_no_signaling32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteGeometryProfile.lean#L70) | P |
| 51 | [`axisBorn_bob_no_signaling32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteGeometryProfile.lean#L79) | P |
| 52 | [`finiteAxisGeometry_derives_singletBorn_profile`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteGeometryProfile.lean#L101) | P |
| 53 | [`aliceAxisVector_normSq`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteVectorGeometry.lean#L28) | — |
| 54 | [`bobAxisVector_normSq`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteVectorGeometry.lean#L33) | — |
| 55 | [`finiteVector_scaledInnerProduct_matches_axisProfile`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteVectorGeometry.lean#L38) | P |
| 56 | [`finiteVector_singletCorrelation_matches_axisCorrelation`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteVectorGeometry.lean#L51) | P |
| 57 | [`vectorBornWeight_matches_axisBornWeight32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteVectorGeometry.lean#L65) | P |
| 58 | [`vectorBornWeight_matches_concreteCHSHWeight32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteVectorGeometry.lean#L72) | P |
| 59 | [`vectorBorn_table_normalized32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteVectorGeometry.lean#L80) | P |
| 60 | [`vectorBorn_alice_no_signaling32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteVectorGeometry.lean#L88) | P |
| 61 | [`vectorBorn_bob_no_signaling32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteVectorGeometry.lean#L97) | P |
| 62 | [`finiteVectorGeometry_derives_axisBorn_profile`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/FiniteVectorGeometry.lean#L122) | P |

### Marginal identities and the geometry interface

Checks 63–64 evaluate the signed sums on the two integer tables. Checks 65–67 use correlation numerator ±20. Checks 68–71 express the sums for arbitrary integer same-sign and opposite-sign weights. Their sum identities alone impose neither positivity nor normalization to 32. Checks 72–73 prove the two remote-setting invariances. In 74 the interface supplies agreement of the scaled products with the chosen axis profile. Check 75 specializes to the concrete vectors.

| Check | Declaration | Axioms |
|---:|---|---|
| 63 | [`concreteTableCHSH_value32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L41) | P |
| 64 | [`vectorTableCHSH_value32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L50) | P |
| 65 | [`structuralBorn_two_outcome_normalized32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L62) | P |
| 66 | [`structuralBorn_alice_uniform_marginal32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L73) | P |
| 67 | [`structuralBorn_bob_uniform_marginal32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L87) | P |
| 68 | [`sameOpposite_alice_marginal`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L110) | P |
| 69 | [`sameOpposite_bob_marginal`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L120) | P |
| 70 | [`sameOpposite_two_outcome_normalized`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L130) | P |
| 71 | [`structuralBorn_is_sameOpposite32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L145) | P |
| 72 | [`vectorBorn_no_signaling_from_structural_symmetry32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L167) | P |
| 73 | [`vectorBorn_bob_no_signaling_from_structural_symmetry32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L197) | P |
| 74 | [`interfaceSingletCorrelation_matches_axes32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L267) | P |
| 75 | [`concreteInterfaceBornWeight_matches_vectorBorn32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L275) | P |

### The finite envelope

Checks 76–79 relate deterministic tables to all sixteen assignment indices. For plus mass `k` out of 32 the local numerator is `4k − 64`. Checks 80–83 use models that already supply the extremal mass split. In particular, [`GeneralLocalHiddenVariableModel`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L523) carries a mass profile with its denominator equality. Membership in the general envelope uses that witness. Checks 84–86 exclude 80 in the denominator-32 model. Check 90 bundles this finite exclusion, the score, normalization and both marginal invariances. The bundle [`VectorBornFlagshipSpine`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L702) requires no operational bridge.

| Check | Declaration | Axioms |
|---:|---|---|
| 76 | [`deterministicLocalTableCHSH_matches_assignment32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L443) | — |
| 77 | [`deterministicAssignmentIndex_raw_classified`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L451) | — |
| 78 | [`deterministicAssignmentIndex_table_extreme32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L457) | — |
| 79 | [`deterministicAssignmentIndex_table_in_convex_envelope32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L465) | — |
| 80 | [`localHiddenVariableCHSH_in_convex_envelope32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L501) | — |
| 81 | [`generalLocalHiddenVariableCHSH_in_general_envelope`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L538) | — |
| 82 | [`denominator32Mass_general_value_matches`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L552) | — |
| 83 | [`denominator32Envelope_embeds_general`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L559) | — |
| 84 | [`convexLocalEnvelope_excludes_concreteCHSH80`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L573) | P |
| 85 | [`vectorCHSH_exceeds_convex_local_envelope32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L580) | P |
| 86 | [`vectorBorn_not_denominator32_local_hidden_variable32`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L586) | P |
| 90 | [`vectorBorn_flagship_spine`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L722) | P |

**Manuscript links.** Theorem 2.3 (`thm:belllocalinadmissible`, p. 8), Theorem 9.12 and Corollary 9.13 (`thm:localstandingfactorization`, `cor:localstandingexcluded`, pp. 54–55) address Bell-locality and a common global probability distribution. Every context cell of the displayed witness is positive. The obstruction concerns joint weights. The real convexity step in Proposition 10.1 (`prop:chshstanding`, p. 64) and the passage from separable states with local POVMs to Bell-locality in Theorem 11.2 (`thm:separablebelllocal`, p. 72) have manuscript proofs. Corollary 11.6 (`cor:quantumentanglement`, p. 75) requires the stated quantum realization.

## One source for all four contexts

**Direct proofs.** In §10.2, “General finite-denominator interface” (p. 66), and Appendix L.4 (pp. 108–109), a mixture uses one common list of deterministic assignments with natural masses. Entries may repeat or have zero mass. Checks 122–125 sum these masses separately in each cell and derive the score bound from the assignments. With total mass `M`, cell masses `N` and target numerators `w`, the bounds are

- `−2M ≤ score ≤ 2M`,
- `errorSum = Σ |Mw − 32N| ≥ 16M` over all sixteen cells.

Check 127 requires `M > 0` for impossibility of an exact fit. Check 128 evaluates eight unit masses, with total 8, score 16 and error sum 128. For positive mass, division by `256M` gives the uniform mean of the four total variation distances. This yields the sharp minimum 1/16. The division, clearing of rational denominators and extension to arbitrary real mixing weights are mathematical steps in the paper. The Lean statements use integers throughout these bounds.

| Check | Declaration | Axioms |
|---:|---|---|
| 122 | [`Mixture.nonnegative`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Mixture.lean#L32) | P |
| 123 | [`Mixture.normalized`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Mixture.lean#L45) | P + Q |
| 124 | [`Mixture.score_cons`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Mixture.lean#L63) | P + Q |
| 125 | [`Mixture.signed_bounds`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Mixture.lean#L68) | P + Q |
| 126 | [`Mixture.distance_lower`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Mixture.lean#L108) | P + Q |
| 127 | [`Mixture.no_exact_fit`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Mixture.lean#L121) | P + Q |
| 128 | [`Mixture.attained`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Mixture.lean#L135) | P |

## Complete local processing

**Quantum result in the manuscript.** Section 5 and Appendix L.2 (pp. 15–17 and 105–106) give the conditions and the proof. For a fixed bipartite preparation, let Alice choose a local trace-preserving channel Φ. Each complete transcript v of Bob’s fixed isolated apparatus has an effect Bᵥ on his input. This description includes Bob’s local failures. It excludes communication, further interaction across the wings and selection using a remote or shared record. Since Φ is trace-preserving, its adjoint fixes the identity. Pulling back I ⊗ Bᵥ through Alice’s operation therefore gives I ⊗ Bᵥ for every v. The entire receiver law stays the same. An X pulse on Alice can still reverse a later joint Z correlation. The receiver law and the joint test answer different questions.

**Finite classical case in Lean.** Definition 5.1 (`def:nshierarchy`, p. 15) separates marginal invariance, communication in a specified receiver record and protection of standing. Theorem 5.3 (`thm:ns1ns2`, pp. 15–16) requires the law of the record in the claim. In the linked model every local branch keeps the remote history, and the branch weights sum to the same positive denominator at every local input. A complete protocol multiplies every natural-valued remote score and the total mass by a common positive factor.

Check 104, `BellRepair.LocalProtocol.normalized_score_eq`, proves a cross-product equality. Interpreting it as equality of normalized scores requires positive input mass. Check 105 gives numerator and mass pairs (1, 2) and (1, 1) before and after filtering a shared bit. The example isolates the distinction between conditioning and an unchanged marginal. Corollary 5.6 (`cor:one-source`, pp. 16–17) additionally uses a calibrated quantum source and an isolated receiver. The finite calculation leaves the general channel proof to Appendix L.2 and does not test the Delft apparatus. Theorems 5.4 and 8.20 (`thm:compatnosig`, `thm:primitivenotransfer`, pp. 16 and 49–50) address preservation of original standing under licensed operations.

| Check | Declaration | Axioms |
|---:|---|---|
| 101 | [`BellRepair.complete_named_local_step`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L387) | P + Q |
| 102 | [`BellRepair.LocalProtocol.factor_pos`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L414) | P |
| 103 | [`BellRepair.LocalProtocol.preserves_named_remote_record`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L425) | P + Q |
| 104 | [`BellRepair.LocalProtocol.normalized_score_eq`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L437) | P + Q |
| 105 | [`BellRepair.conditioning_changes_remote_subensemble`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L451) | — |

## Licensed tests and reachability

### Which distinctions survive a quotient?

**Direct proofs on a specified test family.** Theorem 6.4 (`thm:admission-erasure`, pp. 20–21), Theorem 8.7 (`thm:semanticfactorization`, pp. 43–44), Theorem 11.3(iv, vi) (`thm:bellwitnessdet`, pp. 72–74) and Appendix I (`sec:field-replay`, pp. 92–94) distinguish mathematical factorization from an executable reader.

Checks 92–94 require the single attempt and every licensed suffix prefixed by the same action. The operation on transcript classes returns either a terminal failure or an emission with a successor class. A refusal that allows further queries must be represented by the latter form. Checks 95–96 give the map from finer classes to coarser ones and its injectivity criterion. Check 97 tests a partial function by constancy of availability and equality of successful outputs on each fibre. The input can itself be a pair. Distinct recorded failures need distinct observable values. Check 106 separates two states by adding a command that reveals the second bit.

| Check | Declaration | Axioms |
|---:|---|---|
| 92 | [`BellRepair.Practice.prefix_preserves`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L65) | P + Q |
| 93 | [`BellRepair.Practice.stepOnClasses`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L91) | P + Q |
| 94 | [`BellRepair.Practice.stepOnClasses_spec`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L95) | P + Q |
| 95 | [`BellRepair.Practice.forgetTests_onto`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L104) | Q |
| 96 | [`BellRepair.Practice.forgetTests_injective_iff`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L111) | P + Q |
| 97 | [`BellRepair.partial_descends_iff`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L130) | P + Q |
| 106 | [`BellRepair.FreshProbe.new_test_strictly_refines`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L213) | — |

The finite discrimination bound of Theorem 6.6 (`thm:admission-words`, pp. 21–22) and the original-reader condition of Proposition 6.7 (`prop:admission-reader`, pp. 22–23) have further premises. Factoring an answer through a quotient establishes neither access to the input nor an implementation on the original instrument.

### When is all reach fixed?

**Direct relation and execution results.** See Lemma 8.13 (`lem:universalactivecontinuation`, p. 46), Theorem 8.21 (`thm:noextracontinuation`, pp. 50–51), Proposition 10.13 (`prop:realizationuniqueness`, pp. 69–70), Theorems 10.16–10.17 (`thm:candidateforcesrealization`, `thm:classcollapse`, pp. 70–71) and Appendix J (`sec:exhaust`, pp. 94–97).

Let `M` be the mandatory edges and `K` their reflexive transitive closure. Check 98 assumes `M ⊆ R` and shows that the closure of `R` equals `K` exactly when each edge of `R` lies in `K`. Check 99 assumes an inhabited mandatory support for each queried use. Check 100 compares loops with the full relation on two states. All those positive uses survive and the second relation reaches a previously unreachable state.

Checks 107–110 concern successful paths. The translation must execute a fixed reference word for every successful candidate command at its actual starting state, with the same endpoint. The candidate must cover the original edges. In the example a two-step word implements the shortcut and no reference word goes from the final stage back to the initial stage. The theorem compares reach. Preservation of refusals, emissions and future observations demands their own tests.

| Check | Declaration | Axioms |
|---:|---|---|
| 98 | [`BellRepair.exact_reach_iff_edge_replay`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L178) | — |
| 99 | [`BellRepair.every_mandatory_use_survives`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L193) | — |
| 100 | [`BellRepair.TwoState.finite_gap`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L329) | — |
| 107 | [`BellRepair.Dictionary.successful_word_has_reference_path`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L238) | P |
| 108 | [`BellRepair.Dictionary.verified_dictionary_exact`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L256) | P |
| 109 | [`BellRepair.Dictionary.verified_shortcut`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L287) | P |
| 110 | [`BellRepair.Dictionary.no_reverse_word`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/BellRepair.lean#L297) | P |

**Manuscript link.** Theorem 11.3(i–iii) distinguishes the complete encoded answers, the weak reduction fixed by primitive admissibility, and the full comparison retaining reach. The certification and exact-faithfulness clauses C5 and E5 already require the reference reach comparison (Definitions 9.21 and 9.25, `def:compatcertificate` and `def:exactfaithfulcompatibility`, pp. 58–59). A candidate satisfying the primitive conditions can retain a larger preorder. For actual history systems, the claimed reference paths need coherent lifts, and all occupied successor branches need an upper reach warrant. Appendix I.1 (pp. 93–94) explains why separately witnessed projected edges may fail to compose.

## The joint receipt

**Direct proofs on a finite command system.** Appendix N (`sec:receipt-source`, pp. 117–120) starts with an issued key and a payload on each present token. A buffer is lost, pending or ready. The four sends, eight key challenges and one receipt command can be used after any reply. The receipt accepts exactly two ready tokens with a common key. The payload signs do not enter that comparison.

- **Theorem N.1** (`thm:receipt-erasure`, p. 118). Checks 111–115 prove one-step and word projection, recover the buffers by sends and challenges, and characterize equality of all protected reply traces by equality of the untimed buffer pair. Lean quantifies over the record type. The occupied-state enumeration restricts it to reachable histories.
- **Proposition N.2** (`prop:receipt-messages`, p. 119). Checks 116–119 distinguish the rows and columns of the receipt function on the full product of four keys plus absence. Every exact simultaneous deterministic encoder is injective on each side. Two autonomous acceptance predicates combined by conjunction cannot implement the receipt. The five-symbol construction sends those local values directly. The error formula for restricted alphabets is a separate argument.
- **Clock comparison** (pp. 119–120). Checks 120–121 execute the two sends with independently selected route bits. For a common key the crossed routes give a true receipt and a false cutoff. Two fast routes pass the cutoff. The route bits encode durations 1 and 3 in the model. Generating or validating the key association is an independent task.

| Check | Declaration | Axioms |
|---:|---|---|
| 111 | [`Admission.step_projects`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Admission.lean#L78) | P |
| 112 | [`Admission.words_project`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Admission.lean#L96) | P |
| 113 | [`Admission.slot_identified`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Admission.lean#L114) | P |
| 114 | [`Admission.core_identified`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Admission.lean#L126) | P |
| 115 | [`Admission.metric_erasure_exact`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Admission.lean#L142) | P |
| 116 | [`Admission.rows_separate`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Admission.lean#L155) | P |
| 117 | [`Admission.pairBit_symm`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Admission.lean#L171) | P |
| 118 | [`Admission.exact_simultaneous_messages`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Admission.lean#L175) | P |
| 119 | [`Admission.not_one_rectangle`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Admission.lean#L191) | P |
| 120 | [`Admission.two_routes_execute`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Admission.lean#L206) | P |
| 121 | [`Admission.crossed_routes_separate`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Admission.lean#L213) | P |

## The delayed joint test

**Two-route specialization of Theorem N.3** (`thm:buffer-min`, Appendix N.1, pp. 120–121). Fix any Boolean matrix on the two route choices per wing. A new read-only command (`none`) evaluates that matrix on a ready key match and returns false otherwise. A command of the original system is wrapped in `some`. The matrix stays fixed for the whole comparison.

Checks 129–134 prove that two histories have identical replies on every extended word exactly when the untimed buffers agree and their remaining Boolean functions agree pointwise. A delivered side contributes its stored route, a pending side contributes a free argument, and loss or incompatible keys makes the function constantly false. To test an entry, issue both indicated sends and read. A busy reply preserves a stored route. This word supplies the comparison used in the necessity proof.

Checks 135–137 specialize to the diagonal matrix. In the two half-delivered states the buffers and current cutoff agree. Sending the pending right token by the fast route returns `sent` in both, then the cutoff gives opposite answers. Conversely, the two completed examples with routes (1, 1) and (3, 3) agree on every future word.

| Check | Declaration | Axioms |
|---:|---|---|
| 129 | [`Cut.realizes`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Cut.lean#L32) | P |
| 130 | [`Cut.reads_now`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Cut.lean#L37) | P |
| 131 | [`Cut.substitute`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Cut.lean#L45) | P |
| 132 | [`Cut.step_preserves`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Cut.lean#L57) | P |
| 133 | [`Cut.words_preserved`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Cut.lean#L77) | P |
| 134 | [`Cut.exact`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Cut.lean#L95) | P |
| 135 | [`Cut.native_clock`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Cut.lean#L111) | P |
| 136 | [`Cut.pending_separator`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Cut.lean#L116) | P |
| 137 | [`Cut.completed_control`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Cut.lean#L123) | P |

**Counts and scope.** For the occupied two-route model the manuscript and enumeration give 625 histories, 289 protected classes, 305 classes retaining the present cutoff with the buffers, and 337 for all future cutoff tests. The last task takes 25 symbols per wing under the separate coding requirement. These counts, the arbitrary finite-route formula and the separate encoding bounds are outside `Cut.exact`. The linked planning and sparse comparison problems (Theorems N.4–N.5, pp. 122–123) use different operations.

## The conditional interpretation

### Witness predicates

**Manuscript links.** Definitions 7.29–7.30 and Proposition 7.31 (pp. 38–39, `def:ndbell` for Definition 7.30) distinguish an occurrence from the role of a reusable witness. Definition 7.14 (`def:fixedbelldomain`, p. 32) fixes the domain. Theorems 7.34–7.36 (p. 40) discuss the trace, and Theorem 8.6 (`thm:ndbellkernel`, p. 43) identifies the data supplied by witness determinacy.

**Conditional proofs.** [`BellWitnessTarget`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L5) names propositions, and [`BellWitnessKernelCertificate`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L39) supplies implications between them. Check 1 needs a certificate, physical occurrence **and** nondegeneracy. Check 2 extracts fixed scope. Checks 3–8 project the compatibility conjunction. For the corresponding manuscript notions see Theorem 9.40 (`prop:jscnormal`, p. 63), Definition 3.2 (`def:ametriccostanding`, p. 10), Theorem 3.6 (`thm:costandingcorr`, p. 11) and Theorem 4.3 (`thm:localmeasurement`, p. 12).

| Check | Declaration | Axioms |
|---:|---|---|
| 1 | [`PaperPhysicalBellOccurrenceNeedsWitnessRoleStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L53) | — |
| 2 | [`PaperNDBellWitnessForcesFixedScopeStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L61) | — |
| 3 | [`PaperBoundaryLevelCompatibilityStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L68) | — |
| 4 | [`PaperBellWitnessTraceFixationStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L75) | — |
| 5 | [`PaperJointStandingClassStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L82) | — |
| 6 | [`PaperTensorCompatibilityStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L89) | — |
| 7 | [`PaperAMetricCoStandingStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L96) | — |
| 8 | [`PaperLocalRealizationFacesStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L103) | — |

Checks 9–16 project the stated endpoint and its seven fields. Each is supplied through the certificate. For the distinct tests see Proposition 4.5 (`prop:nodelayedrepair`, p. 14), Theorems 5.3–5.4 (pp. 15–16) and Theorems 10.5–10.6 (`thm:rolespaceexhaustion`, `thm:roleoccupantclosure`, pp. 67–68). Check 17 takes the further hypothesis that compatibility fails. That hypothesis contradicts the compatibility conclusion of the same certificate under nondegeneracy. The implication gives no occupied example of failure. Checks 18 and 20 bundle both conclusions. Checks 19 and 21 return the Bell-side conjunction used as a link to Theorem 12.2 (`thm:pairedhandoff`, p. 77). That conjunction omits the local-face field and supplies no measurement-side token identity.

| Check | Declaration | Axioms |
|---:|---|---|
| 9 | [`PaperNoSignalingEndpointStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L110) | — |
| 10 | [`PaperNoSameDomainSignalTypingStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L117) | — |
| 11 | [`PaperNoMetricTransportTypingStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L124) | — |
| 12 | [`PaperNoMarginalModulationTypingStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L131) | — |
| 13 | [`PaperNoDistantRepairTypingStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L138) | — |
| 14 | [`PaperNoHiddenLocalAuthorizerTypingStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L145) | — |
| 15 | [`PaperNoDelayedCalibrationRepairTypingStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L152) | — |
| 16 | [`PaperNoExtraDiscriminatorTypingStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L159) | — |
| 17 | [`PaperFailClosedWithoutBoundaryCompatibilityStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L166) | — |
| 18 | [`PaperBellWitnessBoundaryCompatibilityAndNoSignalingStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L174) | — |
| 19 | [`PaperQuantumDeterminacyPairBellSideStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/PaperStatements.lean#L183) | — |
| 20 | [`Surface.SummaryStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Surface/Summary.lean#L8) | — |
| 21 | [`Surface.PairedQuantumDeterminacySummaryStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Surface/Summary.lean#L15) | — |

### Operational inputs and the endpoint

Checks 22–30 take a model satisfying [`FiniteOperationalDynamicsReady`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/OperationalDynamics.lean#L32) and an [`OperationalDynamicsBridge`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/OperationalDynamics.lean#L43). The bridge supplies implications from readiness to the target predicates, including physical occurrence and nondegeneracy. Its field names describe the intended premises. Even checks 24–26 require the full readiness hypothesis. Check 30 also takes a nondegenerate witness and uses a constructed certificate to return the two conclusions.

| Check | Declaration | Axioms |
|---:|---|---|
| 22 | [`PaperFiniteOperationalDynamicsProducesBellOccurrenceStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/OperationalDynamics.lean#L125) | — |
| 23 | [`PaperFiniteOperationalDynamicsProducesNDBellWitnessStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/OperationalDynamics.lean#L133) | — |
| 24 | [`PaperBornProfileForcesTensorCompatibilityStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/OperationalDynamics.lean#L141) | — |
| 25 | [`PaperNoSignalingMarginalsForbidMarginalModulationStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/OperationalDynamics.lean#L149) | — |
| 26 | [`PaperTensorPreparationGivesJointStandingStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/OperationalDynamics.lean#L157) | — |
| 27 | [`PaperOperationalDynamicsBoundaryCompatibilityStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/OperationalDynamics.lean#L165) | — |
| 28 | [`PaperOperationalDynamicsNoSignalingEndpointStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/OperationalDynamics.lean#L173) | — |
| 29 | [`PaperOperationalDynamicsInstantiatesBellWitnessSurfaceStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/OperationalDynamics.lean#L181) | — |
| 30 | [`PaperOperationalDynamicsKernelCertificateStatement`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/OperationalDynamics.lean#L191) | — |

The “Bridge status” paragraph and table in §10.2 (pp. 66–67) and the first paragraph of Appendix F (p. 87) describe the following distinction.

- Check 87 uses [`VectorBornOperationalBridge`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L629). The bridge supplies the preparation, local families, Born distribution, stable channels, absence of outcome-conditioned channel choice and local realization, together with implications taking finite calculations to model properties. The result type is `FiniteOperationalDynamicsReady M`. The separate predicate [`VectorBornDynamicsReady`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L601) contains `M.table = concreteCHSHTable`. Check 87 leaves that equality unproved.
- Checks 88–89 additionally take `OperationalDynamicsBridge M T` and construct proofs of `BoundaryLevelCompatibility T` and `NoSignalingEndpoint T`. The p. 67 table uses “Lean theorem” as a column heading. These two entries are proof-valued definitions.
- Check 91 proves [`ReasonableDeepestFiniteEntanglementSpine`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L731). This includes the two same/opposite marginal identities, the concrete geometry interface agreement, envelope embedding and denominator-32 exclusion. Its **last conjunct** quantifies over both bridges. Only this conjunct concludes the two target predicates. Neither bridge is constructed from the signed table.

| Check | Declaration | Axioms |
|---:|---|---|
| 87 | [`VectorBornDynamicsReadyFromBridge`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L662) | P |
| 88 | [`VectorBornBoundaryCompatibility`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L684) | P |
| 89 | [`VectorBornNoSignalingEndpoint`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L693) | P |
| 91 | [`reasonableDeepestFiniteEntanglement_spine`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/DerivedDynamics.lean#L756) | P |

The general lawful equivalences, complete target reductions and apparatus interpretation remain manuscript arguments. The deposited trial and clock calculations of Appendix M (pp. 109–117), host measurements in Appendix N (pp. 124–125), and the source and calibration tests of Appendices O–P (pp. 125–134) require separate evidence. A proof about a specified receiver can establish what that receiver keeps or forgets. Applying it to an experiment additionally requires a warranted match of trials, input domains, operations and readouts.
