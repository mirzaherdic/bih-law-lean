import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1084: conditions and manner of financing compulsory preschool education in Srednjobosanski kanton: set by criteria the Government adopts on the Ministry's proposal (Zakon o predškolskom odgoju i obrazovanju čl. 18 st. 3) vs set by a rulebook the Ministry adopts with the Government's consent (čl. 77 st. 1 tač. b, st. 2)

Zakon o predškolskom odgoju i obrazovanju (Službene novine Srednjobosanskog kantona 10/17, in force 16 August 2017, with
11/21 applied in the corpus; 11/21 changes none of these articles). Formalized in MH-923.

The provisions.
* Čl. 18 st. 3: 'Uvjeti i načini finansiranja obaveznoga predškolskoga odgoja i obrazovanja utvrđuju se kriterijima koje
  donosi Vlada Kantona na prijedlog Ministarstva.'
* Čl. 77 st. 1: 'Ministarstvo će u roku od šest mjeseci od dana stupanja na snagu ovoga zakona donijeti: … b) pravilnik o
  uvjetima i načinu finansiranja obaveznog predškolskog odgoja i obrazovanja [stav (3) člana 18. ovoga zakona]'. St. 2:
  'Sve provedbene akte iz stava (1) ovoga člana donosi Ministarstvo uz saglasnost Vlade Kantona.'

Is čl. 77 a special rule for the first adoption? Not taken.
* St. 1 lists acts by the article that provides for each ('[stav (2) člana 17. ovoga zakona]', '[stav (3) člana 18. ovoga
  zakona]', …). For tač. c, d, e and f the cited article itself names the Ministry (čl. 28 st. 4, 55 st. 9, 63 st. 3, 35
  st. 4; the numbers printed in d and e are one too low, corpus `meta.json`). So the list repeats who adopts each act and
  adds a time limit; it does not move a competence for one occasion.
* St. 2 is worded without a time: 'Sve provedbene akte iz stava (1) ovoga člana donosi Ministarstvo uz saglasnost Vlade
  Kantona.' Nothing says 'izuzetno' or 'prvi put', or that the next adoption returns to the Government.
* On the other reading čl. 77 is *lex specialis* and settles the pair for the first act: `settled_if_first_only`.

One act or two? 'Kriteriji' and 'pravilnik' are different names. They are read as one act: tač. b gives the rulebook the very
subject čl. 18 st. 3 gives the criteria ('uvjeti i način(i) finansiranja' of the compulsory programme) and cites čl. 18
st. 3, which provides for no other act, as its basis; no provision speaks of a rulebook carrying out the criteria. If they
were two acts, both could be adopted and nothing would collide: `no_collision_if_two_acts`.

Modelling choices.
* Both provisions are read as competence norms naming the body that adopts the act (a duty on who adopts it), as in
  BIH-0267. The six months of čl. 77 st. 1 do not touch who adopts and are not modelled.
* Conduct: the act that sets the conditions and manner of financing, and a second act beside it, which matters only on the
  two-acts reading.
* Consent is not adoption, and a proposal is not adoption.
* Priority: one act (no *posterior*), no clause on priority, the same scope: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih1084

/-- A possible regulation of the financing of compulsory preschool education. -/
structure Regulation where
  /-- 'Uvjeti i načini finansiranja obaveznoga predškolskoga odgoja i obrazovanja' are being laid down. -/
  financingSet : Bool
  /-- For the first time under this law. -/
  first : Bool
  deriving Repr

/-- The body that adopts or proposes an act, or consents to it. -/
inductive Body where
  | government
  | ministry
  | none
  deriving DecidableEq, Repr

/-- An act: who adopts it, on whose proposal, with whose consent. -/
structure Act where
  adoptedBy : Body
  proposedBy : Body
  consentBy : Body
  deriving DecidableEq, Repr

/-- What is adopted. -/
structure Conduct where
  /-- The act that lays down the conditions and manner of financing. -/
  main : Act
  /-- A further act beside it, if the rulebook is one. -/
  second : Act
  deriving DecidableEq, Repr

/-- How čl. 77 stands to the article it cites. -/
inductive Reading where
  /-- Čl. 77 st. 2 says who adopts the act of the cited article, whenever it is adopted. Taken here. -/
  | sameAct
  /-- Čl. 77 is a special rule for the first adoption only. Not taken. -/
  | firstOnly
  deriving DecidableEq, Repr

