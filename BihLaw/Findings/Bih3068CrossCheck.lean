import BihLaw.Defeasible

/-!
# BIH-3068, cross-check (MH-2769): one procedure for several foreigners or requests against 'bez spajanja stvari'

Written from the articles, before the first module was opened.

* Zakon o upravnom postupku čl. 118 st. 1: 'Ako se prava ili obaveze stranaka zasnivaju na istom ili sličnom činjeničnom stanju i na istom pravnom
  osnovu i ako je organ koji vodi postupak u pogledu svih predmeta stvarno nadležan, može se pokrenuti i voditi jedan postupak i onda kad je riječ o
  pravima i obavezama više stranaka.' St. 2: 'Pod istim uslovima, jedna ili više stranaka mogu u jednom postupku ostvarivati i više različitih
  zahtjeva.' St. 3: the body gives a separate conclusion on it, open to appeal.
* Zakon o strancima čl. 4 st. 1: to the administrative procedure before the competent bodies under that law 'primjenjuju se odredbe zakona kojim se
  uređuje oblast upravnog postupka BiH, osim ako ovim zakonom nije drugačije propisano'.
* Pravilnik o ulasku i boravku stranaca čl. 4: 'Postupke pokrenute po službenoj dužnosti ili postupke pokrenute po zahtjevu stranke u skladu sa Zakonom
  i ovim Pravilnikom, Služba za poslove sa strancima … vodi bez spajanja stvari u jedan postupak i u svakom postupku donosi pojedinačnu odluku.'

**No clause reconciles them.** Čl. 4 st. 1 of the law on foreigners makes room only for what 'ovim zakonom' provides, and čl. 2 and 3 of the procedure
law only for a special law ('posebnim zakonom', 'zakonom'); the rulebook is neither. The clauses it was issued under (Zakon o strancima čl. 142 st. 1
tač. a to c) leave the ministry 'postupanje' on entry and on residence, and say nothing of departing from the procedure law. The law on foreigners has
one rule of its own on separate treatment, čl. 105 st. 12 (no collective expulsion; the measure 'samo u pojedinačnom slučaju'): an exception below.

**The weak point**: čl. 118 says 'može'. A body that never joins cases breaches neither text (`both_kept_if_never_joined`), so this is a conflict of a
permission with a prohibition. The rulebook takes from the Služba a choice the law gives it case by case, by a conclusion open to appeal, and
from the party the possibility of st. 2.
-/

namespace BihLaw.Findings.Bih3068CrossCheck

/-- The body conducting the procedure. -/
inductive Body where
  | sluzba
  | other
  deriving DecidableEq

/-- What the procedure is about. -/
inductive Matter where
  /-- Entry or residence under the law on foreigners and the rulebook. -/
  | entryOrResidence
  /-- The measure of expulsion (law on foreigners čl. 105). -/
  | expulsion
  /-- Any other administrative matter of the institutions of BiH. -/
  | elsewhere
  deriving DecidableEq

structure Case where
  body : Body
  matter : Matter
  parties : Nat
  requests : Nat
  /-- 'na istom ili sličnom činjeničnom stanju' -/
  sameOrSimilarFacts : Bool
  /-- 'na istom pravnom osnovu' -/
  sameLegalBasis : Bool
  /-- 'u pogledu svih predmeta stvarno nadležan' -/
  competentForAll : Bool

/-- How the cases are conducted. -/
structure Course where
  /-- They are joined in one procedure. -/
  joined : Bool
  /-- An individual decision is made for each. -/
  individualDecisions : Bool

/-- The conditions st. 1 states and st. 2 repeats ('Pod istim uslovima'). -/
def joinable (s : Case) : Prop :=
  s.sameOrSimilarFacts = true ∧ s.sameLegalBasis = true ∧ s.competentForAll = true

def procedureLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku"
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article := article }

