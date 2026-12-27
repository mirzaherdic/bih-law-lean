import BihLaw.Findings.Bih3591

/-!
# BIH-3598: where an entrepreneur with shop and home in different municipalities pays contributions: by the seat (RS Zakon o doprinosima čl. 26 st. 1) vs by the residence (čl. 26 st. 4)

Formalized in MH-2441. Source: `BihLaw/Findings/Bih3591.lean`.

* čl. 26 st. 1: 'Uplata doprinosa vrši se prema sjedištu uplatioca doprinosa koje se nalazi u Republici …'
* čl. 26 st. 4: 'Fizička lica koja su u smislu ovog zakona uplatioci doprinosa, uplatu doprinosa vrše prema mjestu prebivališta.'
* čl. 17: 'Uplatilac doprinosa u smislu ovog zakona je isplatilac prihoda (primanja) …', so the natural person who employs is one.

**A natural person can have a 'sjedište'.** The law says so itself: 'pravnog ili fizičkog lica sa sjedištem u drugom entitetu, distriktu ili državi' (čl. 3 st. 1 tač. 1). Zakon o poreskom postupku
Republike Srpske čl. 34 st. 1 and 3 registers a natural person with an independent activity at the 'mjesto poslovanja u registrovanom sjedištu poreskog obveznika'.

**Neither paragraph gives way.** St. 5 is worded 'Izuzetno od st. 1, 2. i 3.'; st. 4 has no such word. The conditions cross: companies fall under st. 1 alone, natural persons without a seat (farmers, hosts and others
who pay for themselves, čl. 18; a household that employs) under st. 4 alone. Two readings would order them, and the text decides for neither: st. 1 as the rule for all payers
(`settled_if_seat_rule_covers_all`), st. 4 as the rule for payers without a seat only (`no_conflict_if_residence_only_without_seat`).
-/

namespace BihLaw.Findings.Bih3598

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih3591

/-- A municipality or city of RS, by its number. -/
abbrev Municipality := Nat

/-- A payer of contributions, not an institution or public company of BiH (st. 5), and not paying for insured persons from Brčko (st. 3). -/
structure Payer where
  naturalPerson : Bool
  /-- where the seat in RS is, if there is one -/
  seat : Option Municipality
  /-- where a natural person resides -/
  home : Municipality
  deriving Repr

/-- Čl. 26 st. 1, first part. Conditions: the payer's seat is in the Republic. The payment is made by that place. -/
def st1 : Norm Payer Municipality :=
  { source := zd "čl. 26 st. 1", scope := fun p => p.seat ≠ none, deontic := .duty fun p m => p.seat = some m }

/-- Čl. 26 st. 4. Conditions: the payer is a natural person. The payment is made by their residence. -/
def st4 : Norm Payer Municipality :=
  { source := zd "čl. 26 st. 4", scope := fun p => p.naturalPerson = true, deontic := .duty fun p m => m = p.home }

/-- A baker with a shop in one municipality (1) and a home in another (2). -/
def baker : Payer := { naturalPerson := true, seat := some 1, home := 2 }

/-- Every natural person with seat and home in two municipalities is such a case. -/
theorem collide_of_ne (p : Payer) (m : Municipality) (hn : p.naturalPerson = true) (hs : p.seat = some m) (hne : m ≠ p.home) : Collide st1 st4 p := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl hn, ?_⟩
  · intro h
    exact Option.noConfusion (h.symm.trans hs)
  · intro (c : Nat) ⟨h, h'⟩
    have h1 : p.seat = some c := h
    have h2 : c = p.home := h'
    exact hne ((Option.some.inj (hs.symm.trans h1)).trans h2)

/-- The witness in words: a baker with a registered shop in Prijedor lives in Banja Luka and pays the contributions of two employees. St. 1 has them paid by the seat, Prijedor; st. 4, since the payer is a
natural person, by the residence, Banja Luka. One payment cannot be made by both. -/
theorem conflict : GenuineConflict st1 st4 :=
  genuine_of_one_act (collide_of_ne baker 1 rfl rfl (by decide)) rfl
    (t₁ := { baker with naturalPerson := false }) (t₂ := { baker with seat := none })
    (fun h => Option.noConfusion h) (fun h => Bool.noConfusion h) rfl (fun h => h rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: with shop and home in one municipality nothing collides. -/
theorem no_collision_if_same_place (p : Payer) (h : p.seat = some p.home) : ¬ Collide st1 st4 p :=
  fun hc => hc.2.2 p.home ⟨h, rfl⟩

/-- St. 1 read as the rule for every payer. -/
def st1All : Norm Payer Municipality := { st1 with scope := fun _ => True }

/-- Control: then st. 4 is the narrower rule and prevails. -/
theorem settled_if_seat_rule_covers_all : Settled st4 st1All :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { baker with naturalPerson := false }, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 4 read as the rule for natural persons without a seat. -/
def st4NoSeat : Norm Payer Municipality := { st4 with scope := fun p => p.naturalPerson = true ∧ p.seat = none }

/-- Control: then nobody is under both. -/
theorem no_conflict_if_residence_only_without_seat : ¬ GenuineConflict st1 st4NoSeat :=
  fun ⟨_, hc, _⟩ => hc.1.1 hc.2.1.1.2

end BihLaw.Findings.Bih3598
