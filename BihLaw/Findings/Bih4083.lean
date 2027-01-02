import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4083: who adopts the programme of a non-formal adult course run by a secondary vocational school in Brčko: the school as organiser (Zakon o obrazovanju odraslih čl. 31 st. 2) or the competent minister (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 21 st. 1)

Formalized in MH-3553, in the shape of the certified BIH-1039 and BIH-1152.

* District law (50/18) čl. 31 st. 1: the Department adopts the programme 'ako je riječ o formalnom obrazovanju'; st. 2: 'Program
  neformalnog obrazovanja donosi organizator obrazovanja odraslih, a njim se utvrđuju nastavni sadržaji koji se realizuju u tom
  procesu.' Schools may organise non-formal education (čl. 10 st. 4, 'odgojno-obrazovne ustanove, škole'; čl. 13 st. 2 tač. a).
* Framework law (Službeni glasnik BiH 63/08) čl. 21 st. 1: 'Škole mogu organizirati obuku odraslih u okviru svojih registriranih
  djelatnosti, uz saglasnost nadležnih obrazovnih vlasti. Nadležni ministar donosi nastavni plan i program za obrazovanje i obuku
  odraslih.' 'Škole' are the secondary vocational schools of čl. 2 tač. b.

**Conduct**: who adopts the programme, the act of one body. The Department's approval of a new programme (čl. 34) leaves the programme
the organiser's. The two documents are read as one: each fixes contents, duration, form and conditions (District čl. 33 st. 1;
framework čl. 8 st. 4).

**The minister.** The District has no ministers. The framework law names the District among those who align their laws (čl. 24), so
'nadležni ministar' is read as whoever heads education there, in the District the head of the Department, who adopts the curricula of
formal adult education (čl. 9 st. 1). The result does not depend on who it is, only on its not being the school. Were the sentence
empty in the District for want of a minister, nothing would collide (`apart_without_minister`).

**The reach of framework čl. 21 st. 1** is a parameter, as in BIH-1039. Taken: all vocational training of adults a school runs (no limit in
the words; čl. 2 tač. a counts 'stručnu obuku djece i odraslih' and čl. 4 st. 3 'druge aktivnosti koje obezbjeđuju
kontinuirano/cjeloživotno učenje'). On the narrow reach, programmes that lead to a qualification, the conflict remains for such a
non-formal course (`conflict_narrow`): non-formal programmes include 'dokvalifikacije' and 'osposobljavanja' (District čl. 37 tač. b, c),
and 'kvalifikacije mogu se steći formalnim i neformalnim obrazovanjem' (čl. 45 st. 3).

**Priority.** Two legal orders, no clause of either act gives way. Framework čl. 24 and the Statut of the District čl. 1 st. 4 ('moraju
biti u skladu s važećim zakonima … institucija Bosne i Hercegovine') say which law must be followed, which does not settle a collision.
Whether the State may regulate this matter is a constitutional question not decided here.
-/

namespace BihLaw.Findings.Bih4083

/-- A programme of an adult course in the District that has to be adopted. -/
structure Course where
  /-- The organiser is a secondary vocational school (framework čl. 2 tač. b) acting within its registered activity and with the
  authorities' consent (framework čl. 21 st. 1). -/
  byVocationalSchool : Bool
  /-- Formal education (District čl. 9), not non-formal (čl. 10). -/
  formal : Bool
  /-- Vocational training, the framework law's subject (čl. 1, čl. 2 tač. a), not, for example, a hobby course. -/
  vocational : Bool
  /-- It leads to a qualification (District čl. 45 st. 3). -/
  givesQualification : Bool
  deriving Repr

inductive Adopter where
  | organiser
  /-- The 'nadležni ministar', in the District the head of the Department for education. -/
  | minister
  deriving DecidableEq, Repr

inductive Reach where
  | allTraining
  | qualificationsOnly
  deriving DecidableEq, Repr

def Reach.covers : Reach → Course → Prop
  | .allTraining, c => c.vocational = true
  | .qualificationsOnly, c => c.vocational = true ∧ c.givesQualification = true

/-- District čl. 31 st. 2 (quoted above). Conditions: a non-formal programme. Compliant: the organiser adopts it. -/
def organiserAdopts : Norm Course Adopter :=
  (fixes
    { jurisdiction := .brcko, rank := .law,
      act := "Zakon o obrazovanju odraslih u Brčko distriktu Bosne i Hercegovine",
      gazette := "Službeni glasnik Brčko distrikta BiH 50/18",
      article := "čl. 31 st. 2" }
    (fun c => c.formal = false) Adopter.organiser).toNorm

def frameworkSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08",
    article := "čl. 21 st. 1" }

/-- Framework čl. 21 st. 1, second sentence (quoted above). Conditions: adult training a vocational school organises, within the
reach `r`. Compliant: the minister adopts the programme. -/
def ministerAdopts (r : Reach) : Norm Course Adopter :=
  (fixes frameworkSource (fun c => c.byVocationalSchool = true ∧ r.covers c) Adopter.minister).toNorm

theorem genuine_of (r : Reach) (c : Course) (hv : c.byVocationalSchool = true) (hf : c.formal = false)
    (hr : r.covers c) : GenuineConflictAt organiserAdopts (ministerAdopts r) c :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hf, Norm.applies_of_no_exceptions rfl ⟨hv, hr⟩,
    fun _ ⟨h1, h2⟩ => Adopter.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A secondary technical school in Brčko runs a non-formal welding course for adults that gives no qualification. -/
def weldingCourse : Course :=
  { byVocationalSchool := true, formal := false, vocational := true, givesQualification := false }

/-- The course is non-formal (District čl. 31 st. 2: the school adopts its programme) and is training of adults by a vocational
school (framework čl. 21 st. 1: the minister adopts it). No adoption honours both. -/
theorem conflict : GenuineConflict organiserAdopts (ministerAdopts .allTraining) :=
  ⟨weldingCourse, genuine_of .allTraining weldingCourse rfl rfl rfl⟩

/-- On the narrow reach the conflict remains for a non-formal course that leads to a qualification. -/
theorem conflict_narrow : GenuineConflict organiserAdopts (ministerAdopts .qualificationsOnly) :=
  ⟨{ weldingCourse with givesQualification := true }, genuine_of .qualificationsOnly _ rfl rfl ⟨rfl, rfl⟩⟩

/-- On the narrow reach a course without a qualification is under the District rule alone. -/
theorem apart_on_narrow_reach (c : Course) (h : c.givesQualification = false) :
    ¬ Collide organiserAdopts (ministerAdopts .qualificationsOnly) c :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.2)

/-- Control: other organisers are not addressees of the framework law. -/
theorem apart_for_other_organisers (r : Reach) (c : Course) (h : c.byVocationalSchool = false) :
    ¬ Collide organiserAdopts (ministerAdopts r) c :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

/-- The reading not taken: the sentence governs only where there is a minister, so never in the District. -/
def onlyWhereMinister (r : Reach) : Norm Course Adopter :=
  { ministerAdopts r with exceptions := [{ source := frameworkSource, holds := fun _ => True }] }

theorem apart_without_minister (r : Reach) : ¬ GenuineConflict organiserAdopts (onlyWhereMinister r) :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.mem_singleton.2 rfl) trivial

end BihLaw.Findings.Bih4083
