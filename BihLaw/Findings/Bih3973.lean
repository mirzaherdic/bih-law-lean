import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3973: cleaners of a private preschool institution: the same staffing standards as a public one (Zakon o predškolskom odgoju i obrazovanju čl. 13 st. 2) vs as the private institution needs (Pedagoški standardi i normativi čl. XIII st. 13)

Formalized in MH-3212.

Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26):
* čl. 13 st. 2: 'Javne i privatne predškolske ustanove osnivaju se i rade pod jednakim pedagoškim, kadrovskim, prostornim i programskim
  standardima, u skladu s pedagoškim standardima i normativima te razlike među njima mogu postojati isključivo u pogledu osnivača i izvora
  finansiranja.'
* čl. 1 st. 3: 'Principi, ciljevi i standardi utvrđeni ovim Zakonom i na osnovu ovog Zakona u praktičnoj primjeni ne mogu se smanjivati.'

Pedagoški standardi i normativi za predškolski odgoj i obrazovanje (27/18, 31/21, 26/22, 25/25):
* čl. XIII st. 13, 'Uslovi angažmana prema kapacitetu ustanove': '5. Spremačica 1 Na 300m² unutrašnjeg prostora ili po potrebi privatnih
  predškolskih ustanova*'. The same words stand for the steward, the caretaker and the laundress.
* čl. XIII st. 14: 'U izuzetnim slučajevima gdje je brojnost djece do 60 upisanih, … ostalo tehničko osoblje angažira [se] po potrebi ustanove'.

Modelling choices.
* Situation: a private institution, its indoor area, the children enrolled, the number of cleaners it finds it needs. Conduct: the number of
  cleaners it engages.
* **'Jednaki kadrovski standardi'**: a private institution must keep to the number that binds a public one of the same size. Up to 60 children
  that number is the need here too (st. 14), so no difference arises (`no_collision_small`).
* **What '1 na 300 m²' asks of a public institution**: one for each full 300 m² at least, one for each 300 m² begun at most; on a multiple of
  300 the number is exact. Whether the figure is meant as a floor or as a ceiling does not matter: read only as a floor it collides with a smaller need
  (`conflict_floor`), read only as a ceiling with a larger one (`conflict_ceiling`).
* **The reading that removes the conflict**: 'u skladu s pedagoškim standardima i normativima' leaves to the standards what equality means,
  different numbers included. Then nothing collides (`no_collision_if_referral`). Not taken: the same sentence allows differences 'isključivo'
  as to founder and source of funds, and a number of staff is neither; read so, those words would forbid nothing.
* Expert associates (standards čl. XI st. 15, 'po potrebi i mogućnosti privatne ustanove') are left out: for public institutions čl. XI st. 1
  and 2 are mostly permissions too, and the table of st. 8 names both kinds.

Law čl. 96 st. 2: 'Do donošenja Pedagoških standarda i normativa iz člana 35. ovog Zakona primjenjivat će se postojeći Pedagoški
standardi i normativi za predškolski odgoj i obrazovanje („Službeni glasnik Unsko-sanskog kantona“, broj: 27/18, 31/21, 26/22 i 25/25).'
The standards apply only until new ones are adopted (`newStandards`), and stay a bylaw: the clause keeps them in application and does not
raise their rank (the reading of BIH-0286).

Priority: a law against the bylaw it keeps in application. *Superior* names the law and does not settle; *specialis* and *posterior* do not
reach across ranks; neither text has a clause giving way to the other (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih3973

/-- A preschool institution and what decides how many cleaners it engages. -/
structure Institution where
  isPrivate : Bool
  /-- Indoor area in m². -/
  area : Nat
  /-- Children enrolled. -/
  enrolled : Nat
  /-- The number of cleaners the institution finds it needs. -/
  need : Nat
  /-- New standards under the law have been adopted (čl. 96 st. 2). -/
  newStandards : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26",
    article := article }

def standardsSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25",
    article := article }

/-- The number that binds a public institution: one cleaner per 300 m² (čl. XIII st. 13), and up to 60 children the need (st. 14). -/
def publicNumber (i : Institution) (cleaners : Nat) : Prop :=
  if i.enrolled ≤ 60 then cleaners = i.need
  else i.area / 300 ≤ cleaners ∧ cleaners ≤ (i.area + 299) / 300

/-- Law čl. 13 st. 2: a private institution works under the staffing standards of a public one.
Conditions encoded: a private institution, while the standards whose number is compared apply. -/
def lawEqual : Norm Institution Nat :=
  { source := lawSource "čl. 13 st. 2"
    scope := fun i => i.isPrivate = true ∧ i.newStandards = false
    deontic := .duty publicNumber }

/-- Standards čl. XIII st. 13, item 5: 'ili po potrebi privatnih predškolskih ustanova'.
Conditions encoded: a private institution; no new standards yet. Allowed: as many cleaners as it needs. -/
def standardsNeed : Norm Institution Nat :=
  { source := standardsSource "čl. XIII st. 13"
    scope := fun i => i.isPrivate = true ∧ i.newStandards = false
    deontic := .permission fun i cleaners => cleaners = i.need }

/-- Witness: a private kindergarten with 100 children and 600 m² indoors, which finds that one cleaner is enough. -/
def witness : Institution :=
  { isPrivate := true, area := 600, enrolled := 100, need := 1, newStandards := false }

/-- In the witness the standards allow one cleaner; a public kindergarten of that size must have two, and the law puts the private one under
the same standard. -/
theorem conflict : GenuineConflict lawEqual standardsNeed :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨1, rfl, fun h => by
        simp [publicNumber, witness] at h⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The figure read only as a floor for public institutions. -/
def lawFloor : Norm Institution Nat :=
  { lawEqual with deontic := .duty fun i n => 60 < i.enrolled → i.area / 300 ≤ n }

/-- The figure read only as a ceiling for public institutions. -/
def lawCeiling : Norm Institution Nat :=
  { lawEqual with deontic := .duty fun i n => 60 < i.enrolled → n ≤ (i.area + 299) / 300 }

theorem conflict_floor : GenuineConflict lawFloor standardsNeed :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨1, rfl, fun h => absurd (h (by decide)) (by decide)⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Witness: the same kindergarten, finding that it needs three. -/
theorem conflict_ceiling : GenuineConflict lawCeiling standardsNeed :=
  ⟨{ witness with need := 3 },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨3, rfl, fun h => absurd (h (by decide)) (by decide)⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: up to 60 children public institutions engage cleaners by need too, and nothing collides. -/
theorem no_collision_small (i : Institution) (h : i.enrolled ≤ 60) : ¬ Collide lawEqual standardsNeed i := by
  intro ⟨_, _, n, hn, hnot⟩
  apply hnot
  show publicNumber i n
  unfold publicNumber
  rw [if_pos h]
  exact hn

/-- The reading not taken: the law leaves to the standards what each kind of institution must have, so a private one keeps to čl. 13 st. 2
by engaging what the standards let it. -/
def lawReferral : Norm Institution Nat :=
  { lawEqual with deontic := .duty fun i n => publicNumber i n ∨ n = i.need }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_referral : ¬ GenuineConflict lawReferral standardsNeed := by
  intro ⟨_, ⟨_, _, _, hn, hnot⟩, _⟩
  exact hnot (Or.inr hn)

end BihLaw.Findings.Bih3973
