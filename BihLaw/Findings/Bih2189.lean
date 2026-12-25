import BihLaw.Findings.Bih2178

/-!
# BIH-2189: a person sentenced to prison for a listed offence may not be the founder of a college, without a limit of time (KS Zakon o visokom obrazovanju čl. 40 st. 6) vs bars from a conviction last at most ten years after the punishment (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1)

Formalized in MH-1600. The federal norms, the common questions and the readings not taken are in `BihLaw/Findings/Bih1792.lean`; the shape of a bar after
listed offences in `BihLaw/Findings/Bih2178.lean`. BIH-2205 uses the founder's list from here: the USK law has the same words.

**The cantonal law.** Zakon o visokom obrazovanju, Službene novine Kantona Sarajevo 36/22 (8. 9. 2022), 28/25, in force on the eighth day after publication,
16. 9. 2022 (čl. 180).
* čl. 40 st. 6: 'Osnivač visoke škole ne može biti fizičko lice koje je pravosnažnom presudom osuđeno na kaznu zatvora za krivična djela učinjena protiv
  službene dužnosti, protiv spolnog integriteta, seksualnog zlostavljanja i iskorištavanja djeteta, protiv života i tijela, protiv slobode i prava čovjeka i
  građanina, protiv braka, porodice i mladeži, kao ni lice koje je prekršilo kodeks profesionalne etike u skladu s ovim zakonom.'
* čl. 40 st. 5: a natural person may found a college ('visoka škola') with ten years of experience in education or research and a sound financial record.
* čl. 41 st. 1: the founder applies to the Ministry, 'po potrebi dokaz o nekažnjavanju u skladu sa članom 40. stav (6)'; čl. 45, 46: the Government and the
  Assembly decide on the consent.

The founder needs a consent by decision of bodies of authority, so the bar closes an approval in the sense of KZ čl. 118 st. 2 tač. c. That the Government or
the Assembly may refuse for other reasons, and the ten years of experience, are in `eligible`.

Not claimed: the bar after a breach of the code of ethics (no conviction), and a suspended sentence ('osuđeno na kaznu zatvora' can be doubted there, KZ
čl. 59, 62 st. 1). Offences whose conviction is never deleted (sexual abuse of a child, KZ čl. 125 st. 4) are not the witness.
-/

namespace BihLaw.Findings.Bih2189

open BihLaw Bih1792 Bih2178

/-- 'protiv službene dužnosti, protiv spolnog integriteta, seksualnog zlostavljanja i iskorištavanja djeteta, protiv života i tijela, protiv slobode i prava
čovjeka i građanina, protiv braka, porodice i mladeži'. Bribery is not named and left out, in favour of no conflict. -/
def ListedFounder (os : List Offence) : Prop :=
  ∃ o ∈ os, o.kind ∈ [OffenceKind.officialDuty, .sexual, .sexualAbuseOfChild, .graveBodilyInjury, .infanticide, .otherLifeAndBody, .freedomAndRights,
    .namedFamilyOffence, .otherFamilyOffence]

theorem graveInjury_listed_founder : ListedFounder [graveInjury] := ⟨graveInjury, by simp, by decide⟩

/-- KS čl. 40 st. 6 (quoted above). Conditions: founder of a college, a natural person; sentenced to prison, however short; for a listed offence. -/
def cantonal : Norm Conviction Decision :=
  listedBar
    { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju", gazette := "Službene novine Kantona Sarajevo 36/22, 28/25",
      article := "čl. 40 st. 6" }
    20220916 [.founder] Sanction.IsPrison ListedFounder

/-- The witness in words: a person sentenced to six years of prison for grave bodily injury served the sentence eleven years ago, has no later conviction,
meets every other condition and applies to found a college. The conviction is deleted only after 15 years, so čl. 40 st. 6 bars them; under KZ čl. 119 st. 2
every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onConviction rehabilitation) cantonal :=
  listed_after_prison true "Sarajevo" rfl .founder (by decide) trivial _ graveInjury_listed_founder

/-- The same whether or not the bar is a legal consequence of the conviction. -/
theorem conflict_on_either_reading (isConsequence : Bool) :
    GenuineConflict (onConviction (rehabilitationUnder ⟨isConsequence, true⟩)) cantonal :=
  listed_after_prison isConsequence "Sarajevo" rfl .founder (by decide) trivial _ graveInjury_listed_founder

/-- Nothing collides with KZ čl. 117 st. 2: the bar never follows a sanction other than prison. -/
theorem no_conflict_without_prison : ¬ GenuineConflict (onConviction noConsequence) cantonal :=
  listed_no_conflict_without_prison fun _ h => h

end BihLaw.Findings.Bih2189
