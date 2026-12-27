import BihLaw.Defeasible

/-!
# BIH-3758, second formalization (MH-2562)

Written from the claim and the articles alone. A court has ordered that a witness who did not answer the summons be brought
by force (Zakon o krivičnom postupku čl. 146 st. 5). Čl. 128 st. 1 lets an official enter the home where such a person is,
and search it, without a warrant. The Constitution allows entry against the holder's will on a court's order (čl. 24
st. 2), and without a court decision only to catch an offender or to save people and property (st. 3).

The result rests on two readings, each with a control:
* the order to bring the witness is not the 'nalog suda' of čl. 24 st. 2, which is an order to enter the home and search it.
  The law itself calls this entry one 'без налога', and its own warrant must describe the premises (čl. 122 tač. đ). The
  distance is greatest in another person's home, as in the witness case (`no_conflict_if_bringing_order_suffices`);
* 'ako je to neophodno …' in st. 3 limits the entry as well as the search. If it limited only the search, the entry alone
  would be free, and the search for the witness would still collide (`conflict_if_only_search_limited`).

The norms are of different rank, so dates decide nothing and `enacted` is left out.
-/

namespace BihLaw.Findings.Bih3758CrossCheck

/-- Why the official needs to get into the premises. -/
inductive Purpose where
  /-- A witness to be brought by force: 'лице које се по наредби суда треба … принудно довести' -/
  | bringWitness
  /-- 'hvatanja učinioca krivičnog djela' -/
  | catchOffender
  /-- 'spasavanja ljudi i imovine' -/
  | savePeopleOrProperty
  deriving Repr, DecidableEq

/-- An authorised official (the court police execute the order, čl. 146 st. 6, and are such officials, čl. 20 tač. ž)
before a home or other premises. -/
structure Situation where
  purpose : Purpose
  /-- The person is in the premises. -/
  personInside : Bool
  /-- The witness was duly summoned and neither came nor excused the absence (čl. 146 st. 5). -/
  absentWithoutExcuse : Bool
  /-- The court ordered that the witness be brought by force (čl. 146 st. 5). -/
  courtOrderedBringing : Bool
  /-- A court ordered entry into or a search of these premises. -/
  orderForPremises : Bool
  /-- The holder of the premises agrees to the entry. -/
  holderAgrees : Bool
  deriving Repr, DecidableEq

structure Conduct where
  enters : Bool
  searches : Bool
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
извршити претресање … ако се у стану или другој просторији налази лице које се по наредби суда треба притворити или
принудно довести …"; čl. 146 st. 5: "Уколико се свједок не одазове позиву, нити свој изостанак оправда, суд може … наредити
принудно довођење." Only this case of the list is formalized. A prosecutor's order (čl. 146 st. 6) is not 'по наредби
суда'. Whether witnesses to the search are needed is the subject of BIH-3757 and is left out here. -/
def enterToBringWitness : Norm Situation Conduct :=
  { source := lawSource "čl. 128 st. 1; čl. 146 st. 5"
    scope := fun s => s.purpose = .bringWitness ∧ s.personInside = true ∧ s.absentWithoutExcuse = true ∧
      s.courtOrderedBringing = true
    deontic := .permission fun _ c => c.enters = true }

