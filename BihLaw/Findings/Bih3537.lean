import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3537: a responsible person by false data keeps a tax of 20,000 KM from being paid, for the company's gain: six months to five years (RS čl. 248 st. 1 tač. 4) vs one to five years (čl. 264 st. 1)

Krivični zakonik Republike Srpske (64/17 to 78/26, composed from the gazettes in corpus/; no official consolidated text). Formalized in MH-2468.

Modelling choices.
* Bands: a range is read as in BIH-0096, a permission to impose any sentence within it and a duty to stay within it. Čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison is three months at the least (čl. 46 st. 1).
* Mitigation (čl. 53, 54) lowers floors only. One act is no continued offence (čl. 57).
* 'Uskrati sredstva koja predstavljaju javni prihod' is read as keeping them from the budget, whatever the means: the text names none, and a tax hidden by a false return is withheld when the
  tax duty is carried out. If it meant only a tax already assessed, the two would never meet: `no_collision_if_only_assessed_tax`. That doubt remains.
* 'Znatna imovinska korist' and 'znatna šteta' (čl. 248 st. 2: one to ten years) are open terms without an amount. The result does not depend on them. If the 20,000 KM are not considerable, eight
  months are within čl. 248 and below the floor of čl. 264; if they are, eight years are within čl. 248 and above its ceiling.
* The floor of čl. 264 is one year, with mitigation three months (čl. 54 st. 1 tač. 6). The witness has no mitigating circumstances.
* Amounts over 50,000 and 200,000 KM have their own ranges (čl. 264 st. 3): an exception. Čl. 265 is about tax by deduction that was calculated and not paid in; it is not in the witness.
* Is čl. 264 the special offence for taxes? It is not strictly narrower: it covers anyone and needs no gain of a legal person. Čl. 248 covers any public revenue and any means. No clause
  orders them; čl. 249, beside them, has one ('ukoliko time nisu ostvarena obilježja nekog drugog krivičnog djela') and čl. 248 has not. The same pair of the FBiH code is BIH-2240.
* One offence described twice, or two? Čl. 56 st. 1 has a sentence fixed for each of 'više krivičnih djela' and does not say when one act is several. By the test of
  `docs/method/conflicts.md` ("Two penalty bands for one act") there is one: the same person by the same return keeps the same tax from the budget. Were they two, nothing would collide: `no_collision_if_two`.
-/

namespace BihLaw.Findings.Bih3537

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
    article }

/-- Conduct: the punishment fixed for the act: prison in months (0: none), and whether a fine is imposed. -/
structure Punishment where
  prison : Nat
  fine : Bool

/-- Public revenue is not paid. Amounts in KM. -/
structure Case where
  /-- The offender is a responsible person in a company or other business entity (čl. 248 st. 1, čl. 123 st. 1 tač. 6). -/
  responsiblePerson : Bool
  /-- The aim is an unlawful gain of their own or another legal person (čl. 248 st. 1). -/
  aimsAtGain : Bool
  /-- In carrying out a tax or other statutory duty they keep funds that are public revenue from being paid (čl. 248 st. 1 tač. 4). -/
  withholdsRevenue : Bool
  /-- The aim is that they or another avoid, wholly or partly, a tax of Republika Srpska or a health or pension contribution (čl. 264 st. 1). -/
  aimsToAvoidTax : Bool
  /-- They give false or incomplete data that affect the amount of the duty, or do not report where they must (čl. 264 st. 1). -/
  falseOrMissingData : Bool
  /-- The amount by which the duty was therefore set too low or not set (čl. 264 st. 1). -/
  notAssessed : Nat
  /-- The withheld amount had been assessed. -/
  assessed : Bool
  /-- An amount not assessed is not an assessed one. -/
  consistent : 0 < notAssessed → assessed = false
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

