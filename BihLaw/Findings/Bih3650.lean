import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3650: a responsible person grossly breaks their powers over the company's property and gains it 100,000 KM: six months to five years (čl. 241 st. 1 tač. e) vs at least three years (čl. 377 st. 3)

Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; the consolidated text with 3/24 and 14/24 applied in corpus/). Formalized in MH-2646.

The law: 'Odgovorno lice u pravnom licu koje s ciljem pribavljanja protivpravne imovinske koristi za to pravno lice: … e) na drugi način grubo povrijedi ovlasti raspolaganja, korištenja ili upravljanja
imovinom pravnog lica, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' (čl. 241 st. 1). 'Službeno ili odgovorno lice u Brčko distriktu Bosne i Hercegovine koje iskorištavanjem svog
službenog položaja ili ovlasti, prekoračivši granice svoje službene ovlasti ili ne obavivši svoje službene dužnosti, pribavi sebi ili drugome kakvu korist …' (čl. 377 st. 1); 'Ako je krivičnim
djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 50.000 KM, počinilac će se kazniti kaznom zatvora najmanje tri godine.' (st. 3).

Modelling choices.
* Situation: the gain is at most 200,000 KM, so čl. 241 st. 2 does not take the case (`atMost200`). Čl. 377 st. 3 displaces its own st. 2 at this amount.
* **The doubt that decides: does čl. 377 reach a company's responsible person who has no public powers?** It says 'službeni položaj', 'službena ovlast', 'službene dužnosti'.
  - For (`conflict`): st. 1 names the 'odgovorno lice' beside the official; whoever has a service duty is already an official by the wide definition of čl. 2 st. 3 (also one to whom service
    duties are entrusted in fact), so on the narrow reading the words 'ili odgovorno lice' would add hardly anybody.
  - Against (`no_collision_if_public_powers_only`): the code has čl. 235a, 'Zloupotreba položaja odgovornog lica', which the FBiH code lacks. It describes the same act of a responsible person with
    'svog položaja ili ovlaštenja', without the word 'službeni', and applies only 'ukoliko time nisu ostvarena obilježja nekog drugog krivičnog djela'. If čl. 377 st. 1 reaches every
    responsible person, every case of čl. 235a st. 1 in the District is a case of čl. 377 (written here for the gain; neglect of duty and damage
    have the same counterparts), and čl. 235a never applies there: `wide_reading_empties_235a`.
  Each reading leaves words of the code without use, and no provision decides. So the finding rests on the wide reading, and it is not for this module to choose.
* Čl. 235a itself gives way here on either reading: čl. 241 is 'neko drugo krivično djelo'.
* 'Grubo povrijedi' is an open term: the court decides whether the breach is gross. It judges the breach alone (`Breach`), not the gain.
* One offence: the same person, by the same breach of the same powers, obtains the same gain.
* Specialty: the conditions cross. Čl. 241 needs the aim of a gain for the legal person but no gain; čl. 377 needs a gain, for anyone, and also reaches officials. An official counts as a
  responsible person only for acts the chapter on official duty does not punish (čl. 2 st. 5), so officials are left out of čl. 241.
