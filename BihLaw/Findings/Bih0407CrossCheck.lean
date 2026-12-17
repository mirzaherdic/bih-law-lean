import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0407, cross-check (MH-537)

Second formalization, written without reading `BihLaw.Findings.Bih0407` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-537 and the text in
`corpus/rs/zakon-o-uredjenju-prostora-i-gradjenju/` (40/13 with 2/15, 106/15, 3/16, 104/18 and 84/19
applied by the project, not an official consolidation; see its `meta.json`).

**The texts** (Закон о уређењу простора и грађењу, Službeni glasnik Republike Srpske 40/13, 2/15,
106/15, 3/16, 104/18, 84/19):

* čl. 111 st. 5 (text of 40/13, not amended): "Ако у изради техничке документације учествује више
  правних лица, правно лице из члана 110. став 7. овог закона је дужно да именује координатора
  пројекта."
* čl. 110 st. 7 (st. 6 of 40/13, renumbered by 84/19 čl. 15, "Досадашњи ст. 5, 6. и 7. постају ст. 6,
  7. и 8."): "Лице које има одговарајућу стручну спрему са високим образовањем, односно дипломирани
  инжењер одговарајуће струке и смјера или дипломирани инжењер са завршеним основним студијима првог
  циклуса које трају четири године, а чијим завршетком се стиче 240 ECTS бодова у наведеном научном пољу,
  са најмање једном годином радног искуства на пословима израде техничке документације и положеним
  стручним испитом, стиче својство пројектанта сарадника."
* čl. 110 st. 8 (st. 7 of 40/13): "Уколико правно лице које врши израду техничке документације нема
  лиценцу за сваку фазу пројекта, може на основу уговора ангажовати друга правна лица која имају лиценцу
  за фазе пројекта које нису обухваћене његовом лиценцом."
* čl. 179 st. 1 t. е) still fines a legal person that does not conclude "уговор из члана 110. став 7.
  овог закона" (the contract of st. 8): the same stale number, not part of this finding.

**Who is a person 'из члана 110. став 7.'** St. 7 describes its person only by a degree ("стручну спрему
са високим образовањем, односно дипломирани инжењер"), at least one year of work experience and the
passed professional examination, and gives that person the status of associate designer. All three are
qualities of a natural person in this act: čl. 110 st. 4 issues the licence for a phase "физичким лицима
која имају: а) високо образовање … б) положен стручни испит и в) најмање три године искуства", čl. 112
st. 3 the revision licence "физичком лицу које има" the same three, while a legal person qualifies
only through the engineers it employs (čl. 110 st. 2 t. в), st. 3 t. в): "има у радном односу …
најмање"). So the class of st. 7 holds natural persons only (`Participant.legal_no_degree`,
`Participant.legal_no_exam`).

**The dead rule.** St. 5 binds a participant that is at once a *legal person* ("правно лице") and the
person *of čl. 110 st. 7*. No participant is both (`defect`). The other condition ("више правних лица"
take part) is not needed.

**Readings.**

* *'из члана 110. став 7.' read as written*, after 84/19. What was meant is the legal person of st. 8
  (st. 7 when 40/13 wrote čl. 111 st. 5): the one that engages other legal persons by contract, which is
  exactly when "више правних лица" take part. The repaired rule, citing st. 8, is live (`repaired_live`).
  The defect does not rest on what was meant.
* *A legal person "having" a degree through its staff* is not a reading the text allows: st. 7 says the
  person "стиче својство пројектанта сарадника", a status of an individual designer, and the act writes
  a legal person's staff requirements separately ("има у радном односу").
-/

namespace BihLaw.Findings.Bih0407CrossCheck

open BihLaw

