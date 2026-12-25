import BihLaw.Defeasible

/-!
# BIH-1528, cross-check (MH-1409)

Second formalization, written without reading `BihLaw.Findings.Bih1528` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1409 and the texts in `corpus/canton-10/zakon-o-radu/` and
`corpus/fbih/zakon-o-reprezentativnosti-sindikata-i-udruzenja-poslodavaca/`.

**Kanton 10**:

* čl. 123 st. 1: "Ako kod poslodavca djeluje samo jedan sindikat, taj se sindikat smatra reprezentativnim i njegova se reprezentativnost
  ne utvrđuje."; čl. 125 st. 1 says the same for "jedno područje djelatnosti (grani) u županiji".
* čl. 123 st. 2 and 125 st. 2: where several act, "svi sindikati mogu pisanim sporazumom utvrditi koji se sindikati smatraju
  reprezentativnim te se reprezentativnost tih sindikata ne utvrđuje"; st. 3 of both: the agreement must state the number of members
  of each of those unions.
* čl. 131 st. 1: a union "kojoj je utvrđena reprezentativnost, odnosno koji se smatraju reprezentativnim sukladno ovom zakonu ima pravo" to
  represent its members before the employer, authorities and others (a), to bargain and conclude collective agreements (b), to take part in bipartite and tripartite bodies (c).

**Federation**:

* čl. 22 st. 1: "Sindikat … kojem je utvrđena reprezentativnost u skladu sa ovim zakonom ima pravo: …" (b) represent members, (c) "kolektivno
  pregovarati i zaključivati kolektivne ugovore", (d) name representatives to bipartite and tripartite bodies.
* čl. 4 st. 1: unions "čija reprezentativnost nije utvrđena u skladu sa ovim zakonom" have the free association "te sva druga prava i obaveze koje
  nisu, u skladu sa ovim zakonom, isključivo data reprezentativnim sindikatima"; st. 2: every union may represent its members before the employer.
* čl. 20 st. 1 and 21 st. 2: it is established by the employer or the ministry, on request; no article deems a sole union representative.
* čl. 35: representativeness established before the law stays.

**Reading.** Čl. 4 st. 1 withholds the rights "isključivo data" to representative unions; the only list of such rights is čl. 22 st. 1. Of
that list only representation before the employer is given back to every union (čl. 4 st. 2). So a union with no established
representativeness may not conclude a collective agreement or sit in the bodies of čl. 22. Čl. 122 of the cantonal law (registration, financing,
membership) binds a union "kod kojega se utvrđuje reprezentativnost", so it is no condition of čl. 123 and 125 st. 1 and 2.

**Čl. 171 st. 2 of the cantonal law**: "Odredbe čl. 122. - 136. ovoga zakona prestat će važiti donošenjem posebnog propisa o
reprezentativnosti sindikata i udruge poslodavaca." An exception to the cantonal norm (`laterRegulation`). The federal law
(103/21, in force 30. 12. 2021) is older than the cantonal one (10/22, in force 21. 9. 2022): "prestat će važiti donošenjem" speaks of
an act still to be adopted, and čl. 175 orders unions and associations to file their requests under čl. 129 and 130 within six months
of the cantonal law's entry into force, so its legislator did not think them already ended. On the opposite reading the
cantonal norm never applied and nothing collides (`no_conflict_if_ended`).

