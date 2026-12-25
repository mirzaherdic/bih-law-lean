import BihLaw.Findings.Bih2178

/-!
# BIH-2201: a person sentenced to more than three months of prison for a listed offence may not be engaged by an institution of higher education, without a limit of time (TK Zakon o visokom obrazovanju čl. 59 st. 11) vs bars from a conviction last at most ten years after the punishment (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1)

Formalized in MH-1600. The federal norms, the common questions and the readings not taken are in `BihLaw/Findings/Bih1792.lean`; the shape of a bar after
listed offences and the modelling choices for čl. 59 (suspended sentence left out, dismissal not claimed) in `BihLaw/Findings/Bih2178.lean`: the two
cantons' čl. 59 say the same.

**The cantonal law.** Zakon o visokom obrazovanju, Službene novine Tuzlanskog kantona 21/21 (consolidated text, 3. 12. 2021, applied from its publication,
čl. 175), with 5/22, 11/22, 16/22, 5/25 and 14/25 applied in the corpus; 16/22 čl. 13 wrote the present list into st. 3.
* čl. 59 st. 11: 'Lice koje je pravosnažno osuđeno na kaznu zatvora u trajanju dužem od tri mjeseca za neko od krivičnih djela iz stava (3) ovog člana ne može
  se angažovati po osnovu ugovora o radu ili nekog drugog ugovornog odnosa na istoj ili drugoj visokoškolskoj ustanovi na području Kantona.'
* čl. 59 st. 3, the list: 'krivična djela podmićivanja i protiv službene i druge odgovorne dužnosti, krivična djela protiv spolne slobode i morala, krivično
  djelo izazivanje nacionalne, rasne i vjerske mržnje, razdora ili netrpeljivosti, čedomorstvo, teška tjelesna povreda, vanbračna zajednica sa mlađim
  maloljetnikom, oduzimanje djeteta ili maloljetnika, zapuštanje ili zlostavljanje djeteta ili maloljetnika, napuštanje djeteta, nasilje u porodici,
  posjedovanje i omogućavanje uživanja opojnih droga, krivotvorenje isprave, posebni slučajevi krivotvorenja isprave ili za druga krivična djela za koja se
  može izreći kazna zatvora veća od pet godina'.
`enacted` is the day the consolidated text applies from; between two legal orders it decides nothing.
-/

namespace BihLaw.Findings.Bih2201

open BihLaw Bih1792 Bih2178

/-- TK čl. 59 st. 11 (quoted above). Conditions: engagement under an employment or other contract by an institution of higher education in the canton;
sentenced to prison of more than three months; for an offence of st. 3. -/
def cantonal : Norm Conviction Decision :=
  listedBar
    { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o visokom obrazovanju",
      gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25",
      article := "čl. 59 st. 11" }
    20211203 [.higherEducationWork] MoreThanThreeMonths ListedCl59

/-- The witness in words: a person sentenced to six years of prison for grave bodily injury served the sentence eleven years ago, has no later conviction,
meets every other condition and is to be engaged by a university in the canton. The conviction is deleted only after 15 years, so čl. 59 st. 11 bars them;
under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onConviction rehabilitation) cantonal :=
  listed_after_prison true "Tuzlanski" rfl .higherEducationWork (by decide) (by simp [MoreThanThreeMonths]) _ graveInjury_listed

/-- The same whether or not the bar is a legal consequence of the conviction. -/
theorem conflict_on_either_reading (isConsequence : Bool) :
    GenuineConflict (onConviction (rehabilitationUnder ⟨isConsequence, true⟩)) cantonal :=
  listed_after_prison isConsequence "Tuzlanski" rfl .higherEducationWork (by decide) (by simp [MoreThanThreeMonths]) _ graveInjury_listed

/-- Nothing collides with KZ čl. 117 st. 2: the bar never follows a sanction other than prison. -/
theorem no_conflict_without_prison : ¬ GenuineConflict (onConviction noConsequence) cantonal :=
  listed_no_conflict_without_prison MoreThanThreeMonths.isPrison

end BihLaw.Findings.Bih2201
