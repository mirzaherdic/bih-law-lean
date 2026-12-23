import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1083: standards and norms for preschool education in Srednjobosanski kanton: adopted by the Government on the Ministry's proposal (Zakon o predškolskom odgoju i obrazovanju čl. 17 st. 2) vs adopted by the Ministry with the Government's consent (čl. 77 st. 1 tač. a, st. 2)

Zakon o predškolskom odgoju i obrazovanju (Službene novine Srednjobosanskog kantona 10/17, in force 16 August 2017, with
11/21 applied in the corpus; 11/21 changes none of these articles). Formalized in MH-923.

The provisions.
* Čl. 17 st. 1: the institutions work 'u skladu s pedagoškim standardima i normativima za opremu, didaktička,
  zdravstveno-higijenska, estetska i druga sredstva (u daljnjem tekstu: standardi i normativi)'. St. 2: 'Standarde i
  normative iz stava (1) ovoga člana donosi Vlada Srednjobosanskog kantona … na prijedlog Ministarstva …'.
* Čl. 77 st. 1: 'Ministarstvo će u roku od šest mjeseci od dana stupanja na snagu ovoga zakona donijeti: a) standarde i
  normative [stav (2) člana 17. ovoga zakona]'. St. 2: 'Sve provedbene akte iz stava (1) ovoga člana donosi Ministarstvo uz
  saglasnost Vlade Kantona.'

Is čl. 77 a special rule for the first adoption? Not taken.
* St. 1 lists acts by the article that provides for each ('[stav (2) člana 17. ovoga zakona]', '[stav (3) člana 18. ovoga
  zakona]', …). For tač. c, d, e and f the cited article itself names the Ministry (čl. 28 st. 4, 55 st. 9, 63 st. 3, 35
  st. 4; the numbers printed in d and e are one too low, corpus `meta.json`). So the list repeats who adopts each act and
  adds a time limit; it does not move a competence for one occasion.
* St. 2 is worded without a time: 'Sve provedbene akte iz stava (1) ovoga člana donosi Ministarstvo uz saglasnost Vlade
  Kantona.' Nothing says 'izuzetno' or 'prvi put', or that the next adoption returns to the Government.
* On the other reading čl. 77 is *lex specialis* and settles the pair for the first act: `settled_if_first_only`.

Modelling choices.
* Both provisions are read as competence norms naming the body that adopts one act (a duty on who adopts it), as in
  BIH-0266. The six months of čl. 77 st. 1 do not touch who adopts and are not modelled.
* Consent is not adoption: an act of the Ministry to which the Government consents is the Ministry's act, and an act the
  Government adopts on a proposal is the Government's.
* Priority: one act (no *posterior*), no clause on priority, the same scope: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih1083

/-- A possible adoption of the 'standardi i normativi' of čl. 17 st. 1. -/
structure Adoption where
  /-- The standards and norms are being adopted. -/
  standardsAdopted : Bool
  /-- It is the first adoption under this law. -/
  first : Bool
  deriving Repr

/-- The body that adopts or proposes an act, or consents to it. -/
inductive Body where
  | government
  | ministry
  | none
  deriving DecidableEq, Repr

/-- The adopting act. -/
structure Act where
  adoptedBy : Body
  proposedBy : Body
  consentBy : Body
  deriving DecidableEq, Repr

/-- How čl. 77 stands to the article it cites. -/
inductive Reading where
  /-- Čl. 77 st. 2 says who adopts the act of the cited article, whenever it is adopted. Taken here. -/
  | sameAct
  /-- Čl. 77 is a special rule for the first adoption only. Not taken. -/
  | firstOnly
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21", article }

/-- Čl. 17 st. 2: "Standarde i normative iz stava (1) ovoga člana donosi Vlada Srednjobosanskog kantona (…) na prijedlog
Ministarstva obrazovanja, nauke, kulture i sporta Srednjobosanskog kantona (…)."

Conditions encoded: the standards are adopted. Compliant: the Government adopts them on the Ministry's proposal. -/
def byGovernment : Norm Adoption Act :=
  { source := src "čl. 17 st. 2"
    enacted := 20170816
    scope := fun s => s.standardsAdopted = true
    deontic := .duty fun _ a => a.adoptedBy = .government ∧ a.proposedBy = .ministry }

/-- Čl. 77 st. 2 with st. 1 tač. a: "Sve provedbene akte iz stava (1) ovoga člana donosi Ministarstvo uz saglasnost Vlade
Kantona"; "a) standarde i normative [stav (2) člana 17. ovoga zakona]".

Conditions encoded: the standards are adopted; on the reading `firstOnly`, for the first time. Compliant: the Ministry
adopts them with the Government's consent. -/
def byMinistry (r : Reading) : Norm Adoption Act :=
  { source := src "čl. 77 st. 2"
    enacted := 20170816
    scope := fun s => s.standardsAdopted = true ∧ (r = .firstOnly → s.first = true)
    deontic := .duty fun _ a => a.adoptedBy = .ministry ∧ a.consentBy = .government }

/-- Witness: the first standards and norms under the law are adopted. -/
def witness : Adoption := { standardsAdopted := true, first := true }

/-- The two collide in the witness on either reading. -/
theorem collide (r : Reading) : Collide byGovernment (byMinistry r) witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => rfl⟩,
    fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.1.symm.trans h2.1)⟩

/-- The witness in words: the standards and norms on which founding, checking and running every preschool institution depend
(čl. 20 st. 6, 26, 32a, 64) are to be adopted. Čl. 17 st. 2 has the Government adopt them, čl. 77 st. 2 the Ministry, and
čl. 77 names the very act of čl. 17 st. 2. One act cannot have both as its author. One law, the same scope, no clause on
priority: genuine. -/
theorem conflict : GenuineConflict byGovernment (byMinistry .sameAct) :=
  ⟨witness, collide .sameAct,
    unsettled_within_act rfl rfl (fun _ => ⟨fun h => ⟨h, fun e => Reading.noConfusion e⟩, fun h => h.1⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken: if čl. 77 governed the first adoption only, it would be the narrower rule and prevail there. -/
theorem settled_if_first_only : Settled (byMinistry .firstOnly) byGovernment :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨⟨true, false⟩, rfl, fun h => Bool.noConfusion (h.2 rfl)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: where no standards are adopted, nothing collides. -/
theorem no_collision_without_adoption (r : Reading) (s : Adoption) (h : s.standardsAdopted = false) :
    ¬ Collide byGovernment (byMinistry r) s := by
  intro ⟨⟨hs, _⟩, _⟩
  have hs' : s.standardsAdopted = true := hs
  rw [h] at hs'
  exact Bool.noConfusion hs'

end BihLaw.Findings.Bih1083
