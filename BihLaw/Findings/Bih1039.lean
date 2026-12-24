import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1039: who adopts the programme of a non-formal adult course run by a secondary vocational school in Bosansko-podrinjski kanton Goražde: the school as organiser (Zakon o obrazovanju odraslih čl. 25 st. 1) vs the competent minister (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 21 st. 1)

Formalized in MH-916.

* Cantonal law (Закон о образовању одраслих, Službene novine Bosansko-podrinjskog kantona Goražde 5/15, 12/19, 7/26) čl. 25 st. 1,
  as replaced by 12/19: 'Програм образовања одраслих је службени документ којим се утврђују наставни садржаји који ће се
  реализовати у том процесу, а који доноси Министарство, …, ако је ријеч о формалном образовању, док програме неформалног
  образовања доноси организатор образовања одраслих који организује такав вид образовања.' Čl. 13 st. 1 tač. a: organisers are
  'основна и средња школа'. Čl. 32 tač. a: non-formal programmes include 'програме оспособљавања'.
* Framework law (Službeni glasnik BiH 63/08) čl. 21 st. 1: 'Škole mogu organizirati obuku odraslih u okviru svojih registriranih
  djelatnosti, uz saglasnost nadležnih obrazovnih vlasti. Nadležni ministar donosi nastavni plan i program za obrazovanje i obuku
  odraslih.' 'Škole' are the secondary vocational schools of čl. 2 tač. b.

**Situation and conduct.** A programme for an adult course has to be adopted. The conduct is who adopts it: an adoption is the
act of one body ('доноси', 'donosi'). A minister's consent to a programme the school adopts would still be the school's adoption.
'Програм' and 'nastavni plan i program' are read as one document: the first fixes the teaching content (čl. 25 st. 1), form and
duration (čl. 27 st. 1), what the framework asks of the second (its čl. 8 st. 4).

**The reach of framework čl. 21 st. 1 is a parameter** (`Reach`). `.allTraining`, taken here: the sentence says 'za obrazovanje i
obuku odraslih' without a limit, follows a sentence on any training of adults a school runs, and the law counts 'stručnu obuku
djece i odraslih' (čl. 2 tač. a) and 'druge aktivnosti koje obezbjeđuju kontinuirano/cjeloživotno učenje' (čl. 4 st. 3) in its
subject. `.qualificationsOnly`: only programmes that lead to a qualification. Then a course that leads to none is left to the
canton (`apart_on_narrow_reach`), but the conflict remains for a non-formal course that does (`conflict_narrow`): cantonal čl. 39
st. 5 has 'компетенције и квалификације' acquired by formal and non-formal education alike.

**Čl. 4 st. 3** of the framework has the authorities' acts include 'uslove za stručno obrazovanje i obuku odraslih'. It leaves them
the conditions of adult training, not the choice of who adopts the curriculum, which čl. 21 st. 1 makes itself. It is not encoded as an
exception.

**Priority and binding force.** Different legal orders and no clause giving way, so nothing settles the pair. Framework čl. 24
orders the cantons to align their laws. Whether the State could bind the cantons in education is a constitutional question this
module does not decide, as in BIH-0293.
-/

namespace BihLaw.Findings.Bih1039

/-- A programme of an adult course in the canton that has to be adopted. -/
structure Course where
  /-- The organiser is a secondary vocational school (framework čl. 2 tač. b), acting within its registered activity and with the
  authorities' consent (framework čl. 21 st. 1). -/
  byVocationalSchool : Bool
  /-- Formal education (cantonal čl. 8, 31), not non-formal (čl. 9, 32). -/
  formal : Bool
  /-- It leads to a qualification (cantonal čl. 39 st. 4–5). -/
  givesQualification : Bool
  /-- It is vocational training (framework čl. 2 tač. a), not, for example, a hobby course. -/
  vocational : Bool
  /-- It is quick training for urgent labour market needs (cantonal čl. 55–59). -/
  urgent : Bool
  deriving Repr

/-- The body that adopts the programme. -/
inductive Adopter where
  | organiser
  | minister
  deriving DecidableEq, Repr

