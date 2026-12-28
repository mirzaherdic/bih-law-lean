import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3657: a person responsible for a company's taxes moves its money so that a declared tax of over 200.000 KM cannot be collected: at least three years (Brčko Krivični zakon čl. 267a st. 3) vs a fine or up to three years (čl. 269)

The Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20, consolidated text, with 3/24 and 14/24 applied in corpus/).
Formalized in MH-2653.

The law: 'Ko prenosom ili otuđenjem imovine, gašenjem privrednog subjekta ili na drugi način onemogući naplatu prijavljenog poreza propisanog poreznim zakonodavstvom Brčko
distrikta, a iznos obaveze čije se plaćanje izbjegava prelazi 50.000 KM, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 267a st. 1). 'Ko izvrši djelo iz
stava 1 ovog člana, a iznos poreza čije se plaćanje izbjegava prelazi 200.000 KM, kaznit će se kaznom zatvora najmanje tri godine.' (st. 3). 'Odgovorno lice u pravnom licu
koje je po poreznom zakonodavstvu u Brčko distriktu lično odgovorno za porezne obaveze pravnog lica, a koje je odobrilo izdvajanje sredstava pravnog lica u druge svrhe, a ne
za plaćanje porezne obaveze pravnog lica, pa je time prouzrokovana nesposobnost pravnog lica za pravovremeno podmirenje porezne obaveze, kaznit će se novčanom kaznom ili
kaznom zatvora do tri godine.' (čl. 269).

Modelling choices.
* 'Lično odgovorno': Zakon o Poreznoj upravi Brčko distrikta (11/20) čl. 32 st. 1 makes the responsible person liable who 'nakon prijema poreznog akta dozvolilo trošenje
  sredstava pravnog lica, u bilo koje druge svrhe'; the tax return is a 'porezni akt' (čl. 2 tač. m). The witness approves the transfer after the return.
* Čl. 269 has no amount and asks for no declared tax, and an inability to pay 'pravovremeno' is enough: the tax may still be collected later. Čl. 267a reaches anyone, by
  any means, but only a declared tax that can no longer be collected. The conditions cross.
* The rule that a special offence displaces the whole general article where every case of it is a case of st. 1 (method file below) does not reach this pair: čl. 269 has
  cases outside čl. 267a st. 1 (`not_narrower_than_basic`). If only the cases of a declared tax over 200.000 KM that cannot be collected were compared, čl. 269
  would be the narrower and prevail: `settled_if_compared_in_part`. Not taken: nothing in čl. 269 divides it so.
* If čl. 269 spoke only of a payment that is late but can still be collected, nothing would collide: `no_collision_if_only_late`. Not taken: whoever can never pay cannot pay in time.
* St. 2 (one to ten years) prints its threshold as '100.0000 KM'. So st. 3 is used; for st. 2 the conflict holds with any threshold below 200.000 KM: `conflict_second`.
* Čl. 267a st. 4 lets the court release an offender who pays; the witness has not paid.
* Conduct: the punishment the court determines for the act. A band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within it, the other the duty to
  stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling. Prison lasts from 30 days, written as one month, to
  20 years (čl. 43 st. 1); terms counted in days are not modelled.
* St. 3 names no upper limit: the general one of 20 years.
* One offence described twice (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act"): the same person by the same decision keeps the same tax
  from the same treasury, and both articles stand among the tax offences. Were they two: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence; the conditions cross, so specialis does not
  order them either.
-/

namespace BihLaw.Findings.Bih3657

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- One decision about property of a legal person that owes a tax laid down by the tax legislation of the District. Amounts in KM. -/
structure Case where
  /-- The tax was declared ('prijavljenog poreza', čl. 267a st. 1). -/
  declared : Bool
  /-- By moving property or in another way the offender makes its collection impossible (čl. 267a st. 1). -/
  collectionImpossible : Bool
  /-- The amount of the tax whose payment is avoided. -/
  amount : Nat
  /-- The offender is a responsible person in the legal person (čl. 2 st. 5). -/
  responsiblePerson : Bool
  /-- By tax legislation the offender is personally responsible for its tax obligations (čl. 269). -/
  personallyLiable : Bool
  /-- The offender approved that its funds go to other purposes and not to the tax (čl. 269). -/
  approvedOtherPurpose : Bool
  /-- That caused the legal person's inability to settle the tax in time (čl. 269). -/
  unableInTime : Bool
  deriving Repr

/-- The act of čl. 267a st. 1 with a tax above `t`. -/
def Evades (t : Nat) (s : Case) : Prop := s.declared = true ∧ s.collectionImpossible = true ∧ t < s.amount

/-- Čl. 267a st. 3, quoted above. The court may impose three to 20 years. -/
def uncollectable : Norm Case Punishment :=
  { source := kzSource "čl. 267a st. 3"
    scope := Evades 200000
    deontic := .permission fun _ p => prisonFromTo 36 240 p }

/-- Čl. 269, quoted above. The court must stay within a fine or three years. -/
def allocation : Norm Case Punishment :=
  { source := kzSource "čl. 269"
    scope := fun s => s.responsiblePerson = true ∧ s.personallyLiable = true ∧ s.approvedOtherPurpose = true ∧ s.unableInTime = true
    deontic := .duty fun _ p => fineOrPrisonTo 36 p }

/-- Witness: after the return for 250.000 KM of tax the director has all the company's money transferred to a sister firm; nothing is left to collect. -/
def witness : Case :=
  { declared := true, collectionImpossible := true, amount := 250000, responsiblePerson := true, personallyLiable := true,
    approvedOtherPurpose := true, unableInTime := true }

/-- An owner without any function in the company empties it: čl. 267a only. -/
def outsider : Case := { witness with responsiblePerson := false, personallyLiable := false, approvedOtherPurpose := false }

/-- The money for a tax not declared goes to suppliers; the tax is paid late: čl. 269 only. -/
def latePayment : Case := { witness with declared := false, collectionImpossible := false }

theorem not_narrower : ¬ MoreSpecific uncollectable allocation ∧ ¬ MoreSpecific allocation uncollectable :=
  ⟨not_moreSpecific_of (t := outsider) ⟨rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.1),
    not_moreSpecific_of (t := latePayment) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1)⟩