/-- Čl. 264 st. 1: 'Ko u namjeri da on ili neko drugo lice potpuno ili djelimično izbjegne plaćanje poreza propisanih aktima kojima se uređuje oblast poreza Republike Srpske, ili doprinosa
zdravstvenog ili penzijskog osiguranja, daje netačne ili nepotpune podatke … ili ko u slučaju obavezne prijave ne prijavi prihod …, pa zbog toga dođe do smanjenja ili neutvrđivanja poreske
obaveze … u iznosu koji prelazi 10.000 KM, kazniće se kaznom zatvora od jedne do pet godina i novčanom kaznom.' Exception, st. 3: 'a iznos obaveze čije se plaćanje izbjegava prelazi 50.000 KM'. -/
def evasion : Norm Case Punishment :=
  { source := kzSource "čl. 264 st. 1"
    scope := fun s => s.aimsToAvoidTax = true ∧ s.falseOrMissingData = true ∧ 10000 < s.notAssessed
    exceptions := [{ source := kzSource "čl. 264 st. 3", holds := fun s => 50000 < s.notAssessed }]
    deontic := .duty fun s p => p.fine = true ∧ (if s.mitigated then 3 else 12) ≤ p.prison ∧ p.prison ≤ 60 }

/-- Witness: a director files a false return, so that 20,000 KM of the company's profit tax are not assessed. -/
def witness : Case :=
  { responsiblePerson := true, aimsAtGain := true, withholdsRevenue := true, aimsToAvoidTax := true, falseOrMissingData := true,
    notAssessed := 20000, assessed := false, consistent := fun _ => rfl, mitigated := false }

/-- A director openly leaves an assessed fee unpaid: čl. 248 only. -/
def openlyUnpaid : Case :=
  { witness with aimsToAvoidTax := false, falseOrMissingData := false, notAssessed := 0, assessed := true, consistent := fun h => absurd h (by decide) }

/-- A private person hides income: čl. 264 only. -/
def privatePerson : Case := { witness with responsiblePerson := false }

theorem not_excepted : ∀ e ∈ evasion.exceptions, ¬ e.holds witness := by
  intro e he h
  cases List.mem_singleton.1 he
  exact absurd h (by decide)

/-- Some sentence is allowed by čl. 248 and forbidden by čl. 264, whatever the court holds considerable. -/
theorem clash : Deontic.Clash business.deontic evasion.deontic witness := by
  by_cases hg : Graver witness
  · exact ⟨⟨96, true⟩, ⟨rfl, fun h => absurd hg h, fun _ => by decide⟩, fun h => absurd h.2.2 (by decide)⟩
  · exact ⟨⟨8, true⟩, ⟨rfl, fun _ => by decide, fun h => absurd h hg⟩, fun h => absurd h.2.1 (by decide)⟩

/-- The witness in words: a director files a false return so that the company saves 20,000 KM of profit tax, which is not assessed; there are no mitigating circumstances. They kept public
revenue from the budget for the company's gain (čl. 248 st. 1 tač. 4) and evaded a tax over 10,000 KM by false data (čl. 264 st. 1). Eight months with a fine are allowed by the first and below the
floor of the second; if the court holds the gain or damage considerable, eight years are allowed by the first and above the ceiling of the second. One act, no clause on priority, and each
article has cases the other lacks. -/
theorem conflict : GenuineConflict business evasion :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨rfl, rfl, by decide⟩, not_excepted⟩, clash⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := openlyUnpaid) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := privatePerson) ⟨rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the reading not taken ('uskrati' only of an assessed tax) nothing collides. -/
theorem no_collision_if_only_assessed_tax (s : Case) :
    ¬ Collide { business with scope := fun s => business.scope s ∧ s.assessed = true } evasion s :=
  fun h => Bool.noConfusion ((s.consistent (Nat.lt_of_le_of_lt (Nat.zero_le _) h.2.1.1.2.2)).symm.trans h.1.1.2)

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
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true business) (ifTwo false evasion) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3537