/-- Zakon o strancima čl. 4 st. 1 ('osim ako ovim zakonom nije drugačije propisano') with čl. 105 st. 12: 'Zabranjeno je kolektivno protjerivanje
stranaca. Mjera protjerivanja može se izreći samo u pojedinačnom slučaju.' Read widely, in favour of no conflict: no joining for expulsion at all. -/
def expulsionApart : Exception Case where
  source :=
    { jurisdiction := .state, rank := .law, act := "Zakon o strancima"
      gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 4 st. 1; čl. 105 st. 12" }
  holds := fun s => s.matter = .expulsion

/-- Čl. 118 st. 1 and 2, applied to foreigners by čl. 4 st. 1 of the law on foreigners. Conditions: the same or similar facts, the same legal basis,
a body competent for all the cases, and several parties (st. 1) or several requests (st. 2). Allowed: one procedure, however many decisions end it. -/
def oneProcedure : Norm Case Course where
  source := procedureLaw "čl. 118 st. 1 i 2"
  scope := fun s => joinable s ∧ (2 ≤ s.parties ∨ 2 ≤ s.requests)
  exceptions := [expulsionApart]
  deontic := .permission fun _ c => c.joined = true

/-- Rulebook čl. 4. Conditions: the Služba conducts the procedure, ex officio or on request, under the law on foreigners and the rulebook. Expulsion
is a procedure under that law too. Required: no joining, and an individual decision in each procedure. -/
def neverJoined : Norm Case Course where
  source :=
    { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca"
      gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article := "čl. 4" }
  scope := fun s => s.body = .sluzba ∧ s.matter ≠ .elsewhere
  deontic := .duty fun _ c => c.joined = false ∧ c.individualDecisions = true

/-- Two children of one family ask the Služba for temporary residence to join the same parent. -/
def witness : Case :=
  { body := .sluzba, matter := .entryOrResidence, parties := 2, requests := 2
    sameOrSimilarFacts := true, sameLegalBasis := true, competentForAll := true }

/-- St. 2 alone: one foreigner with two requests. -/
def witnessOneParty : Case := { witness with parties := 1 }

theorem unsettled : ¬ Settled oneProcedure neverJoined ∧ ¬ Settled neverJoined oneProcedure :=
  unsettled_of_rank_ne (by simp [oneProcedure, neverJoined, procedureLaw]) (fun h => h) (fun h => h)

/-- They collide in every case of the Služba on entry or residence that meets the conditions of čl. 118, also when each foreigner gets a decision of
their own. -/
theorem collide (s : Case) (hb : s.body = .sluzba) (hm : s.matter = .entryOrResidence) (hj : joinable s)
    (hn : 2 ≤ s.parties ∨ 2 ≤ s.requests) : GenuineConflictAt oneProcedure neverJoined s := by
  refine ⟨⟨⟨⟨hj, hn⟩, ?_⟩, ?_, ⟨true, true⟩, rfl, ?_⟩, unsettled⟩
  · intro e he
    simp only [oneProcedure, List.mem_singleton] at he
    subst he
    simp [expulsionApart, hm]
  · exact Norm.applies_of_no_exceptions rfl ⟨hb, by simp [hm]⟩
  · intro h
    cases h.1

/-- **BIH-3068.** The witness: two children ask the Služba for residence to join the same parent. The facts and the legal basis are the same and the
Služba is competent for both, so čl. 118 st. 1 lets it conduct one procedure; čl. 4 of the rulebook forbids it. -/
theorem conflict : GenuineConflict oneProcedure neverJoined :=
  ⟨witness, collide witness rfl rfl ⟨rfl, rfl, rfl⟩ (Or.inl (Nat.le_refl 2))⟩

/-- St. 2 collides by itself: several requests of one foreigner. -/
theorem conflict_one_party : GenuineConflictAt oneProcedure neverJoined witnessOneParty :=
  collide witnessOneParty rfl rfl ⟨rfl, rfl, rfl⟩ (Or.inr (Nat.le_refl 2))

/-- Control: for expulsion the law on foreigners itself asks for individual treatment, so nothing collides. -/
theorem expulsion_no_conflict (s : Case) (h : s.matter = .expulsion) : ¬ GenuineConflictAt oneProcedure neverJoined s :=
  not_genuine_of_defeated (Or.inl ⟨expulsionApart, by simp [oneProcedure], h⟩)

/-- Control: without the same legal basis čl. 118 does not apply. -/
theorem other_basis_no_conflict (s : Case) (h : s.sameLegalBasis = false) : ¬ GenuineConflictAt oneProcedure neverJoined s := by
  intro hg
  have := hg.1.1.1.1.2.1
  rw [h] at this
  cases this

/-- Control, the weak point: separate procedures with individual decisions keep the rulebook, and čl. 118 orders no joining. -/
theorem both_kept_if_never_joined (s : Case) :
    ∃ c : Course, (c.joined = false ∧ c.individualDecisions = true) ∧ (c.joined = true → joinable s) :=
  ⟨⟨false, true⟩, ⟨rfl, rfl⟩, fun h => by cases h⟩

end BihLaw.Findings.Bih3068CrossCheck