/-- Whether the 'pravilnik' of čl. 77 st. 1 tač. b is the act čl. 18 st. 3 calls 'kriteriji'. -/
inductive Acts where
  /-- One act under two names. Taken here. -/
  | one
  /-- The rulebook is a second act beside the criteria. Not taken. -/
  | two
  deriving DecidableEq, Repr

/-- The act the rulebook of čl. 77 st. 1 tač. b is. -/
def rulebook : Acts → Conduct → Act
  | .one, c => c.main
  | .two, c => c.second

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21", article }

/-- Čl. 18 st. 3: "Uvjeti i načini finansiranja obaveznoga predškolskoga odgoja i obrazovanja utvrđuju se kriterijima koje
donosi Vlada Kantona na prijedlog Ministarstva."

Conditions encoded: the financing is laid down. Compliant: the Government adopts the act on the Ministry's proposal. -/
def byGovernment : Norm Regulation Conduct :=
  { source := src "čl. 18 st. 3"
    enacted := 20170816
    scope := fun s => s.financingSet = true
    deontic := .duty fun _ c => c.main.adoptedBy = .government ∧ c.main.proposedBy = .ministry }

/-- Čl. 77 st. 2 with st. 1 tač. b: "Sve provedbene akte iz stava (1) ovoga člana donosi Ministarstvo uz saglasnost Vlade
Kantona"; "b) pravilnik o uvjetima i načinu finansiranja obaveznog predškolskog odgoja i obrazovanja [stav (3) člana 18.
ovoga zakona]".

Conditions encoded: the financing is laid down; on the reading `firstOnly`, for the first time. Compliant: the Ministry
adopts the rulebook with the Government's consent. -/
def byMinistry (r : Reading) (n : Acts) : Norm Regulation Conduct :=
  { source := src "čl. 77 st. 2"
    enacted := 20170816
    scope := fun s => s.financingSet = true ∧ (r = .firstOnly → s.first = true)
    deontic := .duty fun _ c => (rulebook n c).adoptedBy = .ministry ∧ (rulebook n c).consentBy = .government }

/-- Witness: the financing of the compulsory programme is laid down for the first time under the law. -/
def witness : Regulation := { financingSet := true, first := true }

/-- Read as one act, the two collide in the witness whether or not čl. 77 is limited to the first adoption. -/
theorem collide (r : Reading) : Collide byGovernment (byMinistry r .one) witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => rfl⟩,
    fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.1.symm.trans h2.1)⟩

/-- The witness in words: the conditions and manner of financing the compulsory programme, which the Ministry must finance
(čl. 67 tač. b), are to be laid down. Čl. 18 st. 3 has the Government adopt the act, čl. 77 st. 2 the Ministry, citing
čl. 18 st. 3 for it. One act cannot have both as its author. One law, the same scope, no clause on priority: genuine. -/
theorem conflict : GenuineConflict byGovernment (byMinistry .sameAct .one) :=
  ⟨witness, collide .sameAct,
    unsettled_within_act rfl rfl (fun _ => ⟨fun h => ⟨h, fun e => Reading.noConfusion e⟩, fun h => h.1⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A reading not taken: if čl. 77 governed the first adoption only, it would be the narrower rule and prevail there. -/
theorem settled_if_first_only (n : Acts) : Settled (byMinistry .firstOnly n) byGovernment :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨⟨true, false⟩, rfl, fun h => Bool.noConfusion (h.2 rfl)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The other reading not taken: criteria of the Government and a rulebook of the Ministry beside them meet both. -/
theorem no_collision_if_two_acts (r : Reading) (s : Regulation) : ¬ Collide byGovernment (byMinistry r .two) s :=
  fun ⟨_, _, h⟩ => h ⟨⟨.government, .ministry, .none⟩, ⟨.ministry, .none, .government⟩⟩ ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩

/-- Control: where the financing is not being laid down, nothing collides. -/
theorem no_collision_without_regulation (r : Reading) (n : Acts) (s : Regulation) (h : s.financingSet = false) :
    ¬ Collide byGovernment (byMinistry r n) s := by
  intro ⟨⟨hs, _⟩, _⟩
  have hs' : s.financingSet = true := hs
  rw [h] at hs'
  exact Bool.noConfusion hs'

end BihLaw.Findings.Bih1084
