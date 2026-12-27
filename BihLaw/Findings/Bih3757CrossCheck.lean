import BihLaw.Defeasible

/-!
# BIH-3757, second formalization (MH-2562)

Written from the claim and the articles alone. The criminal procedure law of Republika Srpska lets an official search a
home without a warrant and without witnesses in listed cases (čl. 128 st. 1). The Constitution says that a search is made in
the presence of two witnesses (čl. 24 st. 2, second sentence) and, for listed purposes, allows a search without a court
decision (st. 3).

The result rests on reading the sentence on witnesses as a rule for every search of a home: it speaks of 'Pretres' without
limit, and st. 3 sets aside the court decision alone. The sentence stands in the paragraph on searches under a court order,
and st. 3 leaves its conditions to a law, so the other reading is possible: `no_conflict_if_only_under_order` shows that
nothing collides on it. The norms are of different rank, so dates decide nothing and `enacted` is left out.
-/

namespace BihLaw.Findings.Bih3757CrossCheck

/-- The cases of čl. 128 st. 1. -/
inductive Ground where
  /-- 'ако станар тог стана то жели' -/
  | tenantWishes
  /-- 'ако неко зове у помоћ' -/
  | callForHelp
  /-- 'ако је потребно ухватити учиниоца кривичног дјела који је затечен на дјелу' -/
  | offenderCaughtInTheAct
  /-- 'ради безбједности људи и имовине' -/
  | safetyOfPeopleAndProperty
  /-- 'лице које се по наредби суда треба притворити или принудно довести' -/
  | personToBeDetainedOrBrought
  /-- 'или које се ту склонило од гоњења' -/
  | personHidingFromProsecution
  /-- None of them. -/
  | none
  deriving Repr, DecidableEq

/-- An authorised official ('овлашћено службено лице', čl. 20 tač. ž) at a home or other premises. -/
structure Situation where
  ground : Ground
  /-- A search is needed ('по потреби'). -/
  searchNeeded : Bool
  /-- The search is made on a court's order (čl. 117 to 124). -/
  courtOrder : Bool
  /-- The holder agrees ('protiv volje njihovog držaoca' is not met). -/
  holderAgrees : Bool
  deriving Repr, DecidableEq

structure Conduct where
  searches : Bool
  witnessesPresent : Nat
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске"
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21"
    article := article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05"
    article := article }

/-- Čl. 128 st. 1: "Овлашћено службено лице може ући у стан и друге просторије без налога и без свједока, по потреби,
извршити претресање ако станар тог стана то жели, ако неко зове у помоћ, ако је потребно ухватити учиниоца кривичног
дјела који је затечен на дјелу или ради безбједности људи и имовине, ако се у стану или другој просторији налази лице
које се по наредби суда треба притворити или принудно довести или које се ту склонило од гоњења." That 'без свједока' goes
with the search, too, is confirmed by st. 3 ('Након извршења претресања, без наредбе за претресање и без свједока').
Čl. 124 st. 4 (two adult citizens) is a rule for carrying out a warrant. -/
def searchWithoutWitnesses : Norm Situation Conduct :=
  { source := lawSource "čl. 128 st. 1"
    scope := fun s => s.ground ≠ .none ∧ s.searchNeeded = true ∧ s.courtOrder = false
    deontic := .permission fun _ c => c.searches = true }

/-- Čl. 24 st. 2: "Zakonom se može propisati da službeno lice na osnovu naloga suda može ući u stan ili druge prostorije
protiv volje njihovog držaoca i izvršiti pretres. Pretres se vrši u prisustvu dva svjedoka."; st. 3: "Službeno lice može, pod
uslovima utvrđenim zakonom, ući u tuđi stan ili druge prostorije i bez odluke suda izvršiti pretres ako je to neophodno
radi hvatanja učinioca krivičnog djela ili radi spasavanja ljudi i imovine." St. 3 dispenses with 'odluke suda' and says
nothing of witnesses. A search the holder agrees to is left out, as the paragraph speaks of entry against the holder's
will. -/
def twoWitnesses : Norm Situation Conduct :=
  { source := constitutionSource "čl. 24 st. 2"
    scope := fun s => s.holderAgrees = false
    deontic := .duty fun _ c => c.searches = true → 2 ≤ c.witnessesPresent }

/-- A man seen committing a robbery runs into another person's flat; the police follow and must search it for him. -/
def witness : Situation :=
  { ground := .offenderCaughtInTheAct, searchNeeded := true, courtOrder := false, holderAgrees := false }

def searchAlone : Conduct := { searches := true, witnessesPresent := 0 }

/-- The norms collide in every case of čl. 128 st. 1 in which the holder does not agree. -/
theorem collide_in_every_case (s : Situation) (hg : s.ground ≠ .none) (hn : s.searchNeeded = true)
    (ho : s.courtOrder = false) (hw : s.holderAgrees = false) : Collide searchWithoutWitnesses twoWitnesses s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hg, hn, ho⟩, Norm.applies_of_no_exceptions rfl hw, searchAlone, rfl,
    fun h => absurd (h rfl) (by decide)⟩

/-- **BIH-3757.** An offender caught in the act hides in a flat. The Constitution itself allows a search without a court
decision there (st. 3), but with two witnesses; the law allows it without any. The law ranks below the Constitution, so
its narrower case does not settle the collision. -/
theorem conflict : GenuineConflict searchWithoutWitnesses twoWitnesses :=
  ⟨witness, collide_in_every_case witness (by decide) rfl rfl rfl,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : Prevails twoWitnesses searchWithoutWitnesses witness :=
  (superior_beats_posterior (a := twoWitnesses) (b := searchWithoutWitnesses) rfl (by decide) (fun h => h) (fun h => h)
    (collide_in_every_case witness (by decide) rfl rfl rfl).2.1 (collide_in_every_case witness (by decide) rfl rfl rfl).1).2

/-- Other reading: the sentence on witnesses covers only the searches of its own paragraph, on a court's order. -/
def twoWitnessesUnderOrder : Norm Situation Conduct :=
  { twoWitnesses with scope := fun s => s.holderAgrees = false ∧ s.courtOrder = true }

/-- Control: on that reading no situation falls under both norms. -/
theorem no_conflict_if_only_under_order : ¬ GenuineConflict searchWithoutWitnesses twoWitnessesUnderOrder := by
  intro ⟨s, hc, _⟩
  have h1 : s.courtOrder = false := hc.1.1.2.2
  have h2 : s.courtOrder = true := hc.2.1.1.2
  rw [h1] at h2; cases h2

/-- Control: if a search that meets čl. 8 st. 2 of the European Convention (`ok`) were by čl. 49 st. 5 and 6 of the
Constitution outside the rule on witnesses, nothing would collide where it does. That clause does not say so. -/
theorem no_genuine_conflict_if_convention_suffices (ok : Situation → Prop) (s : Situation) (h : ok s) :
    ¬ GenuineConflictAt searchWithoutWitnesses
      { twoWitnesses with exceptions := [{ source := constitutionSource "čl. 49 st. 5, 6", holds := ok }] } s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih3757CrossCheck
