import BihLaw.Findings.Bih3756

/-!
# BIH-3758: entering a home to fetch a witness who is to be brought to court by force (RS Zakon o krivičnom postupku čl. 128 st. 1) vs entry without a warrant only to catch an offender or to save people and property (Ustav Republike Srpske čl. 24)

Formalized in MH-2479.

**The code**: čl. 128 st. 1 'Овлашћено службено лице може ући у стан и друге просторије без налога и без свједока, по потреби, извршити претресање ако … се у стану или другој просторији налази лице које се по наредби суда треба притворити или
принудно довести …'. Čl. 146 st. 5: a court may order a witness who ignored the summons brought by force ('наредити принудно довођење'); the judicial police carry it out (st. 6), and they are authorised officials (čl. 20 tač. ž). An order of the
prosecutor (čl. 146 st. 6) is no 'наредба суда' and is left out.

**The Constitution**, čl. 24: st. 1 'Stan je nepovrediv.' St. 2 'Zakonom se može propisati da službeno lice na osnovu naloga suda može ući u stan ili druge prostorije protiv volje njihovog držaoca i izvršiti pretres.' St. 3 'Službeno lice može, pod
uslovima utvrđenim zakonom, ući u tuđi stan ili druge prostorije i bez odluke suda izvršiti pretres ako je to neophodno radi hvatanja učinioca krivičnog djela ili radi spasavanja ljudi i imovine.' A witness is no offender and nobody is in danger.

**Readings** (`Reading`):
* `.orderToEnter`, the theorem's: the 'nalog suda' of st. 2 is an order on whose basis a home may be entered. The order to bring a witness names a person and no home, least of all a third person's; the code itself calls this entry one 'без налога'.
* `.anyOrder`: the court's order to bring the witness is a 'nalog suda', and čl. 128 is the law that attaches the entry to it. Then nothing collides (`no_collision_if_any_order`). This is the main objection; the Constitution does not say what the
  order must name.
* `.listForSearch`: st. 3 lists grounds for a search only and leaves a mere entry to the law. Then a mere entry collides with nothing (`no_entry_conflict_if_list_for_search`), but the search that čl. 128 also allows still does
  (`conflict_if_list_for_search`).
-/

namespace BihLaw.Findings.Bih3758

open Bih3756 (zkpSource ustavSource unsettled prevails)

structure Entry where
  /-- a person whom a court has ordered to be brought by force as a witness is in the home -/
  witnessToBeBrought : Bool
  /-- the holder of the home refuses entry -/
  againstWill : Bool
  /-- a court has issued an order to enter or search this home -/
  orderForHome : Bool
  /-- entry is necessary to catch an offender or to save people and property (Constitution čl. 24 st. 3) -/
  catchOrSave : Bool
  deriving Repr

inductive Conduct where
  | stayOut
  | enter
  | enterAndSearch
  deriving Repr, DecidableEq

inductive Reading where
  | orderToEnter
  | anyOrder
  | listForSearch
  deriving Repr, DecidableEq

/-- What the Constitution lets the officer do against the holder's will, on each reading. -/
def Reading.lawful : Reading → Entry → Conduct → Prop
  | .orderToEnter, s, c => c = .stayOut ∨ s.orderForHome = true ∨ s.catchOrSave = true
  | .anyOrder, s, c => c = .stayOut ∨ s.orderForHome = true ∨ s.catchOrSave = true ∨ s.witnessToBeBrought = true
  | .listForSearch, s, c => c ≠ .enterAndSearch ∨ s.orderForHome = true ∨ s.catchOrSave = true

/-- ZKP čl. 128 st. 1 with čl. 146 st. 5 (quoted above): the person to be brought by a court's order is there; no warrant. Allowed: to enter and, as needed, to search. -/
def mayEnter : Norm Entry Conduct :=
  { source := zkpSource "čl. 128 st. 1"
    scope := fun s => s.witnessToBeBrought = true ∧ s.orderForHome = false
    deontic := .permission fun _ c => c ≠ .stayOut }

/-- Constitution čl. 24 st. 1 to 3 (quoted above): a home, against the will of its holder. -/
def inviolable (r : Reading) : Norm Entry Conduct :=
  { source := ustavSource "čl. 24"
    scope := fun s => s.againstWill = true
    deontic := .duty fun s c => r.lawful s c }

/-- The person to be brought is in a friend's flat; the friend refuses entry; no order for the flat; no offender and no danger. -/
def witness : Entry := ⟨true, true, false, false⟩

theorem law_applies : mayEnter.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem const_applies (r : Reading) : (inviolable r).applies witness := Norm.applies_of_no_exceptions rfl rfl

/-- The witness in words: a court orders that a person who ignored a summons as a witness be brought by force. The person is in a friend's flat and the friend refuses entry. ZKP čl. 128 st. 1 lets the judicial police go in without a warrant. The
Constitution keeps the home closed: no court has allowed this home to be entered, and nobody is being caught for an offence or saved. -/
theorem conflict : GenuineConflict mayEnter (inviolable .orderToEnter) :=
  ⟨witness, ⟨law_applies, const_applies _, .enter, fun h => Conduct.noConfusion h,
    fun h => h.elim (fun h => Conduct.noConfusion h) (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h))⟩, unsettled rfl rfl id id⟩

theorem constitution_prevails : Prevails (inviolable .orderToEnter) mayEnter witness :=
  prevails rfl rfl rfl id id (const_applies _) law_applies

/-- If st. 3 lists grounds for a search only, the search that the code also allows still collides. -/
theorem conflict_if_list_for_search : GenuineConflict mayEnter (inviolable .listForSearch) :=
  ⟨witness, ⟨law_applies, const_applies _, .enterAndSearch, fun h => Conduct.noConfusion h,
    fun h => h.elim (fun h => h rfl) (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h))⟩, unsettled rfl rfl id id⟩

/-! ## Controls -/

/-- If the court's order to bring the person is the 'nalog suda' of st. 2, nothing collides. -/
theorem no_collision_if_any_order (s : Entry) : ¬ Collide mayEnter (inviolable .anyOrder) s := by
  rintro ⟨hl, _, c, _, h⟩
  exact h (.inr (.inr (.inr hl.1.1)))

/-- If st. 3 lists grounds for a search only, a mere entry is lawful under both. -/
theorem no_entry_conflict_if_list_for_search (s : Entry) : Reading.lawful .listForSearch s .enter :=
  .inl fun h => Conduct.noConfusion h

end BihLaw.Findings.Bih3758
