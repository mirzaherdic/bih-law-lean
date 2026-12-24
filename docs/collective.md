# Joint compliance beyond pairwise conflicts (MH-352, experimental)

The project proves conflicts between **two** norms (`GenuineConflict a b`, `BihLaw/Defeasible.lean`).
Lexifina's kernel is pairwise in the same way: its `Law.Consistent` asks that no two outcomes a law
gives in one case clash. A pairwise check cannot see a set of duties every two of which can be met
while all of them together cannot. The standard example: three rules each give a different recipient at
least 40 % of one fund. Any two take 80 % and can be met; all three take 120 %, which no division of
the fund meets.

This pilot defines joint compliance, links it to the pairwise notions, proves the example and its
controls on a fictional act, and records what it decides. **No finding, finding kind or schema field
uses it**; nothing here certifies anything.

## What was built

| File | Content |
|---|---|
| `BihLaw/Collective.lean` | The predicates and their links to the pairwise model (below). |
| `BihLaw/Patterns/Shares.lean` | Arithmetic template: floors on the parts of one finite whole. |
| `BihLaw/CollectiveDemo.lean` | Fictional controls ("DEMO Law on Cultural Funds"). |
| `BihLaw/Collective/Composition.lean` | Corpus pilot (MH-364): composition rules of university senates and the FBiH and RS Governments, each jointly compliable ("Corpus pilot" below). |

### Predicates (`BihLaw.Collective`)

For a situation `s` and a finite list `ns` of `Norm`s:

| Name | Meaning |
|---|---|
| `Governs ns s n` | `n` is in the list and governs `s`: its conditions hold and **no exception** does (`Norm.applies`). |
| `Honours n s c` | what `n` asks of one course of conduct `c`: a duty, that `c` complies; a permission asks nothing. |
| `JointlyCompliable ns s` | one course of conduct honours every governing norm. `JointConflictAt`: none does. |
| `Unsettled ns s` | no governing norm is `Settled` over another (*lex specialis*, *posterior*, express clause). |
| `GenuineJointConflictAt ns s` | `JointConflictAt` and `Unsettled`: the analogue of `GenuineConflictAt`. |
| `PairwiseCompliable ns s` | every two governing norms can be honoured together. |
| `BeyondPairwise ns s` | `GenuineJointConflictAt` and `PairwiseCompliable`: what a pairwise check misses. |
| `PermissionBlocked ns s p` | a governing permission allows conduct the governing norms together forbid. |

Links proved:

- **Pairs are unchanged.** For two different duties, `GenuineJointConflictAt [a, b] s` ↔
  `GenuineConflictAt a b s` (`genuine_of_pair`, `pair_of_genuine`). Two governing duties that clash make
  every list holding them jointly impossible and not pairwise-compliable (`jointConflict_of_clash`).
- **Joint implies pairwise** (`pairwiseCompliable_of_jointly`), so `BeyondPairwise` is exactly the gap.
- **Permissions add no case beyond pairs.** The project reads a permission as making every conduct it
  allows lawful (`Deontic.Clash`). Under that reading, a permission blocked by the duties together already
  clashes with one of them (`permissionBlocked_pairwise`, converse `permissionBlocked_of_clash`). Only
  the duties' joint satisfiability is new.
- **Exceptions** work as in the pairwise case: a defeated norm does not govern (`not_governs_of_defeated`).

### Priority: why "no settled pair" and not "drop the settled norm"

The obvious alternative was to drop every norm another governing norm is `Settled` over and test the rest.
It was not taken. `Settled` compares conditions (`scope`), not subject matter. A special rule about one
recipient ("in an emergency year, theatres at least 10 %") is strictly narrower than the general rules
about the *other* recipients too. Dropping those would wrongly call the set compliable. `GenuineJointConflictAt`
therefore asks that no governing norm be settled over another at all. That choice is conservative: a
priority relation anywhere in the set stops the conflict from being reported, and never creates one
(`not_genuineJoint_of_settled`). A session that meets such a case states the reading separately: which
norm gives way, and the joint test on the rest (`specialis_rest_compliable` shows the shape).

### Arithmetic template (`BihLaw.Patterns.Shares`)

- `floors_compliable_iff`: floors on the parts of a whole `W` can all be met **exactly when they add up
  to at most `W`**; `floors_pair_iff` is the two-floor case.
- `minPart p W` (`p` % of `W` rounded up) with `le_part_iff`: in fening, a floor "najmanje p %" of an
  amount is met by `x` exactly when `x ≥ minPart p W`. A joint test on amounts adds the rounded floors,
  not the percentages (`rounding_matters`: 40 %, 40 % and 10 % of one fening cannot be met together).