**Čl. 1 of both laws** leaves room for another law ("ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno"; "ako drugim
zakonom nije drugačije određeno"). A third law with its own rule is an exception to both (`thirdLaw`). The federal law does not give way to a
cantonal general labour law: it sets the conditions for a canton itself (čl. 7 st. 2, 8, 14 st. 2, 15). Whether the cantonal law gives way
to the federal one, a special law on this very subject, its text does not say: an `OpenTerm` (`federalLawIsNoOtherLaw`).

*Corrected after the comparison (MH-1409):* the version committed before the first module was opened ("MH-1409: blind formalizations of BIH-1528 to BIH-1531") had no open term. It
considered only that the two clauses reach each other, where neither norm is settled, and missed that the cantonal clause alone
may reach the special federal law; then the cantonal norm does not govern and nothing collides (`no_conflict_if_other_law`). The first module is right to leave
this open. Everything else in the norms, the witness and the collision is as committed blind.

**Same situation.** The federal law applies in the whole Federation and itself regulates representativeness in a canton. The two laws are of different
legal orders, so *lex specialis* and *lex posterior* do not order them. Čl. 34 st. 1 of the federal law ends only čl. 122–136
of the federal Zakon o radu and names no cantonal law.
-/

namespace BihLaw.Findings.Bih1528CrossCheck

open BihLaw

/-- The Kanton 10 law, in the gazette version read (original text). -/
def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu"
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

/-- The federal law on representativeness, in the version read (original text). -/
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o reprezentativnosti sindikata i udruženja poslodavaca"
    gazette := "Službene novine Federacije BiH 103/21", article }

/-- How many unions act at the employer, or in the branch in the canton. -/
inductive Unions where
  | only
  | several
  deriving Repr, DecidableEq

/-- The level at which the union acts. -/
inductive Level where
  /-- 'kod poslodavca' (K10 čl. 123, federal čl. 6 and 20) -/
  | employer
  /-- 'područje djelatnosti (grana) u županiji' (K10 čl. 125, federal čl. 7 st. 2 and 21 st. 2) -/
  | branchInCanton
  /-- the whole canton, or the Federation: outside K10 čl. 123 and 125 -/
  | other
  deriving Repr, DecidableEq

/-- One trade union. -/
structure Situation where
  inKanton10 : Bool
  level : Level
  unions : Unions
  /-- a written agreement of all the unions names it as representative -/
  namedByAllUnions : Bool
  /-- that agreement states the number of members of each union it names (st. 3) -/
  agreementStatesMembers : Bool
  /-- representativeness established by a decision under the federal law -/
  establishedUnderFederalLaw : Bool
  /-- established before 30. 12. 2021 (federal čl. 35) -/
  establishedBefore : Bool
  specialRegulationAdopted : Bool
  thirdLawOtherwise : Bool
  deriving Repr, DecidableEq

/-- What the union does. -/
inductive Act where
  | representBeforeEmployer
  /-- before authorities, employers' associations, other institutions -/
  | representBeforeOthers
  | concludeCollectiveAgreement
  | sitInBipartiteOrTripartiteBody
  deriving Repr, DecidableEq

/-- Čl. 1 of either law: another law has its own rule for the case. -/
def thirdLaw (source : Source) : Exception Situation :=
  { source, holds := fun s => s.thirdLawOtherwise = true }

/-- K10 čl. 1: "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno". Held to be met when the federal law on
representativeness is not such another law, so that čl. 122–136 apply beside it. Added after the comparison. -/
def federalLawIsNoOtherLaw : OpenTerm Situation :=
  { term := "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno"
    source := k10 "čl. 1"
    decidedBy := "the body applying the cantonal law (the cantonal ministry of labour, the employer), under court review"
    why := "the law does not say whether the special federal law on representativeness, older than it, is such another law" }

/-- K10 čl. 171 st. 2: čl. 122–136 have ended because a special regulation on representativeness was adopted. -/
def laterRegulation : Exception Situation :=
  { source := k10 "čl. 171 st. 2", holds := fun s => s.specialRegulationAdopted = true }

/-- K10 čl. 131 st. 1 with čl. 123 st. 1–3 and 125 st. 1–3: the only union, or one named by the agreement of all, is deemed
representative and has all the rights of the list. -/
def cantonal : Norm Situation Act :=
  { source := k10 "čl. 131 st. 1"
    enacted := 20220921
    scope := fun s => (s.inKanton10 = true ∧ (s.level = .employer ∨ s.level = .branchInCanton) ∧
      (s.unions = .only ∨ (s.unions = .several ∧ s.namedByAllUnions = true ∧ s.agreementStatesMembers = true))) ∧ federalLawIsNoOtherLaw.Holds s
    exceptions := [laterRegulation, thirdLaw (k10 "čl. 1")]
    deontic := .permission fun _ _ => True }

