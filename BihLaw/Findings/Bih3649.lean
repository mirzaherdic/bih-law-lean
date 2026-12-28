import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3649: a responsible person spends the company's money so that its tax cannot be paid: six months to five years (čl. 241 st. 1 tač. c) vs a fine or up to three years (čl. 269)

Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; the consolidated text with
both later acts applied in corpus/). Formalized in MH-2651. The FBiH twin is BIH-2241; the Brčko text was read on its own.

The law: 'Odgovorno lice u pravnom licu koje s ciljem pribavljanja protivpravne imovinske koristi za to pravno lice: … c) uskrati plaćanje poreznih i
drugih fiskalnih obaveza utvrđenih zakonom; … kaznit će se kaznom zatvora od šest mjeseci do pet godina.' (čl. 241 st. 1).
'Odgovorno lice u pravnom licu koje je po poreznom zakonodavstvu u Brčko distriktu lično odgovorno za porezne obaveze pravnog lica, a koje je
odobrilo izdvajanje sredstava pravnog lica u druge svrhe, a ne za plaćanje porezne obaveze pravnog lica, pa je time prouzrokovana nesposobnost
pravnog lica za pravovremeno podmirenje porezne obaveze, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 269).

Modelling choices.
* 'Uskrati plaćanje' is read as not letting the tax be paid, whatever the means: whoever decides that the money goes elsewhere and not to the tax
  withholds the payment. If only one who could pay on the due day can withhold, the two never meet, because čl. 269 needs an inability to pay in
  time: `no_collision_if_able_when_due`. The finding rests on the first reading.
* 'Po poreznom zakonodavstvu … lično odgovorno': Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH
  11/20) čl. 32 st. 1: 'Odgovorno lice u pravnom licu odgovorno je za porezne obaveze pravnog lica, ukoliko je nakon prijema poreznog akta dozvolilo
  trošenje sredstava pravnog lica, u bilo koje druge svrhe osim u svrhu plaćanja poreznih obaveza.' It does not say 'lično'; the law's
  other articles on who else is liable (čl. 33 to 36) speak of banks, takers of property, heirs and connected persons, so čl. 32 is taken as the one čl. 269 means (an inference). The
  liability is narrower than in the FBiH: the tax act must have been received first.
* A gain over 200 000 KM has its own range (čl. 241 st. 2), written as an exception.
* Conduct: the punishment the court determines for the act. A statutory range bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one range
  is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping ranges would not collide.
* Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
  For the fine (`conflict_fine`) see `abuseMust`.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela' and does not say when one
  act is several. The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Here there is one: the
  same person, by the same decision, keeps the same tax from being paid; čl. 241 adds the aim, čl. 269 the way it is done.
  Were they two, each range would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 213, 264
  and 309 do); specialis: the conditions cross (the aim of a gain; the allocation and the inability).
-/

namespace BihLaw.Findings.Bih3649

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

/-- A tax laid down by law that a legal person in the District did not pay. -/
structure Case where
  /-- The offender is a responsible person in that legal person (čl. 2 st. 5). -/
  responsiblePerson : Bool
  /-- The tax act was received before the spending (Zakon o Poreznoj upravi čl. 32 st. 1). -/
  taxActReceived : Bool
  /-- The aim is an unlawful property gain for the legal person (čl. 241 st. 1). -/
  aimsAtCompanyGain : Bool
  /-- The gain obtained is over 200 000 KM (čl. 241 st. 2). -/
  gainOver200k : Bool
  /-- The offender keeps the tax from being paid ('uskrati plaćanje', čl. 241 st. 1 tač. c). -/
  withholdsPayment : Bool
  /-- The offender approved that its funds go to other purposes and not to the tax (čl. 269). -/
  approvedOtherPurpose : Bool
  /-- On the due day the legal person can pay the tax. -/
  ableWhenDue : Bool
  /-- If it cannot, that is because of the approved allocation ('time prouzrokovana nesposobnost', čl. 269). -/
  inabilityCausedByIt : Bool
  deriving Repr

/-- 'Po poreznom zakonodavstvu u Brčko distriktu lično odgovorno za porezne obaveze pravnog lica' (čl. 269), as the Zakon o Poreznoj upravi čl. 32
st. 1 fills it. -/
def PersonallyResponsible (s : Case) : Prop :=
  s.responsiblePerson = true ∧ s.taxActReceived = true ∧ s.approvedOtherPurpose = true

