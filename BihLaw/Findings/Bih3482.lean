import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3482: final customer who steals electricity worth 10,000 to 50,000 KM: one to five years (čl. 225 st. 2) vs six months to five years (čl. 225 st. 4)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2470.

The law: 'Ko suprotno važećim propisima priključi …, troši električnu ili toplotnu energiju ili prirodni gas bez propisanih mjernih uređaja ili mimo njih ili na neki drugi način neovlašteno koristi
električnu ili toplotnu energiju ili prirodni gas …' (čl. 225 st. 1). 'Ako je učinilac djela iz stava 1. ovog člana krajnji kupac, kazniće se kaznom zatvora od jedne do pet godina i novčanom kaznom.' (st. 2). 'Ako
vrijednost ukradene električne energije, toplotne energije ili prirodnog gasa prelazi iznos od 10.000 KM, učinilac će se kazniti kaznom zatvora od šest mjeseci do pet godina i novčanom kaznom, a ako prelazi
50.000 KM, kaznom zatvora od dvije do osam godina i novčanom kaznom.' (st. 4).

Modelling choices.
* St. 4 does not say whose act it grades: it speaks of the energy and of 'učinilac', so also of a final customer. It is not confined to st. 1, unlike st. 2, 3 and 5.
* The conditions cross: who the thief is, and how much was taken. Specialis does not order them. The article has no word on a case that meets both.
* Up to 50,000 KM st. 4 has the lower floor (`conflict`), above it the higher ceiling (`conflict_above_50000`).
* Readings that would remove the first case: st. 2 prevails, having the higher floor (`no_collision_if_customer_prevails`), or both grounds count and the court must stay within both bands
  (`compatible_if_both_bind`). The second reading does not remove the case above 50,000 KM: it would leave two to five years, less than a stranger's ceiling for the same amount. None is written.
* The perpetrator is a natural person. For a legal person st. 6 has a fine of its own, for the acts of st. 1 and 2.
* The fine beside the prison sentence is the same in both and left out.
* Conduct: the main punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission to choose within it, the other
  the duty to stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 53, 54 st. 1 tač. 6) can lower the floor of one year to three months. It is written into st. 2 and the witness of `conflict` has no mitigating circumstances. The sentence of `conflict_above_50000` is above a
  ceiling, which mitigation does not lift. One continuous taking, so čl. 57 (a continued offence) does not reach it.
-/

namespace BihLaw.Findings.Bih3482

/-- Conduct: the main punishment determined for the act; prison in months. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months. -/
def prisonBand (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- A natural person takes electricity, heat or gas. -/
structure Case where
  /-- In one of the ways of st. 1. -/
  unlawfulUse : Bool
  /-- The person is a final customer ('krajnji kupac', st. 2). -/
  finalCustomer : Bool
  /-- The value of the energy taken, in KM (st. 4). -/
  value : Nat
  /-- The court finds grounds to mitigate (čl. 53). -/
  mitigated : Bool

/-- St. 2: the court must stay within one to five years (with mitigation from three months, čl. 54 st. 1 tač. 6). -/
def customer : Norm Case Punishment :=
  { source := kzSource "čl. 225 st. 2"
    scope := fun s => s.unlawfulUse = true ∧ s.finalCustomer = true
    deontic := .duty fun s p => prisonBand (if s.mitigated then 3 else 12) 60 p }

/-- St. 4, over 10,000 and up to 50,000 KM: the court may impose six months to five years. -/
def middleValue : Norm Case Punishment :=
  { source := kzSource "čl. 225 st. 4"
    scope := fun s => s.unlawfulUse = true ∧ 10000 < s.value ∧ s.value ≤ 50000
    deontic := .permission fun _ p => prisonBand 6 60 p }

/-- St. 4, over 50,000 KM: the court may impose two to eight years. -/
def highValue : Norm Case Punishment :=
  { source := kzSource "čl. 225 st. 4"
    scope := fun s => s.unlawfulUse = true ∧ 50000 < s.value
    deontic := .permission fun _ p => prisonBand 24 96 p }

/-- Witness: the owner of a house, a final customer, takes 20,000 KM of electricity past the meter; no mitigating circumstances. -/
def witness : Case := { unlawfulUse := true, finalCustomer := true, value := 20000, mitigated := false }

/-- The same with 60,000 KM. -/
def large : Case := { witness with value := 60000 }

/-- A final customer who takes 1,000 KM: st. 2 only. -/
def small : Case := { witness with value := 1000 }

/-- The witness in words: a householder supplied as a final customer runs a line past the meter and takes 20,000 KM of electricity. St. 2 asks at least a year because of who they are; st. 4 is content with six months because of the
value. Eight months are allowed by st. 4 and forbidden by st. 2. -/
theorem conflict : GenuineConflict middleValue customer :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .prison 8, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with finalCustomer := false }) ⟨rfl, by decide, by decide⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := small) ⟨rfl, rfl⟩ (fun h => absurd h.2.1 (by decide))) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- With 60,000 KM: seven years are allowed by st. 4 and above the ceiling of st. 2, whether or not there are mitigating circumstances. -/
theorem conflict_above_50000 : GenuineConflict highValue customer :=
  ⟨large,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .prison 84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { large with finalCustomer := false }) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := small) ⟨rfl, rfl⟩ (fun h => absurd h.2 (by decide))) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- St. 4 up to 50,000 KM if it left final customers to st. 2. -/
def middleIfCustomerPrevails : Norm Case Punishment :=
  { middleValue with exceptions := [{ source := kzSource "čl. 225 st. 2", holds := customer.scope }] }

theorem no_collision_if_customer_prevails (s : Case) : ¬ Collide middleIfCustomerPrevails customer s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- St. 2 if the value took every case that st. 4 describes. -/
def customerIfValuePrevails : Norm Case Punishment :=
  { customer with exceptions := [{ source := kzSource "čl. 225 st. 4", holds := fun s => middleValue.scope s ∨ highValue.scope s }] }

theorem no_collision_if_value_prevails (s : Case) :
    ¬ Collide middleValue customerIfValuePrevails s ∧ ¬ Collide highValue customerIfValuePrevails s :=
  ⟨fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) (Or.inl h.1.1), fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) (Or.inr h.1.1)⟩

/-- If both paragraphs were only limits, both could be kept: two years meet st. 2 and either band of st. 4. -/
theorem compatible_if_both_bind :
    prisonBand 12 60 (.prison 24) ∧ prisonBand 6 60 (.prison 24) ∧ prisonBand 24 96 (.prison 24) := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_, ?_⟩ <;> decide

end BihLaw.Findings.Bih3482
