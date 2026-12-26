import BihLaw.Findings.Bih2662

/-!
# BIH-2666: the education inspector of Zapadnohercegovački kanton must order the employment of a school employee convicted of a listed offence ended (Zakon o prosvjetnoj inspekciji čl. 16 st. 1 tač. f with Zakon o odgoju i obrazovanju u osnovnoj školi čl. 74 st. 2 tač. g) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. b)

Formalized in MH-1935, with the shared model of BIH-2662 (`BihLaw/Findings/Bih2662.lean`: the federal norm, the common questions, the priority question, the readings not taken).

**The cantonal laws.** Zakon o prosvjetnoj inspekciji, Narodne novine Županije Zapadnohercegovačke 7/14 (21. 3. 2014), in force on the eighth day after publication, 29. 3. 2014 (čl. 42).
* čl. 16 st. 1: 'Inspektor će nadziranoj ustanovi zabraniti zasnivanje radnog odnosa ili narediti raskid radnog odnosa: … f) ako utvrdi da u njoj radi zaposlenik koji je pravomoćno
  osuđen za kazneno djelo propisano posebnim zakonom kojim je uređena djelatnost nadzirane ustanove, kao zapreka za zasnivanje radnog odnosa ili zapreka za dalje obavljanje poslova, ako je
  već u radnom odnosu.'
* The premise, Zakon o odgoju i obrazovanju u osnovnoj školi (20/17, 11/24) čl. 74 st. 2: 'Da bi određena osoba mogla zasnovati radni odnos u osnovnoj školi mora ispunjavati sljedeće
  opće uvjete: … g) da nije pravomoćno osuđena za kazneno djelo protiv ustavima utvrđenog ustroja Županije, Federacije Bosne i Hercegovine i BiH, kazneno djelo zapuštanja i zlostavljanja
  djeteta ili maloljetne osobe ili neko drugo kazneno djelo protiv tjelesne zlouporabe djeteta ili maloljetne osobe'. Zakon o odgoju i obrazovanju u srednjoj školi čl. 83 st. 2 tač. g has
  the same list.

**Whom tač. f reaches.** Čl. 74 is worded as an obstacle to *entering* employment only. Two readings of tač. f:
* wide: an offence that is an obstacle to entering is enough for anybody at work in the school;
* narrow: 'zapreka za zasnivanje' speaks to those taken on although already convicted, and somebody convicted later is reached only by an 'zapreka za dalje obavljanje poslova', which čl. 74
  does not contain. The same law has such an obstacle for other offences (čl. 77 st. 9: life and body, sexual freedom, health and property), found in the cross-check
  MH-2306 (`conflict_narrow` of `Bih2666CrossCheck`).
The witness is a case of both: an employee who was already convicted when taken on (`conflict_on_either_reading`). An employee convicted later is a case of the wide reading only
(`conflict_convicted_later`, `convicted_later_not_reached_on_narrow`).

Other choices.
* 'zabraniti zasnivanje … ili narediti raskid' is a choice by the case, not a discretion. 'pravomoćno osuđen' covers a suspended sentence (`Convicted` of BIH-1792).
* `procedureOpen`: the inspector has found the case in an inspection ('ako utvrdi').
* A fine is not used as a witness: child neglect has a least measure of three months, so even a mitigated punishment is prison (KZ čl. 51 st. 1 tač. e).
* The other grounds of čl. 16 that a person taken on against čl. 74 meets (tač. b, c) rest on the same conviction and are not claimed separately.
-/

namespace BihLaw.Findings.Bih2666

open BihLaw Bih1792 Bih2662

/-- The offences of čl. 74 st. 2 tač. g (and čl. 83 st. 2 tač. g for secondary schools). -/
def obstacles : List Offence := [.constitutionalOrder, .childNeglectOrAbuse, .otherPhysicalAbuseOfChild]

/-- ŽZH čl. 16 st. 1 tač. f with the school laws (quoted above). Conditions: any employee at work in a school; a final conviction for an offence of the list; found by the inspector; on the
narrow reading, convicted before being taken on. Compliant: the employment is ended by order because of the conviction. -/
def cantonalUnder (narrow : Bool) : Norm Holder Measure :=
  loss
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o prosvjetnoj inspekciji",
      gazette := "Narodne novine Županije Zapadnohercegovačke 7/14", article := "čl. 16 st. 1 tač. f" }
    20140329 [.primaryTeacher, .secondaryTeacher, .otherSchoolEmployee] Convicted
    (fun h => h.offence ∈ obstacles ∧ h.procedureOpen = true ∧ (narrow = true → h.convictedBeforeHire = true))

def cantonal : Norm Holder Measure := cantonalUnder false

/-- The witness in words: a school employee, an adult, was given a suspended sentence for grossly neglecting their child (KZ čl. 219 st. 1: 'kaznom zatvora od tri mjeseca do tri godine';
čl. 62 st. 3 and 4 allow the suspension) and was then taken on by a primary school; the probation is still running. The inspector finds them at work and must order the employment ended, on
either reading of tač. f; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. b lets no such consequence follow a suspended sentence. -/
theorem conflict_on_either_reading (narrow : Bool) : GenuineConflict federal (cantonalUnder narrow) :=
  ⟨justConvicted .otherSchoolEmployee .childNeglectOrAbuse .suspended true,
    genuineAt "Zapadnohercegovački" rfl _
      ⟨by decide, rfl, by simp [Convicted, justConvicted], ⟨by decide, rfl, fun _ => rfl⟩, justConvicted_not_deleted _ _ _ _⟩ trivial rfl⟩

theorem conflict : GenuineConflict federal cantonal := conflict_on_either_reading false

/-- The same employee convicted while already employed is a case of the conflict on the wide reading. -/
theorem conflict_convicted_later :
    GenuineConflictAt federal cantonal (justConvicted .otherSchoolEmployee .childNeglectOrAbuse .suspended) :=
  genuineAt "Zapadnohercegovački" rfl _
    ⟨by decide, rfl, by simp [Convicted, justConvicted], ⟨by decide, rfl, fun h => absurd h Bool.false_ne_true⟩,
      justConvicted_not_deleted _ _ _ _⟩ trivial rfl

/-- On the narrow reading tač. f does not reach somebody convicted while employed. -/
theorem convicted_later_not_reached_on_narrow {h : Holder} (hc : h.convictedBeforeHire = false) : ¬ (cantonalUnder true).applies h :=
  fun ha => Bool.false_ne_true (hc.symm.trans (ha.1.2.2.2.1.2.2 rfl))

end BihLaw.Findings.Bih2666
