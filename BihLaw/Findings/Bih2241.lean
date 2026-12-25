import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2241: a responsible person spends the company's money so that its tax cannot be paid: six months to five years (čl. 247 st. 1 tač. c) vs a fine or up to three years (čl. 275)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1611.

The law: 'Odgovorna osoba u pravnoj osobi koja s ciljem pribavljanja protupravne imovinske koristi za tu pravnu osobu: … c) uskrati plaćanje poreznih i
drugih fiskalnih obaveza utvrđenih zakonom; … kaznit će se kaznom zatvora od šest mjeseci do pet godina.' (čl. 247 st. 1).
'Odgovorna osoba u pravnoj osobi koja je po poreznom zakonodavstvu u Federaciji naročito odgovorna za porezne obaveze pravne osobe, a koja je odobrila
izdvajanje sredstava pravne osobe u druge svrhe, a ne za plaćanje porezne obaveze pravne osobe, pa je time prouzrokovana nesposobnost pravne osobe za
blagovremeno podmirenje porezne obaveze, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 275).

Modelling choices.
* Situation: a tax the law lays down on a legal person is not paid. A gain over 200 000 KM (čl. 247 st. 2) is left out of the situation.
* 'Uskrati plaćanje' is read as not letting the tax be paid, whatever the means. The text does not ask that the company could still pay on the due day: whoever
  decides that the money goes elsewhere and not to the tax withholds the payment. On the reading that only one who could pay on that day can withhold, the two never
  meet, because čl. 275 needs an inability to pay in time: `no_collision_if_able_when_due`. The finding rests on the first reading.
* 'Naročito odgovorna' under tax legislation: the Zakon o Poreznoj upravi Federacije Bosne i Hercegovine čl. 29 makes liable for a tax not paid in the natural person who is
  'direktor pravnog lica' or 'ovlašteno da raspolaže sredstvima ili odobrava trošenje sredstava pravnog lica'. The witness is such a person.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela'; it does not say when one act
  is several. The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Here there is one: the same person,
  by the same decision, keeps the same tax from being paid. Čl. 247 adds only the aim, čl. 275 only the way it is done; neither names a second harm.
  Were they two, each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 216 st. 2,
  227, 270 and 315 do); the conditions cross, so specialis does not order them either.
-/

namespace BihLaw.Findings.Bih2241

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
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- A tax laid down by the law of the Federation that a legal person did not pay. -/
structure Case where
  /-- The offender is a responsible person in that legal person (čl. 2 st. 6). -/
  responsiblePerson : Bool
  /-- By tax legislation the offender is specially responsible for its tax obligations (čl. 275). -/
  speciallyResponsibleForTax : Bool
  /-- The aim is an unlawful property gain for the legal person (čl. 247 st. 1). -/
  aimsAtCompanyGain : Bool
  /-- The offender keeps the tax from being paid ('uskrati plaćanje', čl. 247 st. 1 tač. c). -/
  withholdsPayment : Bool
  /-- The offender approved that its funds go to other purposes and not to the tax (čl. 275). -/
  approvedOtherPurpose : Bool
  /-- On the due day the legal person can pay the tax. -/
  ableWhenDue : Bool
  /-- If it cannot, that is because of the approved allocation ('time prouzrokovana nesposobnost', čl. 275). -/
  inabilityCausedByIt : Bool
  deriving Repr

/-- Čl. 247 st. 1 tač. c, quoted above. The court may impose six months to five years. -/
def abuse : Norm Case Punishment :=
  { source := kzSource "čl. 247 st. 1 tač. c"
    scope := fun s => s.responsiblePerson = true ∧ s.aimsAtCompanyGain = true ∧ s.withholdsPayment = true
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 275, quoted above. The court must stay with a fine or up to three years. -/
def allocation : Norm Case Punishment :=
  { source := kzSource "čl. 275"
    scope := fun s => s.responsiblePerson = true ∧ s.speciallyResponsibleForTax = true ∧ s.approvedOtherPurpose = true ∧
      s.ableWhenDue = false ∧ s.inabilityCausedByIt = true
    deontic := .duty fun _ p => fineOrPrisonTo 36 p }

/-- Witness: the money for the tax is spent on stock, for the company's gain, and the tax stays unpaid. -/
def witness : Case :=
  { responsiblePerson := true, speciallyResponsibleForTax := true, aimsAtCompanyGain := true, withholdsPayment := true,
    approvedOtherPurpose := true, ableWhenDue := false, inabilityCausedByIt := true }

/-- A director who leaves the tax unpaid with the money on the account: čl. 247 only. -/
def ableButUnpaid : Case := { witness with ableWhenDue := true, approvedOtherPurpose := false, inabilityCausedByIt := false }

/-- The same allocation without the aim of an unlawful gain (wages paid first): čl. 275 only. -/
def noGainAimed : Case := { witness with aimsAtCompanyGain := false }

theorem collide : Collide abuse allocation witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
    .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem not_narrower : ¬ MoreSpecific abuse allocation ∧ ¬ MoreSpecific allocation abuse :=
  ⟨not_moreSpecific_of (t := ableButUnpaid) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1),
    not_moreSpecific_of (t := noGainAimed) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1)⟩

/-- The witness in words: a financial director, specially responsible for the company's taxes, has the money for the tax spent on new stock so that the company gains by
it, and on the due day nothing is left; the tax stays unpaid. They kept a tax laid down by law from being paid, for the company's unlawful gain (čl. 247 st. 1 tač. c), and
approved funds for another purpose so that the company could not pay in time (čl. 275). Four years of prison are allowed by the first and above the ceiling of the second. One
act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict abuse allocation :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other way round -/

/-- Čl. 275 as what the court may impose. -/
def allocationMay : Norm Case Punishment := { allocation with deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 247 as the band the court must keep. Mitigation brings its floor to 30 days of prison (čl. 51 st. 1 tač. e), never to a fine. -/
def abuseMust : Norm Case Punishment := { abuse with deontic := .duty fun _ p => prisonFromTo 1 60 p }

/-- A fine is allowed by čl. 275 and never by čl. 247, even with mitigation. -/
theorem conflict_fine : GenuineConflict allocationMay abuseMust :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.2 not_narrower.1
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the reading not taken ('uskrati plaćanje' only where the company can pay on the due day) nothing collides. -/
theorem no_collision_if_able_when_due (s : Case) :
    ¬ Collide { abuse with scope := fun s => abuse.scope s ∧ s.ableWhenDue = true } allocation s :=
  fun h => Bool.noConfusion (h.1.1.2.symm.trans h.2.1.1.2.2.2.1)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 247 st. 1 tač. c. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 247 st. 1 tač. c, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := abuse.source
    scope := abuse.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 60 f.punishment }

/-- The band of čl. 275, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := allocation.source
    scope := allocation.scope
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2241