/-- The witness in words: the director of a company files its return for 250.000 KM of tax and then approves the transfer of all its money to a sister firm. The declared tax
can no longer be collected (čl. 267a st. 1, 3), and the company cannot pay it in time because the person responsible for its taxes sent the money elsewhere (čl. 269). Five
years of prison are allowed by the first and above the ceiling of the second. -/
theorem conflict : GenuineConflict uncollectable allocation :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      .prison 60, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other way round -/

/-- Čl. 269 as what the court may impose. -/
def allocationMay : Norm Case Punishment := { allocation with deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 267a st. 3 as the band the court must keep. Mitigation brings its floor to one year of prison (čl. 51 st. 1 tač. b), never to a fine. -/
def uncollectableMust : Norm Case Punishment := { uncollectable with deontic := .duty fun _ p => prisonFromTo 12 240 p }

/-- A fine is allowed by čl. 269 and never by čl. 267a st. 3, even with mitigation. -/
theorem conflict_fine : GenuineConflict allocationMay uncollectableMust :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.2 not_narrower.1
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## St. 2, whose threshold is printed '100.0000 KM' -/

/-- Čl. 267a st. 2 with the threshold `t`: 'kaznom zatvora od jedne do deset godina'. St. 3 takes the cases above 200.000 KM. -/
def second (t : Nat) : Norm Case Punishment :=
  { source := kzSource "čl. 267a st. 2"
    scope := Evades t
    exceptions := [{ source := kzSource "čl. 267a st. 3", holds := fun s => 200000 < s.amount }]
    deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- With any threshold below 200.000 KM (100.000 KM is the likely one) st. 2 collides with čl. 269 too, for a tax of 200.000 KM. -/
theorem conflict_second (t : Nat) (ht : t < 200000) : GenuineConflict (second t) allocation := by
  refine ⟨{ witness with amount := 200000 },
    ⟨⟨⟨rfl, rfl, ht⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      .prison 60, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { outsider with amount := 200000 }) ⟨rfl, rfl, ht⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := latePayment) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact absurd h (by decide)

/-! ## The readings not taken -/

/-- Čl. 269 has cases outside the basic form of čl. 267a (over 50.000 KM), so it is not its special offence. -/
theorem not_narrower_than_basic : ¬ ∀ s, allocation.scope s → Evades 50000 s :=
  fun h => Bool.noConfusion (h latePayment ⟨rfl, rfl, rfl, rfl⟩).1

/-- Čl. 269 compared only in its cases of a declared tax over 200.000 KM that can no longer be collected. -/
def allocationInPart : Norm Case Punishment :=
  { allocation with scope := fun s => allocation.scope s ∧ Evades 200000 s }

/-- Then čl. 269 is the special offence and prevails. -/
theorem settled_if_compared_in_part : Settled allocationInPart uncollectable :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, outsider, ⟨rfl, rfl, by decide⟩, fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 269 if it spoke only of a tax paid late that can still be collected. -/
def allocationOnlyLate : Norm Case Punishment :=
  { allocation with scope := fun s => allocation.scope s ∧ s.collectionImpossible = false }

/-- Then nothing collides. -/
theorem no_collision_if_only_late (s : Case) : ¬ Collide uncollectable allocationOnlyLate s :=
  fun h => Bool.noConfusion (h.1.1.2.1.symm.trans h.2.1.1.2)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 267a st. 3. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 267a st. 3, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := uncollectable.source
    scope := uncollectable.scope
    exceptions := uncollectable.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 36 240 f.punishment }

/-- The band of čl. 269, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := allocation.source
    scope := allocation.scope
    exceptions := allocation.exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3657