/-- Federal čl. 4 st. 1 and 2 with čl. 22 st. 1: a union whose representativeness is not established under this law keeps to what is not
reserved for representative unions; of the list, that is representation before the employer. -/
def federal : Norm Situation Act :=
  { source := fbih "čl. 4 st. 1"
    enacted := 20211230
    scope := fun s => s.establishedUnderFederalLaw = false
    exceptions := [{ source := fbih "čl. 35", holds := fun s => s.establishedBefore = true }, thirdLaw (fbih "čl. 1")]
    deontic := .duty fun _ c => c = .representBeforeEmployer }

/-- The only union at an employer in Kanton 10; nobody has established its representativeness, now or before. -/
def witness : Situation :=
  { inKanton10 := true, level := .employer, unions := .only, namedByAllUnions := false, agreementStatesMembers := false
    establishedUnderFederalLaw := false, establishedBefore := false, specialRegulationAdopted := false, thirdLawOtherwise := false }

/-- One of several unions of a branch in the canton, named by the written agreement of all of them. -/
def witnessAgreement : Situation :=
  { witness with level := .branchInCanton, unions := .several, namedByAllUnions := true, agreementStatesMembers := true }

theorem collide (h₀ : Determined [federalLawIsNoOtherLaw] witness) :
    Collide cantonal federal witness := by
  refine ⟨⟨⟨by simp [witness], h₀ _ (List.mem_singleton.2 rfl)⟩, ?_⟩, ⟨by simp [federal, witness], ?_⟩, .concludeCollectiveAgreement, trivial, by decide⟩
  · simp [cantonal, thirdLaw, laterRegulation, witness]
  · simp [federal, thirdLaw, witness]

theorem collide_agreement (h₀ : Determined [federalLawIsNoOtherLaw] witnessAgreement) :
    Collide cantonal federal witnessAgreement := by
  refine ⟨⟨⟨by simp [witness, witnessAgreement], h₀ _ (List.mem_singleton.2 rfl)⟩, ?_⟩, ⟨by simp [federal, witnessAgreement, witness], ?_⟩,
    .concludeCollectiveAgreement, trivial, by decide⟩
  · simp [cantonal, thirdLaw, laterRegulation, witnessAgreement, witness]
  · simp [federal, thirdLaw, witnessAgreement, witness]

/-- **If** the federal law is no 'drugi zakon' in čl. 1 of the cantonal law: the only union at the employer concludes a collective agreement: the cantonal law gives it that right with no decision on its
representativeness; the federal law gives it only to unions whose representativeness is established. -/
theorem conflict (h₀ : Determined [federalLawIsNoOtherLaw] witness) : GenuineConflict cantonal federal :=
  ⟨witness, collide h₀, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control, the other reading of K10 čl. 1: where the federal law is 'drugi zakon', the cantonal norm does not govern and nothing collides. -/
theorem no_conflict_if_other_law (s : Situation) (h : ¬ federalLawIsNoOtherLaw.Holds s) : ¬ GenuineConflictAt cantonal federal s :=
  fun hg => h hg.1.1.1.2

/-- Control: once a regulation that čl. 171 st. 2 means is adopted, the cantonal norm governs nothing. -/
theorem no_conflict_if_ended (s : Situation) (h : s.specialRegulationAdopted = true) :
    ¬ GenuineConflictAt cantonal federal s :=
  not_genuine_of_defeated (Or.inl ⟨laterRegulation, by simp [cantonal], h⟩)

end BihLaw.Findings.Bih1528CrossCheck
