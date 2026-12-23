import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0841: composition of a university senate: representatives of academic staff and students (Okvirni zakon o visokom obrazovanju čl. 16 st. 1) vs heads of teaching bases may also sit in it (Kanton Sarajevo Zakon o visokom obrazovanju čl. 60 st. 4)

Formalized in MH-817, on a stated reading of the framework (below); the other reading is proved to remove the collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61):
* čl. 16 st. 1: 'Odgovornost za akademska pitanja u visokoškolskoj ustanovi ima senat kao najviše akademsko tijelo koje čine
  predstavnici akademskog osoblja i studenata.' st. 5: 'Broj članova, sastav i način rada senata utvrđuju se statutom
  visokoškolske ustanove.'
* čl. 27 st. 1: 'Visokoškolske ustanove dodjeljuju akademska zvanja, koja mogu biti nastavna, naučnonastavna ili
  umjetnička.' čl. 33 st. 4: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom … na period na koji je
  izabran.' čl. 34 st. 1: 'Izbor akademskog osoblja se u svim slučajevima vrši javnim konkursom …'.

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25; the amending law applied to the published text;
it changed only čl. 31, 172a and 175):
* čl. 60 st. 3: 'Senat univerziteta čine rektor, prorektori, senatori, te predstavnici studenata, što se preciznije uređuje
  statutom.' st. 4: 'U sastav senata univerziteta mogu ući i rukovodioci nastavnih baza u skladu sa odlukom senata i ugovorom
  iz člana 86. stav (6) ovog zakona.'
* čl. 86 st. 3: a teaching base is one of the 'obrazovnim i drugim ustanovama' whose status the university recognises.
* čl. 3 tač. c: '"akademsko osoblje" znači lica koja su izabrana u akademska zvanja i učestvuju ili su angažovana u
  nastavnom, … radu na akreditovanoj visokoškolskoj ustanovi'; tač. iii: a student is a person enrolled at one.

Modelling choices.
* Situation: a person considered for a seat in the senate of a university in the canton.
* Conduct: he is seated as a member (`Bool`).
* 'Akademsko osoblje' in the framework: it does not define the term, but uses it for persons the institution elects, by
  public competition and for a period, to the titles of čl. 27 (čl. 28, 29, 33, 34). The KS definition says the same. A
  person never elected by a higher education institution is not academic staff on either act. This is where the pair
  differs from BIH-0323 (directors of a university's own research institutes, whom čl. 16 st. 2 may count as academic
  staff): a teaching base is another institution, and its head is appointed there.
* KS čl. 60 st. 4 asks for the senate's decision and the contract with the base, not for a title: 'mogu ući i' adds the heads
  to the members of st. 3.
* **Framework čl. 16 st. 1** (`Reading`):
  - `.composition`, the reading the theorem rests on: 'koje čine' says who the members are, so everyone seated is a
    representative of one of the two groups. St. 5 leaves to the statute the number and the distribution of the members
    within st. 1; it cannot admit whom st. 1 leaves out, and the KS rule is a law and not a statute.
  - `.description`: st. 1 only describes the senate and st. 5 leaves its whole composition to the statute.
    `no_collision_description` proves that then nothing collides.
  Whether 'predstavnici' must be elected by their group is not decided: the witness belongs to neither group.
* Theological institutions are outside the framework (čl. 65 st. 1): an `Exception` of its norm. The KS act has no such clause.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog
  zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module does not
  decide (as in the certified BIH-0326 and BIH-0330). Two legal orders and no clause of either act by which one norm yields
  to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0841

/-- A person considered for a seat in the senate of a university in Kanton Sarajevo. -/
structure Person where
  /-- Heads an institution with the status of a teaching base of the university (KS čl. 86). -/
  headOfTeachingBase : Bool
  /-- The senate decided that he sits in it (KS čl. 60 st. 4). -/
  senateDecision : Bool
  /-- The contract of KS čl. 86 st. 6 with the base provides for the seat. -/
  baseContract : Bool
  /-- A representative of the academic staff: a person elected to an academic title. -/
  academicStaff : Bool
  /-- A representative of the students. -/
  student : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

/-- How framework čl. 16 st. 1 'koje čine predstavnici akademskog osoblja i studenata' is read. -/
inductive Reading where
  /-- It fixes who the members are. -/
  | composition
  /-- It describes the body and leaves its composition to the statute (st. 5). -/
  | description
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalInstitution : Exception Person :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 16 st. 1: 'senat … koje čine predstavnici akademskog osoblja i studenata'.

Conditions encoded: a person who represents neither the academic staff nor the students, on the reading that the paragraph
fixes the composition. Exception: čl. 65. Compliant: he is not seated. -/
def frameworkSenate (r : Reading) : Norm Person Bool :=
  { source := frameworkSource "čl. 16 st. 1"
    scope := fun p => r = .composition ∧ p.academicStaff = false ∧ p.student = false
    exceptions := [theologicalInstitution]
    deontic := .duty fun _ c => c = false }

/-- KS čl. 60 st. 4: 'U sastav senata univerziteta mogu ući i rukovodioci nastavnih baza u skladu sa odlukom senata i
ugovorom iz člana 86. stav (6) ovog zakona.'

Conditions encoded: the head of a teaching base, the senate's decision, the contract with the base. Allowed: his seat. -/
def ksTeachingBases : Norm Person Bool :=
  ({ source := ksSource "čl. 60 st. 4"
     applies := fun p => p.headOfTeachingBase = true ∧ p.senateDecision = true ∧ p.baseContract = true
     allows := fun _ c => c = true } : Permission Person Bool).toNorm

/-- Witness: the director of a hospital that is a teaching base of a medical faculty, a physician never elected to an
academic title, is to join the university's senate under its decision and the contract with the hospital. -/
def witness : Person :=
  { headOfTeachingBase := true, senateDecision := true, baseContract := true, academicStaff := false, student := false,
    theological := false }

theorem framework_applies : (frameworkSenate .composition).applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

/-- In the witness both norms govern: the KS law lets the hospital's director sit in the senate; the framework composes the
senate of representatives of academic staff and students, and he is neither. Different legal orders and no deferring clause:
genuine, on the reading that framework čl. 16 st. 1 fixes the composition. -/
theorem conflict : GenuineConflict (frameworkSenate .composition) ksTeachingBases :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading the framework says nothing on who may be seated: nothing collides. -/
theorem no_collision_description (p : Person) : ¬ Collide (frameworkSenate .description) ksTeachingBases p := by
  intro ⟨⟨⟨h, _⟩, _⟩, _⟩
  exact Reading.noConfusion h

/-- Control: a head of a teaching base who holds an academic title and so belongs to the academic staff may be seated under
both. -/
theorem no_collision_academic_staff (r : Reading) :
    ¬ Collide (frameworkSenate r) ksTeachingBases { witness with academicStaff := true } := by
  intro ⟨⟨⟨_, h, _⟩, _⟩, _⟩
  cases h

end BihLaw.Findings.Bih0841
