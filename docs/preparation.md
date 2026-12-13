# From the optical comparison to the signed Bell table

For Amos Jay Maley’s *What Explains “Spooky Action at a Distance”?* (13 December 2026, 136 pages), the optical argument occupies pp. 4–7 and the signed comparison follows in Section 2. The names here continue the [Appendix F concordance](manuscript-concordance.md) after its 137th entry. They belong to the namespace `MaleyLean.Papers.QuantumEntanglementBoundaryCompatibility` followed by the indicated module. The [exact dependencies](../Checks/Axiom/expected-axioms.txt) are in the order of the numbered register below.

## Proposition 1.1 and the emitter record

[Preparation.lean](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean) uses the basis EE, EL, LE, LL for the two input bins and up/up, up/down, down/up, down/down for the two spins. The local half rotation supplies equal coherent input amplitudes. The encoded bright-state emission, inversion and second excitation leave an early branch down and a late branch up. Common phases have been removed on the opposite-bin alternatives. The real splitter signs, resolved modes and local effects are inputs to the calculation.

The two accepted rows are (0, −1, 1, 0) and (0, 1, −1, 0) at amplitude denominator two. Contracting against the product source adds another factor of two to the denominator and reverses the two signs. Each record has weight 2/16. Within one record the alternatives add in amplitude. Between distinct records the density numerators add.

The normalized spin matrix has denominator two. A marker is a record in a discarded degree of freedom that distinguishes which emitter supplied the late photon. The alternatives then contribute to different rows. Their probabilities add without an interference term.

| Reading | Coherent alternatives | Orthogonal emitter record |
|---|---:|---:|
| Success on EE, EL, LE, LL | 0, 1/2, 1/2, 0 | 0, 1/2, 1/2, 0 |
| Herald probability on the spin–photon source | 1/4 | 1/4 |
| Equal Z signs given success | 0 | 0 |
| Equal X signs given success | 0 | 1/2 |
| Success on the optical product `++` | 0 | 1/4 |

Here each optical `+` means an equal, in-phase superposition of early and late. These probes test the central device independently of the spin outcomes.

`pauli_cells` evaluates every pair of X, Y and Z readouts, including the imaginary terms. `local_marginals` gives 4/8 for either sign on each wing in both models. A record introduced before the assumed local source is outside a test confined to the downstream device.

## Theorem 1.2 on a finite amplitude representation

[HeraldEffect.lean](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean) uses a finite list of four-entry complex rows. Each component is a pair of integers. A common positive denominator `den` scales probabilities. An input amplitude is represented at scale √den. The rows enumerate the accepted output components, including unobserved modes. The Gram numerator `effect` sums conjugated column products. The spin numerator `spin` sums products in the reverse conjugation order with the index permutation fixed by the source. These are two separate definitions. The proof of `transpose` relates them entry by entry, with an imaginary example in `complex_control`. Writing E for the matrix `effect / den`, the unnormalized spin state is its transpose divided by four, after the source permutation. The source herald probability is tr(E)/4.

The optical matrix has denominator `den`. The unnormalized spin matrix has denominator `4 * den`. The trace numerator is preserved. When success and failure satisfy `Complete`, their spin sum represents I/4. No optical successor is retained by this reduction. Two equal effects can have different optical successors.

`Nulls` sets to zero the two same-bin sums of squares and the squared norms of the coherent row sums. The latter reading has denominator `4 * den`. The proof of `nulls_iff` forces the EE and LL columns to vanish and the other columns to be negatives of each other row by row. Thus all entries are determined by the EL squared mass. A positive trace is needed for normalization. The normalized conclusion is the cross-multiplied equality in `calibrated_density`. A fourth reading, EL probability one half, fixes the absolute matrix and the herald rate one quarter.

There is no upper bound assumption on the row lists in the algebraic identities. They apply in particular to every physical instrument with that representation. For a general list the interpretation as a binary instrument requires independent normalization and a compatible complement. `rate_models_complete` supplies explicit complements for the splitter and a rival accepting just one pattern. Both satisfy the three nulls. The first succeeds with probability 1/4 and the second with 1/8. The EL probe returns 1/2 and 1/4 respectively. This proves the scale ambiguity on these readings. It does not establish the lower bounds against every three-query strategy.

## Signed settings and the Bell score

[HeraldBell.lean](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldBell.lean) evaluates the density against Alice's X and Y effects and Bob's directions (−5, ±5, √14)/8. The earlier plane-vector representation retains the first two components. The extra component contributes 14 to the squared numerator norm and cancels in these probabilities. The code keeps separate real and imaginary coefficients for both 1 and √14. It never rounds the axes.