/-- Two readings of 'obrazovanje i obuku odraslih' in framework čl. 21 st. 1, both within vocational education and training,
the law's subject (čl. 1, čl. 2 tač. a). -/
inductive Reach where
  | allTraining
  | qualificationsOnly
  deriving DecidableEq, Repr

def Reach.covers : Reach → Course → Prop
  | .allTraining, c => c.vocational = true
  | .qualificationsOnly, c => c.vocational = true ∧ c.givesQualification = true

/-- Cantonal čl. 56 st. 1 tač. b: for quick training the Ministry is to 'донијети наставни план и програм'. Added in the
cross-check (MH-1214), as is the limit to vocational training in `Reach.covers`. -/
def urgentTraining : Exception Course :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
        act := "Закон о образовању одраслих Босанско-подрињског кантона Горажде",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/15, 12/19, 7/26",
        article := "čl. 56 st. 1 tač. b" }
    holds := fun c => c.urgent = true }

/-- Cantonal čl. 25 st. 1, last clause (quoted above). Conditions encoded: a non-formal programme (whoever organises it).
Compliant: the organiser adopts it. -/
def organiserAdopts : Norm Course Adopter :=
  { (fixes
    { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
      act := "Закон о образовању одраслих Босанско-подрињског кантона Горажде",
      gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/15, 12/19, 7/26",
      article := "čl. 25 st. 1" }
    (fun c => c.formal = false) Adopter.organiser).toNorm with
    exceptions := [urgentTraining] }

/-- Framework čl. 21 st. 1, second sentence (quoted above). Conditions encoded: training a vocational school organises for adults,
within the reach `r`. Compliant: the minister adopts the programme. -/
def ministerAdopts (r : Reach) : Norm Course Adopter :=
  (fixes
    { jurisdiction := .state, rank := .law,
      act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
      gazette := "Službeni glasnik BiH 63/08",
      article := "čl. 21 st. 1" }
    (fun c => c.byVocationalSchool = true ∧ r.covers c) Adopter.minister).toNorm

theorem genuine_of (r : Reach) (c : Course) (hv : c.byVocationalSchool = true) (hf : c.formal = false)
    (hu : c.urgent = false) (hr : r.covers c) : GenuineConflictAt organiserAdopts (ministerAdopts r) c :=
  ⟨⟨⟨hf, fun e he h => by
      cases List.mem_singleton.1 he
      exact Bool.noConfusion (hu.symm.trans h)⟩, Norm.applies_of_no_exceptions rfl ⟨hv, hr⟩,
    fun _ ⟨h1, h2⟩ => Adopter.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A secondary vocational school in Goražde runs a non-formal welding course for adults that gives no qualification. -/
def weldingCourse : Course :=
  { byVocationalSchool := true, formal := false, givesQualification := false, vocational := true, urgent := false }

/-- The witness is a non-formal course (cantonal čl. 25 st. 1: the school adopts its programme) that a vocational school runs for
adults (framework čl. 21 st. 1: the minister adopts it). No adoption honours both. -/
theorem conflict : GenuineConflict organiserAdopts (ministerAdopts .allTraining) :=
  ⟨weldingCourse, genuine_of .allTraining weldingCourse rfl rfl rfl rfl⟩

/-- On the narrow reach the conflict remains for a non-formal course that leads to a qualification. -/
theorem conflict_narrow : GenuineConflict organiserAdopts (ministerAdopts .qualificationsOnly) :=
  ⟨{ weldingCourse with givesQualification := true }, genuine_of .qualificationsOnly _ rfl rfl rfl ⟨rfl, rfl⟩⟩

/-- On the narrow reach a course without a qualification is under the cantonal rule alone. -/
theorem apart_on_narrow_reach (c : Course) (h : c.givesQualification = false) :
    ¬ Collide organiserAdopts (ministerAdopts .qualificationsOnly) c :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.2)

/-- Control: other organisers are not addressees of the framework law. -/
theorem apart_for_other_organisers (r : Reach) (c : Course) (h : c.byVocationalSchool = false) :
    ¬ Collide organiserAdopts (ministerAdopts r) c :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

end BihLaw.Findings.Bih1039
