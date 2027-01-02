import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0865: Pupils of vocational and art schools who achieved excellent success throughout secondary education are exempt from the final exam (Kanton 10 Zakon o srednjem školstvu čl. 90 st. 4, st. 3) vs secondary vocational education and training ends by taking the final exam/matura (Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 11 st. 2)

Formalized in MH-3027. The cantonal act is read in 12/04 with 12/08 applied (corpus `meta.json`; articles in its numbering
after 12/08).

Okvirni zakon o srednjem stručnom obrazovanju i obuci (63/08), čl. 11 st. 2: 'Srednje stručno obrazovanje i obuka
završavaju se polaganjem završnog ispita/mature.' st. 3: 'Pravila i procedure ocjenjivanja i ispitivanja određuju nadležne
obrazovne vlasti …'. čl. 2 tač. b: the institutions are secondary schools organised 'kao srednja tehnička i stručna škola,
umjetnička škola, škole posebne namjene i druge vrste škola'. čl. 24: the cantons' laws 'bit će usaglašeni'.

Zakon o srednjem školstvu čl. 90 st. 1: 'Na kraju srednjoškolskog obrazovanja učenik polaže maturu ili završni ispit.'
st. 3: 'Završni ispit polaže učenik strukovne i umjetničke škole.' st. 4: 'Učenik koji je tijekom cijelog srednjoškolskog
obrazovanja postigao odličan uspjeh oslobađa se polaganja mature, odnosno završnog ispita.' st. 5: the minister lays down
'Uvjete, način i postupak polaganja'. čl. 15: gymnasiums, vocational and art schools. čl. 85 st. 3: excellent general
success is an average of at least 4,50.

Pravilnik o polaganju mature i završnog ispita (Narodne novine HBŽ 7/05, 5/11, 10/17, 12/17) čl. 14: exempt are pupils of
four-year schools 'koji su sve razrede završili s odličnim uspjehom i završni rad je ocijenjen ocjenom odličan (5)', and
pupils of crafts, industrial and other vocational schools with practical teaching who also had excellent success in it in
every grade. čl. 27 st. 3: they get a certificate with the note that they were exempt. čl. 11 st. 7: a pupil whose paper
fails 'ne može pristupiti ostalim dijelovima mature, odnosno završnog ispita'.

Modelling choices (the framework norm as in BIH-0559 and BIH-0700).
* Situation: a pupil completing a secondary school of the canton. Conduct: how the pupil completes (`Completion`).
* 'Završavaju se polaganjem' is read as a requirement. čl. 11 st. 3 leaves to the authorities the rules and procedures of
  examining; an exemption removes the exam st. 2 requires, so st. 3 is not encoded as an exception.
* The permission is the law's own (čl. 90 st. 4): excellent success throughout, nothing else. The rulebook adds the final
  paper and the practical teaching. Whether a rulebook may add to the law is not decided: the witness meets both, and
  `conflict_with_rulebook` proves the conflict for the permission so narrowed.
* **The final paper as a part of the exam** (`Reading`). Rulebook čl. 11 st. 7 ('ostalim dijelovima') treats it so; čl. 14
  and 27 still say that the pupil is exempt from taking the exam. On the `separate` reading, taken as in BIH-0559 on the
  law's words 'oslobađa se polaganja … završnog ispita', the exempted pupil does not take the exam. If the paper alone
  were the taking of the exam, the permission of the rulebook would not collide (`no_conflict_partOfExam`), while the
  law's, which asks for no paper, would (`conflict_law_partOfExam`).
* Binding force: 63/08 čl. 24. Whether the State could bind the cantons in secondary education is a constitutional
  question this module does not decide. No clause of either act yields to the other.
-/

namespace BihLaw.Findings.Bih0865

/-- The kinds of school of čl. 15 and čl. 22 st. 3. -/
inductive School where
  /-- strukovna škola, četverogodišnja (tehnička i druga) -/
  | vocationalFourYear
  /-- obrtnička, industrijska i druga strukovna škola s praktičnom nastavom -/
  | vocationalPractical
  /-- umjetnička škola -/
  | art
  /-- gimnazija -/
  | gymnasium
  deriving Repr, DecidableEq

/-- A school of 63/08 čl. 2 tač. b. -/
def School.isVet : School → Bool
  | .gymnasium => false
  | _ => true

/-- A pupil completing a secondary school of Kanton 10. -/
structure Pupil where
  school : School
  /-- 'tijekom cijelog srednjoškolskog obrazovanja postigao odličan uspjeh' (čl. 90 st. 4). -/
  excellentThroughout : Bool
  /-- The final paper was made and graded 'odličan (5)' (rulebook čl. 14). -/
  paperExcellent : Bool
  /-- Excellent success in practical teaching in every grade (rulebook čl. 14, second indent). -/
  practicalExcellent : Bool
  deriving Repr

/-- How the pupil completes secondary education. -/
inductive Completion where
  /-- The pupil takes the final exam or matura. -/
  | byExam
  /-- The pupil is exempted from taking it. -/
  | exempted
  deriving Repr, DecidableEq