* Mitigation (čl. 50, 51) never lifts a ceiling: the witness sentence is above one.
* Conduct: the punishment determined for the act. A statutory band is a permission for the court to choose within it and a duty to stay within it (čl. 49 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'), as in BIH-0096. As two duties only, overlapping bands would not collide.
  Prison has the general minimum of 30 days and maximum of 20 years (čl. 43 st. 1), written as 1 and 240 months; terms counted in days are not modelled.
* One offence described twice, or two (čl. 54 st. 1)? The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Were they two, each band
  would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other.
-/

namespace BihLaw.Findings.Bih3650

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

/-- What was done with the property, the thing the court judges as gross or not. -/
structure Breach where
  /-- The act needed the consent of another body of the legal person. -/
  consentRequired : Bool
  /-- The consent was given. -/
  consentGiven : Bool

/-- A breach of powers in the District, by which a gain may be obtained. -/
structure Case where
  /-- The offender is a responsible person in a legal person (čl. 2 st. 5). -/
  responsiblePerson : Bool
  /-- The offender is an official (čl. 2 st. 3), also one in a company entrusted with public powers. -/
  official : Bool
  /-- The aim is an unlawful property gain for the legal person whose property it is (čl. 241 st. 1). -/
  aimsAtCompanyGain : Bool
  /-- The offender uses their position or powers and goes beyond the limits of the powers (čl. 377 st. 1, čl. 235a st. 1). -/
  exceedsPowers : Bool
  /-- The breached powers are those to dispose of, use or manage the property of the legal person (čl. 241 st. 1 tač. e). -/
  overCompanyProperty : Bool
  breach : Breach
  /-- The unlawful property gain obtained by the act, for the offender or another, in KM. -/
  gain : Nat
  /-- The cases of čl. 241 st. 2 are left out. -/
  atMost200 : gain ≤ 200000

/-- 'Grubo povrijedi' (čl. 241 st. 1 tač. e). -/
def gross : OpenTerm Breach :=
  { term := "grubo povrijedi ovlasti"
    source := kzSource "čl. 241 st. 1 tač. e"
    decidedBy := "the court that tries the offence"
    why := "the law gives no measure of a gross breach" }

/-- Čl. 377 st. 3 with st. 1, quoted above, on the wide reading: every official or responsible person. The court may impose three to twenty years. -/
def officeAbuse : Norm Case Punishment :=
  { source := kzSource "čl. 377 st. 1, 3"
    scope := fun s => (s.official = true ∨ s.responsiblePerson = true) ∧ s.exceedsPowers = true ∧ 50000 < s.gain
    deontic := .permission fun _ p => prisonFromTo 36 240 p }

/-- Čl. 241 st. 1 tač. e, quoted above. The court must stay within six months to five years. -/
def businessAbuse : Norm Case Punishment :=
  { source := kzSource "čl. 241 st. 1 tač. e"
    scope := fun s => (s.responsiblePerson = true ∧ s.official = false) ∧ s.aimsAtCompanyGain = true ∧ s.overCompanyProperty = true ∧ gross.Holds s.breach
    deontic := .duty fun _ p => prisonFromTo 6 60 p }

/-- The director acts without the consent the company's act requires. -/
def withoutConsent : Breach := { consentRequired := true, consentGiven := false }

/-- Witness: a company's director, by such an act over its property, unlawfully gains it 100,000 KM. -/
def witness : Case :=
  { responsiblePerson := true, official := false, aimsAtCompanyGain := true, exceedsPowers := true, overCompanyProperty := true,
    breach := withoutConsent, gain := 100000, atMost200 := by decide }

/-- The same act, but the gain fails to come: čl. 241 only. -/
def noGain : Case := { witness with gain := 0, atMost200 := by decide }

/-- An official who gains 100,000 KM for themselves: čl. 377 only. -/
def officialForSelf : Case :=
  { witness with responsiblePerson := false, official := true, aimsAtCompanyGain := false, overCompanyProperty := false }

theorem gross_witness (h : Determined [gross] withoutConsent) : gross.Holds withoutConsent := h gross (List.mem_singleton.2 rfl)

/-- The witness in words: a director disposes of the company's property without the consent its rules require, to gain it money unlawfully, and it gains 100,000 KM. If the court finds the
breach gross, the act falls under čl. 241 st. 1 tač. e; as a responsible person who went beyond their powers and obtained more than 50,000 KM for another they fall, on the wide reading, under
čl. 377 st. 3. Eight years of prison are allowed by the second and above the ceiling of the first. -/
theorem conflict (h : Determined [gross] withoutConsent) : GenuineConflict officeAbuse businessAbuse :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨.inr rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl, rfl, gross_witness h⟩,
      .prison 96, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := officialForSelf) ⟨.inl rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.1.1))
      (not_moreSpecific_of (t := noGain) ⟨⟨rfl, rfl⟩, rfl, rfl, gross_witness h⟩ (fun h => absurd h.2.2 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other reading of čl. 377, and čl. 235a -/

/-- Čl. 377 st. 3 if 'službene ovlasti' are only public powers, so that only an official can exceed them. -/
def officeAbusePublicOnly : Norm Case Punishment := { officeAbuse with scope := fun s => officeAbuse.scope s ∧ s.official = true }

/-- On that reading the two articles never meet. -/
theorem no_collision_if_public_powers_only (s : Case) : ¬ Collide officeAbusePublicOnly businessAbuse s :=
  fun h => Bool.noConfusion (h.2.1.1.1.2.symm.trans h.1.1.2)

/-- The act of čl. 377 st. 1 done by exceeding powers for a gain. `wide`: the article reaches every responsible person. -/
def Office377 (wide : Bool) (s : Case) : Prop :=
  (s.official = true ∨ (wide = true ∧ s.responsiblePerson = true)) ∧ s.exceedsPowers = true ∧ 0 < s.gain

/-- Čl. 235a st. 1: 'Odgovorno lice koje iskorištavanjem svog položaja ili ovlaštenja, prekoračenjem granica svog ovlaštenja … pribavi sebi ili drugom fizičkom ili pravnom licu protivpravnu
korist …, ukoliko time nisu ostvarena obilježja nekog drugog krivičnog djela'. Only the clause's effect against čl. 377 is written. -/
def Position235a (wide : Bool) (s : Case) : Prop :=
  s.responsiblePerson = true ∧ s.exceedsPowers = true ∧ 0 < s.gain ∧ ¬ Office377 wide s

/-- If čl. 377 st. 1 reaches every responsible person, čl. 235a st. 1 has no case left among these. -/
theorem wide_reading_empties_235a (s : Case) : ¬ Position235a true s :=
  fun h => h.2.2.2 ⟨.inr ⟨rfl, h.1⟩, h.2.1, h.2.2.1⟩

/-- On the narrow reading it has one: the director of the witness, had they not aimed at a gain for the company. -/
theorem narrow_reading_keeps_235a : Position235a false { witness with aimsAtCompanyGain := false } :=
  ⟨rfl, rfl, (by decide : 0 < 100000), fun h => h.1.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h.1)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `officeAbuse`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `officeAbuse`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := officeAbuse.source
    scope := officeAbuse.scope
    exceptions := officeAbuse.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 36 240 f.punishment }

/-- `businessAbuse`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := businessAbuse.source
    scope := businessAbuse.scope
    exceptions := businessAbuse.exceptions
    deontic := .duty fun _ f => f.first = false → prisonFromTo 6 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3650
