import BihLaw.Findings.Bih2662

/-!
# BIH-2665: the education inspector of Kanton 10 must order the employment of a teacher convicted of a listed offence ended (Zakon o prosvjetnoj inspekciji čl. 16 tač. e with Zakon o osnovnom školstvu čl. 65) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. b)

Formalized in MH-1935, with the shared model of BIH-2662 (`BihLaw/Findings/Bih2662.lean`: the federal norm, the common questions, the priority question, the readings not taken).

**The cantonal laws.** Zakon o prosvjetnoj inspekciji, Narodne novine Hercegbosanske županije 9/14 (27. 6. 2014), 10/26, in force on the eighth day after publication, 5. 7. 2014 (čl. 38).
* čl. 16: 'Inspektor će nadziranoj ustanovi zabraniti zasnivanje radnog odnosa ili narediti raskid radnog odnosa: … e) ako utvrdi da u njoj radi zaposlenik koji je pravomoćno osuđen za
  kazneno djelo propisano posebnim zakonom kojim je uređena djelatnost nadzirane ustanove, kao zapreka za zasnivanje radnog odnosa ili zapreka za dalje obavljanje poslova, ako je već u
  radnom odnosu …'
* The premise, Zakon o osnovnom školstvu (12/04, 12/08) čl. 65: 'Osobama koje su pravomoćno osuđene za kazneno djelo protiv ustavnog ustrojstva, kazneno djelo protiv života i tijela,
  kazneno djelo protiv spolne slobode i ćudoređa, kazneno djelo protiv braka, obitelji i mladeži, ili neko drugo kazneno djelo koje ih čini nedostojnim …, zabranjuje se stoga da
  obavljaju nastavničke poslove, bilo u svojstvu nastavnika ili stručnog suradnika.' Zakon o srednjem školstvu čl. 97 st. 1 has the same list ('ne mogu biti').

Reading.
* Čl. 65 forbids 'da obavljaju' the work, so it is an obstacle to entering employment and to going on with it. The bar on being taken on is BIH-2174 and 2175; here an employment ends.
* 'zabraniti zasnivanje … ili narediti raskid' is a choice by the case, not a discretion: the first where the person is not yet employed, the second where they work there, as tač. e says.
* 'pravomoćno osuđen' covers a fine and a suspended sentence; a court admonition is left out (`Convicted` of BIH-1792).
* 'ili neko drugo kazneno djelo koje ih čini nedostojnim' must be judged by somebody and only adds cases: left out.
* `procedureOpen`: the inspector has found the case in an inspection ('ako utvrdi').
-/

namespace BihLaw.Findings.Bih2665

open BihLaw Bih1792 Bih2662

/-- The groups of offences that čl. 65 (and čl. 97 for secondary schools) makes an obstacle to teaching. The last two fall under the named groups. -/
def obstacles : List Offence :=
  [.constitutionalOrder, .lifeAndBody, .sexualFreedom, .marriageAndFamily, .childNeglectOrAbuse, .otherPhysicalAbuseOfChild]

/-- K10 čl. 16 tač. e with the school laws (quoted above). Conditions: teacher or professional associate at work in a school; a final conviction for an offence of the list; found by the
inspector. Compliant: the employment is ended by order because of the conviction. -/
def cantonal : Norm Holder Measure :=
  loss
    { jurisdiction := .canton "10", rank := .law, act := "Zakon o prosvjetnoj inspekciji",
      gazette := "Narodne novine Hercegbosanske županije 9/14, 10/26", article := "čl. 16 tač. e" }
    20140705 [.primaryTeacher, .secondaryTeacher] Convicted (fun h => h.offence ∈ obstacles ∧ h.procedureOpen = true)

/-- The witness in words: a primary school teacher, an adult, is given a suspended sentence for causing serious bodily injury through negligence (KZ čl. 172 st. 5: 'kaznom zatvora do tri
godine'; čl. 62 st. 3 allows the suspension of up to two years). The inspector finds them at work and must order the employment ended; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. b lets no such
consequence follow a suspended sentence. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨justConvicted .primaryTeacher .lifeAndBody .suspended,
    genuineAt "10" rfl _ ⟨by decide, rfl, by simp [Convicted, justConvicted], ⟨by decide, rfl⟩, justConvicted_not_deleted _ _ _ _⟩ trivial rfl⟩

/-- A teacher fined for light bodily injury (KZ čl. 173 st. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine'). -/
theorem conflict_fine : GenuineConflict federal cantonal :=
  ⟨justConvicted .primaryTeacher .lifeAndBody .fine,
    genuineAt "10" rfl _ ⟨by decide, rfl, by simp [Convicted, justConvicted], ⟨by decide, rfl⟩, justConvicted_not_deleted _ _ _ _⟩ trivial rfl⟩

end BihLaw.Findings.Bih2665
