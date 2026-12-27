import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3538: a responsible person spends the company's money so that its tax cannot be paid: a fine or up to three years (RS čl. 267) vs six months to five years and a fine (čl. 248 st. 1 tač. 4)

Krivični zakonik Republike Srpske (64/17 to 78/26, composed from the gazettes in corpus/; no official consolidated text). Formalized in MH-2468.

Modelling choices.
* Bands: a range is read as in BIH-0096, a permission to impose any sentence within it and a duty to stay within it. Čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison is three months at the least (čl. 46 st. 1).
* Mitigation (čl. 53, 54) lowers floors only. One act is no continued offence (čl. 57).
* 'Uskrati sredstva koja predstavljaju javni prihod' is read as keeping them from the budget, whatever the means. If only one who could still pay on the due day can withhold, the two never meet,
  because čl. 267 needs an inability to pay in time: `no_collision_if_able_when_due`. That doubt remains.
* The aim: money owed to the budget and used for the company's trade is read as an unlawful gain of the company. Without that aim čl. 267 applies alone.
* 'Lično odgovorno' under tax rules: Zakon o poreskom postupku Republike Srpske (78/20, 37/22) čl. 44 st. 2, among others tač. 5 (a responsible person who calculates and pays tax and without due care
  does not pay it in) and tač. 9 (one who against the regulations puts another creditor before the tax duties). The witness is such a person.
* 'Znatna imovinska korist' and 'znatna šteta' (čl. 248 st. 2: one to ten years) are open terms without an amount. The result does not depend on them: four years lie in both ranges.
* Čl. 265 (tax by deduction and other charges not paid in, one to five years) needs the aim of avoiding the payment. The witness means to pay later, so it is outside.
* Priority: one act; no clause; the conditions cross, so specialis does not order them. The same pair of the FBiH code is BIH-2241.
* One offence described twice, or two? Čl. 56 st. 1 has a sentence fixed for each of 'više krivičnih djela' and does not say when one act is several. By the test of
  `docs/method/conflicts.md` ("Two penalty bands for one act") there is one: the same person by the same decision keeps the same tax from the budget. Čl. 248 adds the aim, čl. 267 the way it is done. Were they two, nothing would collide: `no_collision_if_two`.
-/

namespace BihLaw.Findings.Bih3538

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
    article }

/-- Conduct: the punishment fixed for the act: prison in months (0: none), and whether a fine is imposed. -/
structure Punishment where
  prison : Nat
  fine : Bool

/-- A tax of a company is due. -/
structure Case where
  /-- The offender is a responsible person in the company (čl. 248 st. 1, čl. 267, čl. 123 st. 1 tač. 6). -/
  responsiblePerson : Bool
  /-- By the tax regulations of Republika Srpska they answer personally for its tax obligations (čl. 267). -/
  personallyLiable : Bool
  /-- The aim is an unlawful gain of their own or another legal person (čl. 248 st. 1). -/
  aimsAtGain : Bool
  /-- In carrying out a tax or other statutory duty they keep funds that are public revenue from being paid (čl. 248 st. 1 tač. 4). -/
  withholdsRevenue : Bool
  /-- They approved that the company's funds go to other purposes and not to its tax (čl. 267). -/
  approvedOtherPurpose : Bool
  /-- When the tax is due the company can pay it. -/
  ableWhenDue : Bool
  /-- If it cannot, that is because of the approved allocation (čl. 267). -/
  inabilityCausedByIt : Bool
  /-- The court finds particularly mitigating circumstances (čl. 53 st. 3). -/
  mitigated : Bool

/-- 'Znatna imovinska korist' (čl. 248 st. 2). -/
def considerableGain : OpenTerm Case :=
  { term := "znatna imovinska korist", source := kzSource "čl. 248 st. 2", decidedBy := "the criminal court"
    why := "the code gives no amount" }

/-- 'Znatna šteta' (čl. 248 st. 2). -/
def considerableDamage : OpenTerm Case :=
  { term := "znatna šteta", source := kzSource "čl. 248 st. 2", decidedBy := "the criminal court"
    why := "the code gives no amount" }

/-- The graver form of čl. 248 st. 2. -/
def Graver (s : Case) : Prop := considerableGain.Holds s ∨ considerableDamage.Holds s

/-- Čl. 248 st. 1 tač. 4: 'Odgovorno lice u privrednom društvu ili drugom subjektu privrednog poslovanja koje u namjeri pribavljanja protivpravne imovinske koristi za svoje ili drugo pravno
lice: … 4) pri izvršavanju poreskih ili drugih zakonskih obaveza uskrati sredstva koja predstavljaju javni prihod, … kazniće se kaznom zatvora od šest mjeseci do pet godina i novčanom kaznom.' St. 2,
for a considerable gain or damage: 'od jedne do deset godina i novčanom kaznom'. -/
def business : Norm Case Punishment :=
  { source := kzSource "čl. 248 st. 1 tač. 4, st. 2"
    scope := fun s => s.responsiblePerson = true ∧ s.aimsAtGain = true ∧ s.withholdsRevenue = true
    deontic := .permission fun s p => p.fine = true ∧
      (¬ Graver s → 6 ≤ p.prison ∧ p.prison ≤ 60) ∧ (Graver s → 12 ≤ p.prison ∧ p.prison ≤ 120) }

