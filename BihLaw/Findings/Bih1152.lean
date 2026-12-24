import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1152: who adopts the programme of a non-formal adult course run by a secondary vocational school in Hercegovačko-neretvanski kanton: the school as organiser (Zakon o obrazovanju odraslih čl. 24 st. 3) vs the competent minister (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 21 st. 1)

Formalized in MH-931; twin of BIH-1039 (Bosansko-podrinjski kanton Goražde).

* Cantonal law ("ADU", 4/18) čl. 24 st. 2: 'Programi neformalnog obrazovanja odraslih obuhvataju: … b) programe osposobljavanja …'; st. 3:
  'Programe iz stava (2) ovog člana donosi organizator obrazovanja.' čl. 13 st. 3: organisers of non-formal education include 'srednje škole'.
  For formal programmes čl. 23 st. 2 has the Ministry adopt them.
* Framework law (63/08) čl. 21 st. 1: 'Škole mogu organizirati obuku odraslih u okviru svojih registriranih djelatnosti, uz saglasnost nadležnih
  obrazovnih vlasti. Nadležni ministar donosi nastavni plan i program za obrazovanje i obuku odraslih.' 'Škole' are the secondary vocational
  schools of čl. 2 tač. b.

**Situation and conduct.** A programme for an adult course has to be adopted; the conduct is who adopts it, the act of one body ('donosi'). ADU
čl. 24 st. 4 lets the Ministry approve ('odobren') a non-formal programme of special interest, which then becomes publicly valid: the programme is
still the organiser's, and nothing obliges anyone to seek the approval. 'Program' and 'nastavni plan i program' are read as one document: the
first must fix subjects, duration, form and conditions (ADU čl. 25 st. 1), what the framework asks of the second (its čl. 8 st. 4).

**The reach of framework čl. 21 st. 1 decides** (`Reach`).
* `allTraining`: every vocational training a vocational school runs for adults. The sentence has no limit and follows one on any training of adults a school
  organises; the law counts 'stručnu obuku djece i odraslih' (čl. 2 tač. a) and 'druge aktivnosti koje obezbjeđuju kontinuirano/cjeloživotno
  učenje' (čl. 4 st. 3) in its subject. `conflict` is proved on this reading.
* `qualificationsOnly`: of these, only programmes that lead to a qualification. ADU čl. 4 tač. h defines non-formal education as one that 'ne vodi stjecanju
  javnih isprava (diploma i kvalifikacija)', so on this reading the two rules never meet (`apart_on_narrow_reach`). This differs from
  BIH-1039, where the cantonal law knows non-formal courses with a qualification and the conflict survives the narrow reading.
The text does not settle which is right.

**Čl. 4 st. 3** of the framework has the authorities' acts include 'uslove za stručno obrazovanje i obuku odraslih': the conditions, not the choice
of who adopts the curriculum, which čl. 21 st. 1 makes itself. It is not encoded as an exception.

**Priority and binding force.** Different legal orders and no clause giving way. Framework čl. 24 orders the cantons to align their laws. Whether the
State could bind the cantons in education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih1152

/-- A programme of an adult course in the canton that has to be adopted. -/
structure Course where
  /-- The organiser is a secondary vocational school (framework čl. 2 tač. b), acting within its registered activity and with the authorities'
  consent (framework čl. 21 st. 1). -/
  byVocationalSchool : Bool
  /-- Vocational education or training, the framework law's subject (its čl. 1, čl. 2 tač. a), not a hobby or language course (added after the
  cross-check MH-1234, as in BIH-1039). -/
  vocational : Bool
  /-- Formal education (ADU čl. 4 tač. g, čl. 23), not non-formal (čl. 4 tač. h, čl. 24). -/
  formal : Bool
  /-- It leads to a public document on a qualification. -/
  givesQualification : Bool
  /-- ADU čl. 4 tač. h: non-formal education 'ne vodi stjecanju javnih isprava (diploma i kvalifikacija)'. -/
  nonFormalGivesNone : formal = false → givesQualification = false

/-- The body that adopts the programme. -/
inductive Adopter where
  | organiser
  | minister
  deriving DecidableEq, Repr

/-- Two readings of 'obrazovanje i obuku odraslih' in framework čl. 21 st. 1. -/
inductive Reach where
  | allTraining
  | qualificationsOnly
  deriving DecidableEq, Repr

def Reach.covers : Reach → Course → Prop
  | .allTraining, _ => True
  | .qualificationsOnly, c => c.givesQualification = true

/-- ADU čl. 24 st. 3 with st. 2 (quoted above). Conditions: a non-formal programme, whoever organises it. Compliant: the organiser adopts it. -/
def organiserAdopts : Norm Course Adopter :=
  (fixes
    { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
      act := "Zakon o obrazovanju odraslih Hercegovačko-neretvanskog kantona",
      gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/18", article := "čl. 24 st. 3" }
    (fun c => c.formal = false) Adopter.organiser).toNorm

/-- Framework čl. 21 st. 1, second sentence (quoted above). Conditions: vocational training a vocational school organises for adults, within the reach `r`.
Compliant: the minister adopts the programme. -/
def ministerAdopts (r : Reach) : Norm Course Adopter :=
  (fixes
    { jurisdiction := .state, rank := .law,
      act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
      gazette := "Službeni glasnik BiH 63/08", article := "čl. 21 st. 1" }
    (fun c => c.byVocationalSchool = true ∧ c.vocational = true ∧ r.covers c) Adopter.minister).toNorm

/-- A secondary vocational school in Mostar runs a non-formal welding course for adults. -/
def weldingCourse : Course :=
  { byVocationalSchool := true, vocational := true, formal := false, givesQualification := false, nonFormalGivesNone := fun _ => rfl }

/-- The witness is a non-formal training programme (ADU čl. 24 st. 3: the school adopts it) that a vocational school runs for adults (framework
čl. 21 st. 1: the minister adopts it). No adoption honours both. -/
theorem conflict : GenuineConflict organiserAdopts (ministerAdopts .allTraining) :=
  ⟨weldingCourse, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, trivial⟩,
    fun _ ⟨h1, h2⟩ => Adopter.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On the narrow reach the two rules never meet: a non-formal course gives no qualification. -/
theorem apart_on_narrow_reach (c : Course) : ¬ Collide organiserAdopts (ministerAdopts .qualificationsOnly) c :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion ((c.nonFormalGivesNone ha.1).symm.trans hb.1.2.2)

/-- Control: other organisers are not addressees of the framework law. -/
theorem apart_for_other_organisers (r : Reach) (c : Course) (h : c.byVocationalSchool = false) :
    ¬ Collide organiserAdopts (ministerAdopts r) c :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

/-- Control: a course that is not vocational is outside the framework law. -/
theorem apart_for_other_courses (r : Reach) (c : Course) (h : c.vocational = false) :
    ¬ Collide organiserAdopts (ministerAdopts r) c :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.1)

/-- Control: formal programmes, which the Ministry adopts under the cantonal law too (ADU čl. 23 st. 2). -/
theorem apart_for_formal (r : Reach) (c : Course) (h : c.formal = true) : ¬ Collide organiserAdopts (ministerAdopts r) c :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1)

end BihLaw.Findings.Bih1152
