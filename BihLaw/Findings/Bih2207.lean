import BihLaw.Findings.Bih2187

/-!
# BIH-2207: a person convicted of a listed offence may not be employed by a secondary school, without a limit of time (ŽZH, Zakon o odgoju i obrazovanju u srednjoj školi čl. 83 st. 2 tač. g) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1596, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon čl. 117–121 and 125, quoted
there, the three common questions, the priority question and the readings not taken). The kinds of offences, the shape
of the bar and the general theorems are in `BihLaw/Findings/Bih2187.lean`.

**The cantonal law.** Zakon o odgoju i obrazovanju u srednjoj školi, Narodne novine Županije Zapadnohercegovačke 20/17 (16. 11. 2017), 11/24, in force on the eighth
day after publication, 24. 11. 2017 (čl. 116).
* čl. 83 st. 2: 'Da bi određena osoba mogla zasnovati radni odnos u srednjoj školi mora ispunjavati sljedeće opće uvjete: … g) nije pravomoćno osuđena
  kazneno djelo protiv ustavima utvrđenog ustroja Županije, Federacije Bosne i Hercegovine i BiH, kazneno djelo zapuštanja i zlostavljanja djeteta ili
  maloljetne osobe ili neko drugo kazneno djelo protiv tjelesne zlouporabe djeteta ili maloljetne osobe'. (So in the corpus text: 'za' is missing
  after 'osuđena'.)

**Scope.** The provision sets a condition for entering employment ('zasnovati radni odnos'); keeping a person already employed is not claimed. It covers every
employee, not only teachers. Its other items (no confirmed indictment, no indictment for such an offence, no recent dismissal) are other conditions of the
post (`eligible`).

**The witnesses.** The list names no offence against life and body as such. After prison: an attack on the constitutional order of the Federation, KZ čl. 149,
'kaznom zatvora najmanje pet godina', so six years can be imposed. After a suspended sentence: neglect of a child, čl. 219 st. 1, 'kaznom zatvora od tri mjeseca
do tri godine', which can be suspended (čl. 62 st. 3 and 4). Not a fine: for an offence with a least measure below one year the mitigated punishment is still
prison (čl. 51 st. 1 tač. e). An attack on the constitutional order allows neither a fine nor a suspended sentence (čl. 51 st. 1 tač. b, čl. 62 st. 4).
-/

namespace BihLaw.Findings.Bih2207

open BihLaw Bih1792 Bih2187

/-- The offences of čl. 83 st. 2 tač. g. -/
def offences : List Offence :=
  [.constitutionalOrderFederation, .constitutionalOrderCanton, .childNeglectOrAbuse, .otherPhysicalAbuseOfChild]

/-- Čl. 83 st. 2 tač. g (quoted above). Conditions: entering employment in a secondary school; a final conviction for a listed offence. -/
def cl83 : Norm Applicant Decision :=
  listedBar
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u srednjoj školi",
      gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article := "čl. 83 st. 2 tač. g" }
    20171124 [.schoolEmployee] offences noMore

/-- The witness in words: a person sentenced to six years of prison for an attack on the constitutional order of the Federation served the sentence eleven years
ago, has no later conviction, meets every other condition and applies for a job in a secondary school. The conviction is deleted only after 15 years, so čl. 83 st. 2 tač. g
bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onApplicant rehabilitation) cl83 :=
  listed_genuine_after_prison true "Zapadnohercegovački" rfl .schoolEmployee (by decide) .constitutionalOrderFederation (by decide) trivial

/-- The commoner case: a person was given a suspended sentence for neglect of a child, and the probation ended six months ago; the conviction is deleted a year
after it. KZ čl. 117 st. 2 lets no legal consequence follow a suspended sentence; čl. 83 st. 2 tač. g bars them. -/
theorem conflict_after_suspended_sentence : GenuineConflict (onApplicant noConsequence) cl83 :=
  listed_genuine_without_prison "Zapadnohercegovački" rfl (afterSuspended .schoolEmployee) (by simp [afterSuspended]) trivial
    (by simp [Convicted, afterSuspended]) (afterSuspended_not_deleted _) rfl rfl .childNeglectOrAbuse (by decide) trivial

end BihLaw.Findings.Bih2207