/-- 'Novčanom kaznom ili kaznom zatvora do tri godine': a fine alone, or prison up to three years. A fine may stand beside prison for an offence for gain (čl. 44 st. 5). -/
def fineOrThreeYears (p : Punishment) : Prop := (p.prison = 0 ∧ p.fine = true) ∨ (3 ≤ p.prison ∧ p.prison ≤ 36)

/-- Čl. 267: 'Odgovorno lice u pravnom licu koje je po propisima kojima se uređuje oblast poreza Republike Srpske lično odgovorno za poreske obaveze pravnog lica, a koje je odobrilo
izdvajanje sredstava pravnog lica u druge svrhe, a ne za plaćanje poreskih obaveze pravnog lica, pa je time prouzrokovana nesposobnost pravnog lica za pravovremeno podmirenje poreske obaveze,
kazniće se novčanom kaznom ili kaznom zatvora do tri godine.' -/
def allocation : Norm Case Punishment :=
  { source := kzSource "čl. 267"
    scope := fun s => s.responsiblePerson = true ∧ s.personallyLiable = true ∧ s.approvedOtherPurpose = true ∧
      s.ableWhenDue = false ∧ s.inabilityCausedByIt = true
    deontic := .duty fun _ p => fineOrThreeYears p }

/-- Witness: the money for the tax is paid to suppliers, for the company's gain, and the tax cannot be paid in time. -/
def witness : Case :=
  { responsiblePerson := true, personallyLiable := true, aimsAtGain := true, withholdsRevenue := true, approvedOtherPurpose := true,
    ableWhenDue := false, inabilityCausedByIt := true, mitigated := false }

/-- A director leaves the tax unpaid with the money on the account: čl. 248 only. -/
def ableButUnpaid : Case := { witness with ableWhenDue := true, approvedOtherPurpose := false, inabilityCausedByIt := false }

/-- The same allocation without the aim of an unlawful gain: čl. 267 only. -/
def noGainAimed : Case := { witness with aimsAtGain := false }

theorem not_narrower : ¬ MoreSpecific business allocation ∧ ¬ MoreSpecific allocation business :=
  ⟨not_moreSpecific_of (t := ableButUnpaid) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1),
    not_moreSpecific_of (t := noGainAimed) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1)⟩

/-- The witness in words: a director who answers personally for the company's taxes pays suppliers with the money for the tax, so that the company goes on trading; on the due day nothing is left
and the tax stays unpaid. They kept public revenue from the budget for the company's gain (čl. 248 st. 1 tač. 4) and approved funds for another purpose so that the company could not pay in time
(čl. 267). Four years with a fine are allowed by the first, whether or not the court holds the gain considerable, and above the ceiling of the second. One act, no clause on priority, and each article has
cases the other lacks. -/
theorem conflict : GenuineConflict business allocation :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
      ⟨48, true⟩, ⟨rfl, fun _ => by decide, fun _ => by decide⟩,
      fun h => h.elim (fun h => absurd h.1 (by decide)) (fun h => absurd h.2 (by decide))⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2 (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other way round -/

/-- Čl. 267 as what the court may impose. -/
def allocationMay : Norm Case Punishment := { allocation with deontic := .permission fun _ p => fineOrThreeYears p }

/-- Čl. 248 as the least the court must impose: six months of prison in every form, unless a fine replaces prison by mitigation (čl. 54 st. 1 tač. 7). -/
def businessMust : Norm Case Punishment :=
  { business with deontic := .duty fun s p => p.fine = true ∧ (s.mitigated = false → 6 ≤ p.prison) }

/-- Without mitigating circumstances a fine alone is allowed by čl. 267 and forbidden by čl. 248. -/
theorem conflict_fine : GenuineConflict allocationMay businessMust :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      ⟨0, true⟩, Or.inl ⟨rfl, rfl⟩, fun h => absurd (h.2 rfl) (by decide)⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.2 not_narrower.1 (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the reading not taken ('uskrati' only where the company can pay on the due day) nothing collides. -/
theorem no_collision_if_able_when_due (s : Case) :
    ¬ Collide { business with scope := fun s => business.scope s ∧ s.ableWhenDue = true } allocation s :=
  fun h => Bool.noConfusion (h.1.1.2.symm.trans h.2.1.1.2.2.2.1)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno
utvrditi kazne za svako od tih djela …'. -/

/-- A norm bounding only the sentence fixed for its own offence; `own` tells which of the two offences that is. -/
def ifTwo (own : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .duty f => .duty fun s c => c.1 = own → f s c.2
      | .permission p => .permission fun s c => c.1 = own ∧ p s c.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true business) (ifTwo false allocation) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3538