/-- Čl. 24 st. 1: "Stan je nepovrediv."; st. 2: "Zakonom se može propisati da službeno lice na osnovu naloga suda može ući u
stan ili druge prostorije protiv volje njihovog držaoca i izvršiti pretres. …" An entry against the holder's will breaks st. 1
unless st. 2 (a court's order for it) or st. 3 allows it. St. 3 is written as an exception: "Službeno lice može, pod uslovima
utvrđenim zakonom, ući u tuđi stan ili druge prostorije i bez odluke suda izvršiti pretres ako je to neophodno radi
hvatanja učinioca krivičnog djela ili radi spasavanja ljudi i imovine." Its necessity is taken as given wherever the purpose
is one of the two, which only narrows the duty. -/
def homeInviolable : Norm Situation Conduct :=
  { source := constitutionSource "čl. 24 st. 1, 2"
    scope := fun s => s.holderAgrees = false
    exceptions := [{ source := constitutionSource "čl. 24 st. 3"
                     holds := fun s => s.purpose = .catchOffender ∨ s.purpose = .savePeopleOrProperty }]
    deontic := .duty fun s c => c.enters = true ∨ c.searches = true → s.orderForPremises = true }

/-- A witness who ignored the summons stays with a friend; the court has ordered the witness brought, and nobody asked for an
order for the friend's flat. The friend refuses entry. -/
def witness : Situation :=
  { purpose := .bringWitness, personInside := true, absentWithoutExcuse := true, courtOrderedBringing := true
    orderForPremises := false, holderAgrees := false }

def enterAndSearch : Conduct := { enters := true, searches := true }

theorem permission_applies : enterToBringWitness.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem duty_applies : homeInviolable.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he hh
  simp [homeInviolable] at he
  subst he
  exact absurd hh (by decide)

/-- **BIH-3758.** The law lets the court police into the friend's flat to fetch the witness, without a warrant. The Constitution
asks for a court's order for the entry, and its exceptions do not cover a witness, who is neither an offender to be caught nor
a person to be saved. The law ranks below the Constitution, so its special case does not settle the collision. -/
theorem conflict : GenuineConflict enterToBringWitness homeInviolable :=
  ⟨witness, ⟨permission_applies, duty_applies, enterAndSearch, rfl, fun h => absurd (h (Or.inl rfl)) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : Prevails homeInviolable enterToBringWitness witness :=
  (superior_beats_posterior (a := homeInviolable) (b := enterToBringWitness) rfl (by decide) (fun h => h) (fun h => h) duty_applies permission_applies).2

/-- Other reading: the court's order to bring the witness is itself a 'nalog suda' for entering wherever the witness is. -/
def anyCourtOrderSuffices : Norm Situation Conduct :=
  { homeInviolable with
    deontic := .duty fun s c => c.enters = true ∨ c.searches = true →
      s.orderForPremises = true ∨ s.courtOrderedBringing = true }

/-- Control: on that reading nothing collides. -/
theorem no_conflict_if_bringing_order_suffices : ¬ GenuineConflict enterToBringWitness anyCourtOrderSuffices := by
  intro ⟨_, hc, _⟩
  obtain ⟨_, _, hn⟩ := hc.2.2
  exact hn fun _ => Or.inr hc.1.1.2.2.2

/-- Other reading: st. 3 leaves entry to the law and limits only the search without a court decision. -/
def onlySearchLimited : Norm Situation Conduct :=
  { homeInviolable with deontic := .duty fun s c => c.searches = true → s.orderForPremises = true }

/-- The permission as far as it covers a search of the premises for the witness ('по потреби, извршити претресање'). -/
def searchForWitness : Norm Situation Conduct :=
  { enterToBringWitness with deontic := .permission fun _ c => c.enters = true ∧ c.searches = true }

/-- On that reading the search for the witness still collides. -/
theorem conflict_if_only_search_limited : GenuineConflict searchForWitness onlySearchLimited :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, duty_applies, enterAndSearch, ⟨rfl, rfl⟩,
      fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if an entry that meets čl. 8 st. 2 of the European Convention (`ok`) were by čl. 49 st. 5 and 6 of the
Constitution outside čl. 24, nothing would collide where it does. That clause does not say so. -/
theorem no_genuine_conflict_if_convention_suffices (ok : Situation → Prop) (s : Situation) (h : ok s) :
    ¬ GenuineConflictAt enterToBringWitness
      { homeInviolable with exceptions := [{ source := constitutionSource "čl. 49 st. 5, 6", holds := ok }] } s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih3758CrossCheck
