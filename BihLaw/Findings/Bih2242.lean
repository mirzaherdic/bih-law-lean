import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2242: a responsible person grossly breaks their powers over the company's property and gains it 100 000 KM: six months to five years (čl. 247 st. 1 tač. e) vs at least three years (čl. 383 st. 3)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1612.

The law: 'Odgovorna osoba u pravnoj osobi koja s ciljem pribavljanja protupravne imovinske koristi za tu pravnu osobu: … e) na drugi način grubo povrijedi
ovlasti raspolaganja, korištenja ili upravljanja imovinom pravne osobe, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' (čl. 247 st. 1).
'Službena ili odgovorna osoba u Federaciji koja iskorišćavanjem svog službenog položaja ili ovlašćenja, prekoračivši granice svoje službene ovlasti ili ne
obavivši svoje službene dužnosti, pribavi sebi ili drugom kakvu korist …' (čl. 383 st. 1); 'Ako je krivičnim djelom iz stava 1. ovog člana pribavljena
imovinska korist koja prelazi 50.000 KM, učinitelj će se kazniti kaznom zatvora najmanje tri godine.' (st. 3).

Modelling choices.
* Situation: a person in or for a legal person breaks the limits of their powers over property. The gain is at most 200 000 KM, so čl. 247 st. 2 does not take the
  case. This bound is in the type (`atMost200`), not in one norm. Čl. 383 st. 3 displaces st. 2 of its own article (over 10 000 KM) at this amount.
* Does 'službena ovlast' leave out the responsible person of a company? No. Čl. 383 st. 1 names the 'odgovorna osoba' beside the 'službena osoba' and says 'svoje
  službene ovlasti' of both; a person in a company who holds public powers is already a 'službena osoba' (čl. 2 st. 3), so on the narrow reading the words 'ili
  odgovorna osoba' would add nobody. The chapter is on offences 'protiv službene i druge odgovorne funkcije', and čl. 241 st. 2 and 248 st. 4 speak of the
  'službeni položaj' of a responsible person in the same way. On the narrow reading the two never meet for a company's director:
  `no_collision_if_public_powers_only`.
* 'Grubo povrijedi' is an open term: the court decides whether the breach is gross. It judges the breach alone (`Breach`), not the gain.
* A gross breach of the powers of disposal goes beyond their limits ('prekoračivši granice'); both facts are still written separately.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month, and the general maximum of 20 years; terms counted in days are not modelled.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela'; it does not say when one act
  is several. The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Here there is one: the same person, by the same breach of the same powers, obtains the same gain. The chapters differ (economy, office), but neither article names a harm that the other leaves out.
  Were they two, each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 216 st. 2,
  227, 270 and 315 do). The conditions cross, so specialis does not order them either: čl. 247 needs the aim of a gain for the legal person but no gain; čl. 383 needs a gain, for anyone, and also reaches officials.
-/

namespace BihLaw.Findings.Bih2242

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- What was done with the property, the thing the court judges as gross or not. -/
structure Breach where
  /-- The act needed the consent of another body of the legal person. -/
  consentRequired : Bool
  /-- The consent was given. -/
  consentGiven : Bool

/-- A breach of powers over property, by which a gain is obtained. -/
structure Case where
  /-- The offender is a responsible person in a legal person (čl. 2 st. 6). -/
  responsiblePerson : Bool
  /-- The offender is an official (čl. 2 st. 3), also one in a company entrusted with public powers. -/
  official : Bool
  /-- The aim is an unlawful property gain for the legal person whose property it is (čl. 247 st. 1). -/
  aimsAtCompanyGain : Bool
  /-- The offender uses their position or powers and goes beyond the limits of the powers (čl. 383 st. 1). -/
  exceedsPowers : Bool
  /-- The breached powers are those to dispose of, use or manage the property of the legal person (čl. 247 st. 1 tač. e). -/
  overCompanyProperty : Bool
  breach : Breach
  /-- The property gain obtained by the act, for the offender or another, in KM. -/
  gain : Nat
  /-- The cases of čl. 247 st. 2 are left out. -/
  atMost200 : gain ≤ 200000

