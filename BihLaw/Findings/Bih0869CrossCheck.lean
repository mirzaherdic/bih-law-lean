import BihLaw.Defeasible

/-!
# BIH-0869, cross-check (MH-3694)

Written from the claim and the articles' text alone, before the first module was opened; what was added
after the comparison is marked.
The framework law keeps the term 'univerzitet' for institutions that meet both its limbs; the canton lets a university
in the field of arts be founded without the second one. Framework čl. 63 st. 1 binds the cantonal laws to it.
-/

namespace BihLaw.Findings.Bih0869CrossCheck

open BihLaw

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def kanton10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o visokom obrazovanju"
    gazette := "Narodne novine Hercegbosanske županije 9/09", article }

/-- čl. 65: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalExcluded {S : Type} (theological : S → Prop) : Exception S :=
  { source := okvirni "čl. 65 st. 1", holds := theological }

/-- Canton čl. 163: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.'
Missed in the blind version and added after the comparison; the witness is no such institution. -/
def cantonTheological {S : Type} (theological : S → Prop) : Exception S :=
  { source := kanton10 "čl. 163", holds := theological }

/-- An institution whose founding, and licence as a university, is decided. -/
structure Institution where
  /-- a theological faculty, college or academy (framework law čl. 65) -/
  theological : Bool
  /-- the law of Kanton 10 governs the institution: čl. 1 'na području Hercegbosanske županije', čl. 2 st. 1, and no
  founders' agreement under čl. 15 st. 5 or 157 st. 6 chooses another law -/
  underCantonalLaw : Bool
  /-- teaching and research with the aims both laws list (framework čl. 10 st. 2, first limb; canton čl. 10 st. 2) -/
  teachingAndResearchAims : Bool
  /-- academic degrees of all three cycles -/
  threeCycles : Bool
  /-- different study programmes carried out -/
  programmes : Nat
  /-- how many of the listed scientific areas they come from (natural, technical, biomedicine and health, biotechnical,
  social sciences, humanities) -/
  listedAreas : Nat
  /-- a university in the field of arts ('sveučilište u polju umjetnosti') -/
  fieldOfArts : Bool
  /-- areas of art with all three levels of study -/
  artAreas : Nat
  /-- the other conditions of founding (canton čl. 15 to 19: request, elaborate, guarantees, consent) are met -/
  otherFoundingConditions : Bool

inductive Act where
  /-- found and license it as a university -/
  | asUniversity
  /-- not as a university -/
  | notAsUniversity
  deriving DecidableEq

/-- Framework čl. 10 st. 2: 'Termin «univerzitet»: – ograničen je na visokoškolske ustanove koje se bave i nastavnim i
istraživačkim radom, koje nude akademske stepene sva tri ciklusa, sa ciljevima …; – odnosi se na visokoškolsku ustanovu
koja realizira najmanje pet različitih studijskih programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke
nauke, biomedicina i zdravstvo, biotehničke nauke, društvene nauke i humanističke nauke.' Both limbs are needed, and
st. 1 knows only universities and colleges, so an institution without them may not be one under that name. -/
def termUniversity : Norm Institution Act where
  source := okvirni "čl. 10 st. 2"
  scope _ := True
  exceptions := [theologicalExcluded fun s => s.theological = true]
  deontic := .duty fun s c => c = .asUniversity →
    s.teachingAndResearchAims = true ∧ s.threeCycles = true ∧ 5 ≤ s.programmes ∧ 3 ≤ s.listedAreas

/-- Canton čl. 10 st. 3: 'Izuzetno od stavka (1) ovog članka sveučilište u polju umjetnosti može se osnovati ako ima sve
tri razine studija iz najmanje tri područja umjetnosti.' (The conditions it departs from stand in st. 2; 'stavka (1)' looks
like a slip.) The licence states the kind of institution (čl. 33 st. 2). -/
def artsUniversity : Norm Institution Act where
  source := kanton10 "čl. 10 st. 3"
  scope s := s.underCantonalLaw = true ∧ s.fieldOfArts = true ∧ s.threeCycles = true ∧ 3 ≤ s.artAreas ∧
    s.otherFoundingConditions = true
  exceptions := [cantonTheological fun s => s.theological = true]
  deontic := .permission fun _ c => c = .asUniversity

/-- An arts institution with six programmes of all levels in three areas of art. It is counted as one listed area, so that
the result does not depend on whether study of the arts may count as humanities. -/
def witness : Institution :=
  { theological := false, underCantonalLaw := true, teachingAndResearchAims := true, threeCycles := true
    programmes := 6, listedAreas := 1, fieldOfArts := true, artAreas := 3, otherFoundingConditions := true }

/-- The witness: an arts institution in the canton with all three levels in three areas of art, all other conditions met,
and at most one of the six listed scientific areas. Canton čl. 10 st. 3 lets it be founded as a university; framework
čl. 10 st. 2 keeps that term for institutions with three listed areas. Different legal orders, no clause giving way. -/
theorem conflict : GenuineConflict artsUniversity termUniversity := by
  refine ⟨witness, ⟨⟨by simp [artsUniversity, witness], by simp [artsUniversity, cantonTheological, witness]⟩,
    ⟨trivial, ?_⟩, .asUniversity, rfl, ?_⟩, ?_⟩
  · simp [termUniversity, theologicalExcluded, witness]
  · simp [termUniversity, witness]
  · exact unsettled_of_order_ne (by simp [artsUniversity, termUniversity, okvirni, kanton10])
      (fun h => h) (fun h => h)

/-- Control: an arts university that also has five programmes in three listed areas keeps both. -/
theorem no_collision_if_framework_met (s : Institution) (ha : s.teachingAndResearchAims = true)
    (hp : 5 ≤ s.programmes) (hl : 3 ≤ s.listedAreas) : ¬ Collide artsUniversity termUniversity s := by
  rintro ⟨h, _, c, _, hn⟩
  exact hn fun _ => ⟨ha, h.1.2.2.1, hp, hl⟩

/-- The framework norm if its second limb ('odnosi se na') only described universities and limited nothing. -/
def firstLimbOnly : Norm Institution Act :=
  { termUniversity with deontic := .duty fun s c => c = .asUniversity →
      s.teachingAndResearchAims = true ∧ s.threeCycles = true }

/-- Control for the reading not taken: then an arts university that teaches and researches with the listed aims collides
with nothing. -/
theorem no_collision_if_second_limb_describes (s : Institution) (ha : s.teachingAndResearchAims = true) :
    ¬ Collide artsUniversity firstLimbOnly s := by
  rintro ⟨h, _, c, _, hn⟩
  exact hn fun _ => ⟨ha, h.1.2.2.1⟩

end BihLaw.Findings.Bih0869CrossCheck