### Controls (`BihLaw.CollectiveDemo`, fictional)

| Control | Theorem | Result |
|---|---|---|
| Three 40 % floors of the culture fund | `beyond_pairwise`, `joint_conflict` | genuine joint conflict, every pair compliable |
| The pairwise model on the same norms | `pairwise_model_silent` | no `GenuineConflictAt` between any two, in any situation |
| Repaired to 30 % each | `repaired_compliable` | compliable in every situation |
| One floor on another fund (sport) | `different_funds` | compliable in every situation: a rule on another whole does not govern |
| Exception "not in an emergency year" on Art. 4 | `exception_removes`, `exception_keeps` | compliable in emergency years, conflict in others |
| Special rule Art. 5 over Art. 2 | `specialis_not_genuine`, `specialis_rest_compliable`, `specialis_other_years` | joint conflict in emergency years but not genuine; genuine in other years |

Every assumption is stated in the demo's header and comes from the fictional act or from arithmetic.
The finite whole is the conduct type's bound (`Split.within`: parts add up to at most 10 000 basis
points), not a rule. Which whole a rule governs is part of its conditions (`Plan.fund`). All proofs use
`decide`, `omega`, `simp` and the template; the audit (`scripts/audit/run.py`) finds only the three
standard axioms.

## Lexifina