/-- 'Grubo povrijedi' (čl. 247 st. 1 tač. e). -/
def gross : OpenTerm Breach :=
  { term := "grubo povrijedi ovlasti"
    source := kzSource "čl. 247 st. 1 tač. e"
    decidedBy := "the court that tries the offence"
    why := "the law gives no measure of a gross breach" }

/-- Čl. 383 st. 3 with st. 1, quoted above. The court may impose three to twenty years. -/
def officeAbuse : Norm Case Punishment :=
  { source := kzSource "čl. 383 st. 1, 3"
    scope := fun s => (s.official = true ∨ s.responsiblePerson = true) ∧ s.exceedsPowers = true ∧ 50000 < s.gain
    deontic := .permission fun _ p => prisonFromTo 36 240 p }

/-- Čl. 247 st. 1 tač. e, quoted above. The court must stay within six months to five years. -/
def businessAbuse : Norm Case Punishment :=
  { source := kzSource "čl. 247 st. 1 tač. e"
    scope := fun s => s.responsiblePerson = true ∧ s.aimsAtCompanyGain = true ∧ s.overCompanyProperty = true ∧ gross.Holds s.breach
    deontic := .duty fun _ p => prisonFromTo 6 60 p }

/-- The director acts without the consent the company's act requires. -/
def withoutConsent : Breach := { consentRequired := true, consentGiven := false }

/-- Witness: a company's director, by such an act over its property, unlawfully gains it 100 000 KM. -/
def witness : Case :=
  { responsiblePerson := true, official := false, aimsAtCompanyGain := true, exceedsPowers := true, overCompanyProperty := true,
    breach := withoutConsent, gain := 100000, atMost200 := by decide }

/-- The same act, but the gain fails to come: čl. 247 only. -/
def noGain : Case := { witness with gain := 0, atMost200 := by decide }

/-- An official who gains 100 000 KM for themselves: čl. 383 only. -/
def officialForSelf : Case :=
  { witness with responsiblePerson := false, official := true, aimsAtCompanyGain := false, overCompanyProperty := false }

theorem collide (h : Determined [gross] withoutConsent) : Collide officeAbuse businessAbuse witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨.inr rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, h gross (List.mem_singleton.2 rfl)⟩,
    .prison 96, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem not_narrower (h : Determined [gross] withoutConsent) :
    ¬ MoreSpecific officeAbuse businessAbuse ∧ ¬ MoreSpecific businessAbuse officeAbuse :=
  ⟨not_moreSpecific_of (t := officialForSelf) ⟨.inl rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.1),
    not_moreSpecific_of (t := noGain) ⟨rfl, rfl, rfl, h gross (List.mem_singleton.2 rfl)⟩ (fun h => absurd h.2.2 (by decide))⟩

/-- The witness in words: a director disposes of the company's property without the consent its rules require, to gain it money unlawfully, and it gains
100 000 KM. If the court finds the breach gross, the act falls under čl. 247 st. 1 tač. e; as a responsible person who went beyond the limits of their powers and
obtained more than 50 000 KM for another they fall under čl. 383 st. 3. Eight years of prison are allowed by the second and above the ceiling of the first. -/
theorem conflict (h : Determined [gross] withoutConsent) : GenuineConflict officeAbuse businessAbuse :=
  ⟨witness, collide h,
    unsettled_within_act_of_incomparable rfl (not_narrower h).1 (not_narrower h).2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The reading not taken -/

/-- Čl. 383 st. 3 if 'službene ovlasti' were only public powers, so that only an official could exceed them. -/
def officeAbusePublicOnly : Norm Case Punishment := { officeAbuse with scope := fun s => officeAbuse.scope s ∧ s.official = true }

/-- Then a responsible person of a company who is no official falls under čl. 247 only. -/
theorem no_collision_if_public_powers_only (s : Case) (hs : s.official = false) : ¬ Collide officeAbusePublicOnly businessAbuse s :=
  fun h => Bool.noConfusion (hs.symm.trans h.1.1.2)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 383 st. 3. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 383 st. 3, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := officeAbuse.source
    scope := officeAbuse.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 36 240 f.punishment }

/-- The band of čl. 247 st. 1 tač. e, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := businessAbuse.source
    scope := businessAbuse.scope
    deontic := .duty fun _ f => f.first = false → prisonFromTo 6 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2242