/-- Čl. 241 st. 1 tač. c, quoted above; a gain over 200 000 KM has its own range (st. 2). The court may impose six months to five years. -/
def abuse : Norm Case Punishment :=
  { source := kzSource "čl. 241 st. 1 tač. c"
    scope := fun s => s.responsiblePerson = true ∧ s.aimsAtCompanyGain = true ∧ s.withholdsPayment = true
    exceptions := [{ source := kzSource "čl. 241 st. 2", holds := fun s => s.gainOver200k = true }]
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 269, quoted above. The court must stay with a fine or up to three years. -/
def allocation : Norm Case Punishment :=
  { source := kzSource "čl. 269"
    scope := fun s => PersonallyResponsible s ∧ s.approvedOtherPurpose = true ∧ s.ableWhenDue = false ∧ s.inabilityCausedByIt = true
    deontic := .duty fun _ p => fineOrPrisonTo 36 p }

/-- Witness: after the tax act came, the money for the tax is spent on stock, for the company's gain, and the tax stays unpaid. -/
def witness : Case :=
  { responsiblePerson := true, taxActReceived := true, aimsAtCompanyGain := true, gainOver200k := false, withholdsPayment := true,
    approvedOtherPurpose := true, ableWhenDue := false, inabilityCausedByIt := true }

/-- A director who leaves the tax unpaid with the money on the account: čl. 241 only. -/
def ableButUnpaid : Case := { witness with ableWhenDue := true, approvedOtherPurpose := false, inabilityCausedByIt := false }

/-- The same allocation without the aim of an unlawful gain (wages paid first): čl. 269 only. -/
def noGainAimed : Case := { witness with aimsAtCompanyGain := false }

theorem abuse_applies : abuse.applies witness :=
  ⟨⟨rfl, rfl, rfl⟩, fun e he h => by cases List.mem_singleton.1 he; exact Bool.noConfusion h⟩

theorem allocation_applies : allocation.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl, rfl, rfl⟩

theorem collide : Collide abuse allocation witness :=
  ⟨abuse_applies, allocation_applies, .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem not_narrower : ¬ MoreSpecific abuse allocation ∧ ¬ MoreSpecific allocation abuse :=
  ⟨not_moreSpecific_of (t := ableButUnpaid) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1),
    not_moreSpecific_of (t := noGainAimed) ⟨⟨rfl, rfl, rfl⟩, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1)⟩

/-- The witness in words: a financial director receives the tax act, has the money for the tax spent on new stock so that the company gains by it,
and on the due day nothing is left; the tax stays unpaid. They kept a tax laid down by law from being paid, for the company's unlawful gain
(čl. 241 st. 1 tač. c), and, personally responsible for it, approved funds for another purpose so that the company could not pay in time (čl. 269).
Four years of prison are allowed by the first and above the ceiling of the second. One act, no clause on priority, and each article has cases the
other lacks. -/
theorem conflict : GenuineConflict abuse allocation :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other way round -/

/-- Čl. 269 as what the court may impose. -/
def allocationMay : Norm Case Punishment := { allocation with deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 241 as the range the court must keep. Mitigation brings its floor to 30 days of prison (čl. 51 st. 1 tač. e), never to a fine: tač. f gives
one only where no least term is laid down. -/
def abuseMust : Norm Case Punishment := { abuse with deontic := .duty fun _ p => prisonFromTo 1 60 p }

/-- A fine is allowed by čl. 269 and never by čl. 241. -/
theorem conflict_fine : GenuineConflict allocationMay abuseMust :=
  ⟨witness, ⟨allocation_applies, abuse_applies, .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.2 not_narrower.1
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the reading not taken ('uskrati plaćanje' only where the company can pay on the due day) nothing collides. -/
theorem no_collision_if_able_when_due (s : Case) :
    ¬ Collide { abuse with scope := fun s => abuse.scope s ∧ s.ableWhenDue = true } allocation s :=
  fun h => Bool.noConfusion (h.1.1.2.symm.trans h.2.1.1.2.2.1)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 241 st. 1 tač. c. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The range of čl. 241 st. 1 tač. c, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := abuse.source
    scope := abuse.scope
    exceptions := abuse.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 60 f.punishment }

/-- The range of čl. 269, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := allocation.source
    scope := allocation.scope
    exceptions := allocation.exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3649
