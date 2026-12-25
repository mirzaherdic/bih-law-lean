import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1887: professional-pedagogical supervision of primary and secondary schools in Srednjobosanski kanton, by the school institutes (Zakon o osnovnoj školi čl. 68 st. 3, Zakon o srednjoj školi čl. 96 st. 3) vs 'stručno-pedagoški nadzor' among the tasks of the Ministry of Education (Zakon o organizovanju i djelokrugu kantonalnih ministarstava čl. 12)

Rejected candidate, proved here (MH-1387).

* Zakon o osnovnoj školi (11/01, 17/04) čl. 68 st. 3: 'Stručni pedagoški nadzor obavljaju zavodi za školstvo, u skladu s propisima koje donosi Ministarstvo.'
* Zakon o srednjoj školi (11/01, 17/04) čl. 96 st. 3: 'Stručni pedagoški nadzor obavljat će zavodi za školstvo u skladu s propisima koje donosi Ministarstvo.'
  čl. 98 st. 4: until the canton founds its institute, those of Sarajevo and Mostar are used; so 'obavljat će' is a rule for today, not an announcement.
* Zakon o organizovanju … (ZOD; čl. 12 as replaced by 11/19): 'Ministarstvo obrazovanja, nauke, mladih, kulture i sporta obavlja upravne, stručne i druge
  poslove utvrđene zakonom … i to: … inspekcijski i stručno-pedagoški nadzor'.
* Zakon o predškolskom odgoju i obrazovanju (10/17, 11/21) čl. 49 st. 3: 'Stručni nadzor predškolskih ustanova provodit će Ministarstvo na osnovu
  pravilnika o stručno-pedagoškom nadzoru …'.
* Zakon o obrazovanju odraslih osoba (5/17, 10/21) čl. 42 st. 1: 'Upravni i stručni nadzor nad radom organizatora obrazovanja odraslih osoba provodi Ministarstvo.'

Question of the issue: what does 'poslove utvrđene zakonom' do? It ties the list to the laws on the single fields: the Ministry does the supervision those laws give it.
* The words keep content: both laws of 2017, in force when 11/19 was adopted, give the Ministry this supervision. BIH-1260 went the other way because there
  the narrow reading left the words without content.
* čl. 12 does not say that the Ministry supervises every school, or name primary or secondary schools in this item. The same item names inspection,
  which also follows special laws. BIH-0400 and BIH-1808 were read the same way.
`compatible` proves that then nothing collides; `item_not_empty` that the item keeps cases; `literal_genuine` records the reading not followed (the Ministry
supervises all levels): the school laws are special, čl. 12 is later, so nothing would settle it.

Modelling choices. Situation: the supervision of one institution, by the law it falls under. Conduct: the body that carries it out.
-/

namespace BihLaw.Findings.Bih1887

open BihLaw

/-- Who carries out the supervision. -/
inductive Body where
  /-- 'zavodi za školstvo' -/
  | institute
  /-- 'Ministarstvo obrazovanja, nauke, mladih, kulture i sporta' -/
  | ministry
  deriving DecidableEq, Repr

/-- The institution supervised, by the law that governs its supervision. -/
inductive Institution where
  | primarySchool
  | secondarySchool
  | preschool
  | adultEducation
  deriving DecidableEq, Repr

/-- The body to which the law on the institution gives the supervision (the four provisions quoted above). -/
def competent : Institution → Body
  | .primarySchool => .institute
  | .secondarySchool => .institute
  | .preschool => .ministry
  | .adultEducation => .ministry

/-- Zakon o osnovnoj školi čl. 68 st. 3 and Zakon o srednjoj školi čl. 96 st. 3 (quoted above).

Conditions encoded: a primary or a secondary school in the canton. Compliant: an institute supervises. `enacted`: the year of 11/01 (the day is not needed:
only the order to 11/19 matters). -/
def schoolLaws : Norm Institution Body :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o osnovnoj školi; Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04",
        article := "čl. 68 st. 3; čl. 96 st. 3" }
    enacted := 20010101
    scope := fun i => i = .primarySchool ∨ i = .secondarySchool
    deontic := .duty fun _ b => b = .institute }

/-- ZOD čl. 12 (quoted above).

Conditions encoded: supervision that a law gives to the Ministry ('utvrđene zakonom'). Compliant: the Ministry supervises. -/
def ministryTask : Norm Institution Body :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave Srednjobosanskog kantona",
        gazette := "Službene novine Srednjobosanskog kantona 15/12, 11/19",
        article := "čl. 12" }
    enacted := 20191108
    scope := fun i => competent i = .ministry
    deontic := .duty fun _ b => b = .ministry }

/-- No institution falls under both. The rejection of BIH-1887, proved. -/
theorem compatible (i : Institution) : ¬ Collide schoolLaws ministryTask i := by
  rintro ⟨⟨h | h, _⟩, ⟨h', _⟩, _⟩ <;> subst h <;> exact Body.noConfusion h'

theorem no_genuine : ¬ GenuineConflict schoolLaws ministryTask :=
  fun ⟨i, h, _⟩ => compatible i h

/-- The item is not empty on this reading: preschools and adult education. -/
theorem item_not_empty : ministryTask.applies .preschool ∧ ministryTask.applies .adultEducation :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl⟩

/-- ZOD čl. 12 on the candidate's reading: the Ministry supervises every institution. -/
def ministryAll : Norm Institution Body :=
  { ministryTask with scope := fun _ => True }

/-- On that reading the laws would conflict, for instance on a teacher's lessons in a primary school: the earlier laws are special, the later one
general. The rejection rests on the reading of 'poslove utvrđene zakonom'. -/
theorem literal_genuine : GenuineConflict schoolLaws ministryAll :=
  ⟨.primarySchool,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl trivial,
      fun _ ⟨h, h'⟩ => Body.noConfusion (h.symm.trans h')⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, .preschool, trivial, fun h => by rcases h with h | h <;> cases h⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih1887