The two local effects together have denominator 32. For a state numerator over two, `exact_cells` therefore produces twice each old `vectorBornWeight32` and zero for the radical coefficient. Linearity and the null-test result yield `conditioned_cells` for any represented list satisfying all three nulls with positive trace. The real, constant part of the trace is the spin mass times the old weight. `raw_chsh` similarly gives the mass times 80. The normalized value is 80/32. `no_local_list` cancels positive mass before applying the companion mixture theorem. Accepting one port order or both gives different raw scores with the same conditional value.

The [structural marginal proofs](manuscript-concordance.md#marginal-identities-and-the-geometry-interface) apply to the resulting weights. With one fixed accepted device and positive spin trace t, `raw_weight` multiplies each table entry by t. Each raw marginal has numerator 16t. The conditional denominator is 32t. This conclusion follows by substitution. The separate [operational endpoint](manuscript-concordance.md#operational-inputs-and-the-endpoint) requires two supplied bridges.

## Scope

The code proves finite calculations and implications, conditional on the displayed inputs. It does not reconstruct the physical pulses, derive the Born rule, verify experimental controls, prove the unrestricted complex instrument representation, cover the continuum of axes or all overlap parameters, or establish the general adaptive probe minima and leakage bound. The manuscript’s three- and four-query minima concern exact pure-input probabilities. They give no finite sampling guarantee. The preparation results introduce no new exclusion of hidden-variable models beyond the specified local mixture class.

## Declaration register

The last column gives the standard axiom dependencies. P denotes `propext`, Q denotes `Quot.sound` and a dash means none.

| Check | Declaration | Dependencies |
|---:|---|---|
| 138 | [`Preparation.local_emission`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L23) | — |
| 139 | [`Preparation.bin_to_spin`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L34) | — |
| 140 | [`Preparation.accepted_rows`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L53) | P |
| 141 | [`Preparation.accepted_flip`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L59) | — |
| 142 | [`Preparation.optical_effect`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L67) | — |
| 143 | [`Preparation.spin_branches`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L77) | P |
| 144 | [`Preparation.common_mode`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L89) | P |
| 145 | [`Preparation.pattern_and_total_weights`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L108) | P |
| 146 | [`Preparation.normalized_spin`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L117) | P |
| 147 | [`Preparation.normalized_singlet`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L122) | P |
| 148 | [`Preparation.orthogonal_marker`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L126) | P |
| 149 | [`Preparation.pauli_cells`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L161) | P |
| 150 | [`Preparation.local_marginals`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L166) | P |
| 151 | [`Preparation.marker_control`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L175) | P |
| 152 | [`Preparation.basis_rates`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L188) | P |
| 153 | [`Preparation.plus_probe`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/Preparation.lean#L195) | P |
| 154 | [`HeraldEffect.source_permutation`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L30) | P + Q |
| 155 | [`HeraldEffect.transpose`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L43) | P + Q |
| 156 | [`HeraldEffect.trace_identity`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L51) | P + Q |
| 157 | [`HeraldEffect.diagonal`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L63) | P |
| 158 | [`HeraldEffect.nulls_iff`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L130) | P + Q |
| 159 | [`HeraldEffect.effect_form`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L157) | P + Q |
| 160 | [`HeraldEffect.spin_form`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L169) | P + Q |
| 161 | [`HeraldEffect.rate`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L174) | P + Q |
| 162 | [`HeraldEffect.normalized`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L188) | P + Q |
| 163 | [`HeraldEffect.four_probes`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L199) | P + Q |
| 164 | [`HeraldEffect.unconditional`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L214) | P + Q |
| 165 | [`HeraldEffect.same_effect`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L223) | P + Q |
| 166 | [`HeraldEffect.ideal_calibration`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L231) | P |
| 167 | [`HeraldEffect.splitter_contract`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L235) | P + Q |
| 168 | [`HeraldEffect.rate_rival`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L240) | P + Q |
| 169 | [`HeraldEffect.calibrated_density`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L250) | P + Q |
| 170 | [`HeraldEffect.rate_models_complete`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L265) | P |
| 171 | [`HeraldEffect.complex_control`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldEffect.lean#L272) | P + Q |
| 172 | [`HeraldBell.lengths`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldBell.lean#L23) | — |
| 173 | [`HeraldBell.linear`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldBell.lean#L52) | P |
| 174 | [`HeraldBell.exact_cells`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldBell.lean#L58) | P |
| 175 | [`HeraldBell.conditioned_cells`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldBell.lean#L65) | P + Q |
| 176 | [`HeraldBell.raw_weight`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldBell.lean#L86) | P + Q |
| 177 | [`HeraldBell.raw_chsh`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldBell.lean#L91) | P + Q |
| 178 | [`HeraldBell.no_local_list`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldBell.lean#L102) | P + Q |
| 179 | [`HeraldBell.splitter_chsh`](../MaleyLean/Papers/QuantumEntanglementBoundaryCompatibility/HeraldBell.lean#L114) | P + Q |