/-- Whether the final paper is the taking of the exam. -/
inductive Reading where
  /-- The exempted pupil does not take the exam, whatever the paper is. -/
  | separate
  /-- A paper graded excellent counts as the exam taken. -/
  | partOfExam
  deriving Repr, DecidableEq

/-- 63/08 čl. 11 st. 2: 'Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature.'

Conditions encoded: a pupil of a school of čl. 2 tač. b. Compliant: completion by taking the exam; on the `partOfExam`
reading also an exemption after an excellent paper. -/
def framework (r : Reading) : Norm Pupil Completion :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 63/08",
        article := "čl. 11 st. 2" }
    scope := fun p => p.school.isVet = true
    deontic := .duty fun p c => c = .byExam ∨ (r = .partOfExam ∧ p.paperExcellent = true) }

def k10Source : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o srednjem školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08",
    article := "čl. 90 st. 4" }

/-- Kanton 10 čl. 90 st. 4: 'Učenik koji je tijekom cijelog srednjoškolskog obrazovanja postigao odličan uspjeh oslobađa se
polaganja mature, odnosno završnog ispita.'

Condition encoded: excellent success throughout, in any school of the canton. Allowed: completion without the exam. -/
def exemption : Norm Pupil Completion :=
  { source := k10Source
    scope := fun p => p.excellentThroughout = true
    deontic := .permission fun _ c => c = .exempted }

/-- The same permission with the conditions rulebook čl. 14 adds: a paper graded 5 and, in schools with practical
teaching, excellent success in it. -/
def exemptionWithRulebook : Norm Pupil Completion :=
  { source := k10Source
    scope := fun p => p.excellentThroughout = true ∧ p.paperExcellent = true ∧
      (p.school = .vocationalPractical → p.practicalExcellent = true)
    deontic := .permission fun _ c => c = .exempted }

/-- Witness: a pupil of a school of kind `k` with excellent success in every grade, an excellent final paper and
excellent practical teaching. -/
def witness (k : School) : Pupil :=
  { school := k, excellentThroughout := true, paperExcellent := true, practicalExcellent := true }

theorem exempted_not_exam (p : Pupil) :
    ¬ (Completion.exempted = .byExam ∨ (Reading.separate = .partOfExam ∧ p.paperExcellent = true)) := by
  intro h
  rcases h with h | h
  · cases h
  · cases h.1

theorem conflict_of_vet {k : School} (hk : k.isVet = true) : GenuineConflict (framework .separate) exemption :=
  ⟨witness k, ⟨Norm.applies_of_no_exceptions rfl hk, Norm.applies_of_no_exceptions rfl rfl,
      ⟨.exempted, rfl, exempted_not_exam _⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A pupil of a four-year technical school in Livno, excellent in all four grades and with an excellent final paper,
may complete without the final exam (Kanton 10 čl. 90 st. 4); 63/08 has vocational education end by taking it. The
permission allows what the duty forbids. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .separate) exemption :=
  conflict_of_vet (k := .vocationalFourYear) rfl

/-- The same when the conditions of rulebook čl. 14 are added to the law's, in every vocational and art school. -/
theorem conflict_with_rulebook {k : School} (hk : k.isVet = true) :
    GenuineConflict (framework .separate) exemptionWithRulebook :=
  ⟨witness k, ⟨Norm.applies_of_no_exceptions rfl hk, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun _ => rfl⟩,
      ⟨.exempted, rfl, exempted_not_exam _⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if an excellent paper were the exam taken, the exemption under the rulebook would collide nowhere. -/
theorem no_conflict_partOfExam : ¬ GenuineConflict (framework .partOfExam) exemptionWithRulebook := by
  intro ⟨_, ⟨_, ⟨⟨_, hp, _⟩, _⟩, ⟨_, _, hn⟩⟩, _⟩
  exact hn (Or.inr ⟨rfl, hp⟩)

/-- On that reading too the law's own words collide: čl. 90 st. 4 exempts a pupil whose paper is not excellent. -/
theorem conflict_law_partOfExam : GenuineConflict (framework .partOfExam) exemption :=
  ⟨{ witness .vocationalFourYear with paperExcellent := false },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      ⟨.exempted, rfl, by
        intro h
        rcases h with h | h
        · cases h
        · exact Bool.noConfusion h.2⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: 63/08 does not reach gymnasium pupils. -/
theorem no_collision_gymnasium (r : Reading) (p : Pupil) (hp : p.school = .gymnasium) :
    ¬ Collide (framework r) exemption p := by
  intro ⟨⟨h, _⟩, _⟩
  simp only [framework, hp] at h
  exact Bool.noConfusion h

/-- Control: a pupil with one grade below excellent is not exempted. -/
theorem no_collision_not_excellent (r : Reading) (k : School) :
    ¬ Collide (framework r) exemption { witness k with excellentThroughout := false } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0865
