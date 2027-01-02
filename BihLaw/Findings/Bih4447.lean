import BihLaw.Defeasible

/-!
# BIH-4447: the centre for social work decides on the right, the institute establishes the insured status, Kanton 10 (rejected)

* N: Kanton 10, Naputak o utvrđivanju prava na obvezno zdravstveno osiguranje osoba koje nisu osigurane po drugoj osnovi (10/25, 2/26). Čl. 2 st. 1: 'Upravni
  postupak za ostvarenje prava na obvezno zdravstveno osiguranje osoba iz članka 1. ovog Naputka u prvom stupnju provodi centar za socijalnu skrb … ili općinska
  služba'. Čl. 12 st. 1: 'Centar /služba po provedenom upravnom postupku u kojem je utvrđeno pravo na obvezno zdravstveno osiguranje, vrši prijavu osobe iz
  članka 1. ovog Naputka na obvezno zdravstveno osiguranje.' Čl. 14 st. 2: the ministry decides in the second instance.
* ZZO: FBiH Zakon o zdravstvenom osiguranju (30/97, 7/02, 70/08, 48/11, 36/18, 61/22). Čl. 53 st. 2: 'Svojstvo osiguranog lica utvrđuje kantonalni zavod
  osiguranja, a dokazuje se posebnom ispravom.'
* KZO: Kanton 10 Zakon o zdravstvenom osiguranju (12/05). Čl. 47 st. 2: 'Status osigurane osobe utvrđuje Zavod, a dokazuje se uredno ovjerovljenom
  zdravstvenom iskaznicom.'

**Two steps.** The ZZO itself gives the matter two stages and two bodies. The cantonal body for social protection owes the contribution for these persons
(čl. 86 st. 1 item 7a), whoever owes the contribution files the registration (čl. 54 st. 1), and the institute establishes the status. N regulates the first
stage: for whom the canton pays (čl. 13) and whom the centre registers. Its procedure ends in a 'prijava' (čl. 12 st. 1) and, when the right ends, in an
'odjava osiguranja kod nadležnog tijela' (čl. 17 st. 2), so N too has another body behind the centre. It nowhere says that the centre establishes the status
or issues its document. A person the centre turns down can ask the institute to establish the status (ZZO čl. 54 st. 2, KZO čl. 48 st. 2). So one course
honours both: the centre decides and registers, the institute establishes the status (`not_genuine_fbih`, `not_genuine_canton`).

This is an inference, not a clause: N's words are 'pravo na obvezno zdravstveno osiguranje', not payment. If the centre's ruling were itself the finding of the
status, and one body makes it, the conflict would be genuine (`conflict_if_one_decision`, `conflict_if_one_decision_canton`).
-/

namespace BihLaw.Findings.Bih4447

open BihLaw

/-- Who establishes the insured status. -/
inductive Body where
  | centre
  | institute
  deriving Repr, DecidableEq

/-- A person whose insurance is in question. -/
structure Person where
  /-- In one of the six categories of N čl. 1 and with a procedure begun on request or ex officio (čl. 2 st. 3). -/
  underInstruction : Bool
  /-- The centre finds the right and registers the person (only then is there anything to file, N čl. 12 st. 1). -/
  centreFindsRight : Bool
  deriving Repr

/-- What the two bodies do. -/
structure Course where
  /-- The centre conducts the procedure and rules on the right. -/
  centreRules : Bool
  /-- The centre files the registration. -/
  centreRegisters : Bool
  /-- The body whose decision establishes the insured status. -/
  statusBy : Body
  deriving Repr

def instructionSource (art : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw
    act := "Naputak o utvrđivanju prava na obvezno zdravstveno osiguranje osoba koje nisu osigurane po drugoj osnovi u Hercegbosanskoj županiji"
    gazette := "Narodne novine Hercegbosanske županije 10/25, 2/26", article := art }

/-- N čl. 2 st. 1 with čl. 12 st. 1 (quoted above). Compliant: the centre rules on the right and, where it finds it, files the registration. -/
def centreProcedure : Norm Person Course :=
  { source := instructionSource "čl. 2 st. 1"
    enacted := 20251127
    scope := fun p => p.underInstruction = true
    deontic := .duty fun p c => c.centreRules = true ∧ (p.centreFindsRight = true → c.centreRegisters = true) }

/-- ZZO čl. 53 st. 2 (quoted above): for every insured person, without a condition. Compliant: the institute establishes the status. -/
def instituteFbih : Norm Person Course :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
        gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article := "čl. 53 st. 2" }
    scope := fun _ => True
    deontic := .duty fun _ c => c.statusBy = .institute }

/-- KZO čl. 47 st. 2 (quoted above): the same rule in the canton's law. -/
def instituteCanton : Norm Person Course :=
  { source :=
      { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenom osiguranju"
        gazette := "Narodne novine Hercegbosanske županije 12/05", article := "čl. 47 st. 2" }
    scope := fun _ => True
    deontic := .duty fun _ c => c.statusBy = .institute }

/-- The course that honours both: the centre rules and registers, the institute establishes the status. -/
def twoSteps : Course := { centreRules := true, centreRegisters := true, statusBy := .institute }

theorem not_collide_fbih (p : Person) : ¬ Collide centreProcedure instituteFbih p :=
  fun ⟨_, _, h⟩ => h twoSteps ⟨⟨rfl, fun _ => rfl⟩, rfl⟩

theorem not_collide_canton (p : Person) : ¬ Collide centreProcedure instituteCanton p :=
  fun ⟨_, _, h⟩ => h twoSteps ⟨⟨rfl, fun _ => rfl⟩, rfl⟩

/-- Nothing collides with the federal law. -/
theorem not_genuine_fbih : ¬ GenuineConflict centreProcedure instituteFbih :=
  fun ⟨p, hc, _⟩ => not_collide_fbih p hc

/-- Nothing collides with the cantonal law. -/
theorem not_genuine_canton : ¬ GenuineConflict centreProcedure instituteCanton :=
  fun ⟨p, hc, _⟩ => not_collide_canton p hc

/-! ## Control: the reading not taken -/

/-- N if the centre's ruling were itself the finding of the insured status. -/
def centreEstablishes : Norm Person Course :=
  { centreProcedure with deontic := .duty fun _ c => c.centreRules = true ∧ c.statusBy = .centre }

def applicant : Person := { underInstruction := true, centreFindsRight := true }

theorem clash (c : Course) : ¬ ((c.centreRules = true ∧ c.statusBy = .centre) ∧ c.statusBy = .institute) :=
  fun ⟨⟨_, h1⟩, h2⟩ => Body.noConfusion (h1.symm.trans h2)

/-- Then the conflict with the federal law would be genuine. -/
theorem conflict_if_one_decision : GenuineConflict centreEstablishes instituteFbih :=
  ⟨applicant, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, clash⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- And with the cantonal law, the instruction standing below it. -/
theorem conflict_if_one_decision_canton : GenuineConflict centreEstablishes instituteCanton :=
  ⟨applicant, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, clash⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4447