/-- A participant in making technical documentation (čl. 110, 111). -/
structure Participant where
  /-- "правно лице" -/
  legalPerson : Bool
  /-- "одговарајућу стручну спрему са високим образовањем, односно дипломирани инжењер …" (st. 7) -/
  degree : Bool
  /-- years of work experience in making technical documentation (st. 7) -/
  experienceYears : Nat
  /-- "положеним стручним испитом" (st. 7; čl. 9 st. 1) -/
  passedExam : Bool
  /-- makes technical documentation (st. 8: "правно лице које врши израду техничке документације") -/
  makesDocumentation : Bool
  /-- holds a licence for every phase of the project (st. 8) -/
  licenceForEveryPhase : Bool
  /-- engages other legal persons by contract for the phases its licence does not cover (st. 8) -/
  engagesOthersByContract : Bool
  /-- A degree is a natural person's: čl. 110 st. 4 and čl. 112 st. 3 give it to "физичким лицима",
  and a legal person meets degree requirements only through its employees (čl. 110 st. 2 t. в). -/
  legal_no_degree : legalPerson = true → degree = false
  /-- The professional examination is taken by a natural person (čl. 110 st. 4 t. б, čl. 112 st. 3
  t. б: "физичким лицима која имају … положен стручни испит"). -/
  legal_no_exam : legalPerson = true → passedExam = false

/-- One making of technical documentation, seen from one participant (the addressee). -/
structure Situation where
  /-- how many legal persons take part in making the technical documentation (st. 5) -/
  legalPersonsTakingPart : Nat
  addressee : Participant

/-- The addressee's conduct: whether it names a project coordinator. -/
structure Conduct where
  namesCoordinator : Bool

/-- The class of čl. 110 st. 7: degree, at least one year of experience, the passed examination. -/
def OfArt110St7 (p : Participant) : Prop :=
  p.degree = true ∧ 1 ≤ p.experienceYears ∧ p.passedExam = true

/-- The class of čl. 110 st. 8: a legal person making technical documentation without a licence for
every phase, which engages other legal persons by contract. -/
def OfArt110St8 (p : Participant) : Prop :=
  p.legalPerson = true ∧ p.makesDocumentation = true ∧ p.licenceForEveryPhase = false ∧
    p.engagesOthersByContract = true

def zupg (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о уређењу простора и грађењу",
    gazette := "Službeni glasnik Republike Srpske 40/13, 2/15 (Odluka Ustavnog suda RS), 106/15, 3/16 (ispravka), 104/18 (Odluka Ustavnog suda RS), 84/19",
    article }

/-- čl. 111 st. 5: "Ако у изради техничке документације учествује више правних лица, правно лице из
члана 110. став 7. овог закона је дужно да именује координатора пројекта." Conditions: more than one
legal person takes part; the addressee is a legal person; it is the person of čl. 110 st. 7. -/
def coordinatorDuty : Norm Situation Conduct :=
  { source := zupg "čl. 111 st. 5"
    enacted := 20130524
    scope := fun s =>
      2 ≤ s.legalPersonsTakingPart ∧ s.addressee.legalPerson = true ∧ OfArt110St7 s.addressee
    deontic := .duty fun _ c => c.namesCoordinator = true }

/-- No participant is both a legal person and the person of čl. 110 st. 7, who has a degree and has
passed the professional examination: čl. 111 st. 5 applies to nothing. -/
theorem defect : DeadRule coordinatorDuty := by
  intro s ⟨_, hlegal, hdeg, _, _⟩
  have h := s.addressee.legal_no_degree hlegal
  rw [hdeg] at h
  cases h

/-- The repaired st. 5, citing st. 8 (st. 7 of 40/13). -/
def coordinatorRepaired : Norm Situation Conduct :=
  { coordinatorDuty with
    scope := fun s =>
      2 ≤ s.legalPersonsTakingPart ∧ s.addressee.legalPerson = true ∧ OfArt110St8 s.addressee }

/-- A design firm without a licence for the fire-protection phase that engages a second firm for it
meets the repaired conditions: the repaired rule is live. -/
theorem repaired_live : ¬ DeadRule coordinatorRepaired :=
  not_deadRule_of_scope
    (s := { legalPersonsTakingPart := 2
            addressee := { legalPerson := true, degree := false, experienceYears := 0,
                           passedExam := false, makesDocumentation := true,
                           licenceForEveryPhase := false, engagesOthersByContract := true,
                           legal_no_degree := fun _ => rfl, legal_no_exam := fun _ => rfl } })
    ⟨by decide, rfl, rfl, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih0407CrossCheck