At the pinned commit (`docs/lexifina.md`), upstream `Logic/Kernel/Comply.lean` (read, not vendored)
defines `Law.Compliable`: in every case, one world meets every outcome the law gives. That is joint, like
`JointlyCompliable`, but upstream uses it only one way (`consistent_of_compliable`: compliable implies
pairwise consistent). For limits on one number it proves the converse too: pairwise agreement is enough
on the line (Helly's theorem in one dimension). Parts of one whole are several numbers tied by a sum, so
that argument does not carry over. The 40 % example is the smallest case where it fails. Nothing was vendored
for this pilot.

## Decisions

**Tractability.**

- The predicates are general: any conduct type, any duties. In general, deciding joint compliance is
  as hard as the conduct constraints are. There is no decision procedure, and this pilot adds no solver
  (no SMT).
- Floors on the disjoint parts of one whole are decided by one sum (`floors_compliable_iff`), linear in
  the number of rules. Pairwise checks cost a sum per pair and can pass while the joint test fails.
  Mixed floors and ceilings on the parts, or a whole that must be used up exactly, are still linear
  arithmetic: `omega` proves a fixed instance, and a template can be added when a corpus case needs it.
- Exhaustive enumeration (`BihLaw.Search`) lists **situations**, not conduct. A split of a fund in basis
  points has about 1.7 × 10¹¹ values for three parts, so enumerating conduct is not the route. Templates are.
- Not covered: overlapping parts (the FBiH and RS bank decisions ask that at least 40 % of a variable
  remuneration be deferred and at least 50 % be paid in instruments; one KM can be both, so these are
  not parts of a sum); floors that depend on other parts; wholes that change with the conduct.

**Corpus pilot: warranted, but narrow.** A regex scan of every `articles.jsonl` (2026-12-16) found 111
percentage floors ("najmanje / ne manje od N %") in 36 acts. Most are thresholds in a condition
(representative unions, qualified holdings, related persons), single floors (reserve funds, wage
compensation), or overlapping parts. None is a duty in a fund-allocation set like the example. The
shape that does recur is the **composition of one body** set by several provisions, sometimes across a
state framework law and an entity or Brčko law. Examples: the senate of an RS university (Zakon o visokom
obrazovanju čl. 53 st. 3 lists its members by office; st. 5 asks at least 15 % students), university
senates under the state framework law (čl. 16) and the Brčko law (čl. 52 st. 2), and the governments
under the FBiH Constitution čl. IV.B.4 and the RS Constitution čl. 92. Whether any of these is jointly
impossible was not examined in MH-352; MH-364 did it ("Corpus pilot" below): none is.

**Recording.** The finding schema has no aggregate kind and no cross-check contract for a list of norms.
A joint conflict found in the corpus is not recorded as a finding until (1) a kind is added (for example
`joint_conflict`, with `norms` of three or more and the proof predicate `GenuineJointConflictAt`), (2)
`docs/method/cross-check.md` describes what the second session formalizes blind (the same list of provisions; its
own situation, conduct and whole), and (3) `scripts/check_findings.py` accepts it. Until then a pilot
reports joint conflicts in its PR and `docs/progress.md` only, with no `BIH-` id.

## Corpus pilot (MH-364)

Each body MH-364 lists was read in `corpus/` with every rule on its composition, and asked: can one
composition meet all of them, in every situation the texts allow? **Every body is jointly compliable.**
The proofs are in `BihLaw/Collective/Composition.lean`; each gives the witness composition. Nothing was
recorded as a finding and no finding changed.

| Body | Rules read (all in `corpus/`) | Result | Witness / theorem |
|---|---|---|---|
| Senate of an RS university | RS Zakon o visokom obrazovanju čl. 53 st. 3 (members: rector, prorectors, deans, directors of research institutes, students), st. 5 (at least 15 % full-time first-enrolled students, from all cycles), čl. 31 st. 1 t. 3 (a university runs all three cycles); state Okvirni zakon čl. 16 st. 1 (academic staff and students), st. 4 (at least 15 % students, from each cycle), st. 5 (size by statute), binding the RS law by čl. 63 | compliable for every number `k` of office-holders | the `k` office-holders and `studentsFor k = ⌊(15k + 54)/55⌋ + 1` students from each cycle (`k = 20`: 7 per cycle, 41 members); `senate_compliable` |
| Senate of a Brčko university | Brčko Zakon o visokom obrazovanju čl. 52 st. 1 (academic staff from all scientific-teaching units, and students), st. 2 (at least 15 % students from each cycle), čl. 53 st. 3 (size by statute), čl. 2 t. t (three cycles); state čl. 16 st. 1 and 4 | compliable for every number `u` of units | one academic representative per unit and `studentsFor u` students from each cycle; `senate_compliable` |
| FBiH Government | FBiH Constitution čl. IV.B.4 st. 1 (transitional: PM and 16 ministers, 8 Bosniak, 5 Croat, 3 Serb, one Other possible on the Bosniak quota; two deputies from different constituent peoples among the ministers), st. 2 (after Annex 7: 15 %, 35 %, one Other), čl. IV.D.1 st. 2 as replaced by Amendment CXXIV (79/22: President of the Federation and PM not from the same constituent people) | compliable for every group of the President, in both periods | PM Croat (Serb if the President is Croat); 7 Bosniak ministers and 1 Other on the Bosniak quota, 5 Croat, 3 Serb; deputies a Bosniak and a Croat minister; `fed_compliable` |
| RS Government | RS Constitution čl. 92 st. 3 (President of the Government and vice-presidents not from the same constituent people), st. 4 (after Annex 7: 15 %, 35 %, one Other), st. 5 (transitional: 8 Serb, 5 Bosniak, 3 Croat, one Other possible on the Serb quota), st. 6 (two deputies from different constituent peoples among the ministers), čl. 69 st. 7 (of six functions, at most two from one group) | compliable whenever the other five functions of čl. 69 st. 7 do not already break it | President of the Government from a constituent people holding at most one of the other five functions; 7 Serb ministers and 1 Other, 5 Bosniak, 3 Croat; deputies from the other two peoples; `rs_compliable` |

**Why none is jointly impossible.** In every senate rule set the only fixed numbers are the members
by office (RS) or the units to be represented (Brčko); the students are bounded only from below and the
size is left to the statute, so adding students always meets the 15 % floor: `15 (k + 3s) ≤ 100 s` for
`s = studentsFor k`, checked by `omega`. The Governments have a fixed size only in the transitional period
(17), and the transitional quota also meets the later shares (`SharesAt 17 7 6 3`). After Annex 7 no text
fixes the size; the shares can be met **exactly when the Government has at least four members**
(`shares_iff`). With three members, the three 15 % floors and "one from the Others" cannot all be met
although any three of the four can (`three_members_impossible`): a beyond-pairwise shape, but not a defect, because no text fixes the
size at three.

**Readings taken** (each the stricter one, so the witnesses meet the laxer readings too):

- State čl. 16 st. 4 and Brčko čl. 52 st. 2 ("Najmanje 15 % članova senata su studenti, predstavnici
  studenata iz svakog ciklusa"): both "15 % students, every cycle represented" and "15 % from each
  cycle" are encoded, and one witness meets both.
- "Najmanje 15 % članova Vlade mora biti iz jednog konstitutivnog naroda. Najmanje 35 % … iz dva
  konstitutivna naroda": read as every constituent people, and every two of them. "Jedan član … iz
  reda ostalih": read as exactly one.
- RS čl. 92 st. 3: the President of the Government is from neither deputy's people; "potpredsjednici"
  (st. 1, 3) and "zamjenici" (st. 6) read as the same office.
- FBiH čl. IV.D.1 st. 1 as amended (at most one of PM and the two Speakers from one group) is not a rule
  on the Government: st. 3 makes the Houses ensure it after the PM is appointed.
- "Potpuna provedba Aneksa 7" is an `OpenTerm` in the transitional and later rules. No theorem needs it:
  each witness meets both periods' rules (`fed_honours_all`, `rs_honours_all`).
- RS čl. 69 st. 7 is tested only where the other five functions do not already break it among
  themselves (`RsSituation.Valid`); if they do, no Government can repair it, which is a breach by those
  appointments, not a conflict among the Government's rules.
- RS members by office count as academic staff for state čl. 16 st. 1 (rector a full professor, RS
  čl. 56 st. 2; prorectors professors, st. 4). For deans and directors of research institutes this
  article sets no rank; if one is not academic staff, state čl. 16 st. 1 and RS čl. 53 st. 3 collide as
  a **pair**, not jointly (below).
- Who counts is not modelled (an RS student member must be a full-time student enrolled in the year for
  the first time). If a cycle had no such student, RS čl. 53 st. 5 could not be met: a factual
  impossibility of one rule, not a joint conflict.
- Whether the state framework law binds Brčko is not settled by its čl. 63 (which names RS and cantonal
  laws only). It does not matter here: the Brčko witness meets the state rules too.

**Overlapping groups.** The sum template (`Patterns.Shares`) needs disjoint parts. The counted groups are
disjoint in these texts: a member sits by office or as a student, and belongs to one constituent people
or the Others. A member in two groups (a prorector also enrolled as a doctoral student) could only make
the floors easier to meet, so the disjoint witnesses suffice.

**Pairwise leads for the education candidates stage** (not joint, not recorded; passed to MH-146):

- RS čl. 50 st. 2 and 5: the board of a public university has 11 members, three appointed by the
  Government for the founder (the others by the senate, st. 4, 6); state čl. 15 st. 1 asks that the
  founder appoint at least one third (3 < 11/3). Brčko čl. 49 st. 2 repeats the state rule.
- State čl. 16 st. 1 (the senate "čine predstavnici akademskog osoblja i studenata") against RS čl. 53
  st. 3 (members by office, among them directors of research institutes).

**Assessment.** The composition rules read here have free sizes or self-consistent fixed quotas. A joint
impossibility needs a fixed size together with floors, and no listed body has both. The joint-compliance
predicates decided each case briefly but found nothing a pairwise check would miss, so the
`joint_conflict` finding kind stays unbuilt until a corpus case needs it.

## Medicines Agency and examination commission (MH-647)

`BihLaw/Collective/Medicines.lean` runs the same test on the composition rules MH-644 deferred: the Expert Council of
the Agency for Medicinal Products and Medical Devices (state Zakon o lijekovima i medicinskim sredstvima čl. 15 st. 1–3
and 6: seven members, three from each entity and one from Brčko; quorum five, four votes including one member from
each entity and from each constituent people), its four commissions (čl. 23 st. 3, 24 st. 2, 25 st. 3, 26 st. 2) and
the FBiH examination commission (Pravilnik o polaganju stručnih ispita 41/18 čl. 10 st. 2, čl. 11 st. 1). Every body
is jointly compliable (`council_compliable`, `medicines_compliable`, `trials_compliable`, `devices_compliable`,
`pharmacopoeia_compliable`, `exam_compliable`). Two shapes worth keeping: a council with no member of one constituent
people can take no decision (`council_needs_each_people`), a fact of the appointments that no rule fixes; and if
'Farmaceutski fakulteti entiteta predlažu po jednog člana' (čl. 26 st. 2) is read as one member from each faculty, the
pharmacopoeia commission's rules can be met together exactly when the entities have two pharmacy faculties in all
(`pharmacopoeia_perFaculty_iff`), a beyond-pairwise shape that turns on a fact outside the corpus. Nothing recorded.

## Brčko Statute (MH-1462)

`BihLaw/Collective/BrckoStatute.lean` asks two questions of the Statut Brčko distrikta. The yearly budget (čl. 41 st. 1–3): submission at least 90 days
and adoption at least 30 days before the fiscal year ends leave room for up to 60 days of consideration (`budget_compliable`), so for the month Amendment
I sets. If čl. 43 sent budget amendments to those day limits too, an amendment could answer only a shortfall known 90 days before the year ends
(`amendment_literal_iff`); the module does not take that reading. The vote on changing the Statute (čl. 33 st. 3, 33a): the bands of čl. 33a neither overlap
nor leave a gap from three deputies on, and 24 deputies present with three of each constituent people can meet every rule (`vote_compliable`). Nothing recorded.
