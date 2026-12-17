import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0350: expelling a pupil of compulsory primary-school age: the teachers' council may expel any pupil for a serious breach, which ends his status in the school (Brčko Zakon o obrazovanju u osnovnim i srednjim školama čl. 86 st. 1 tač. f, st. 3; čl. 65 st. 1 tač. c) vs every pupil of compulsory age must be enrolled in and attend the school of his enrolment area (čl. 19 st. 2 and 3)

Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta
BiH 21/24, the official consolidated text, with the amending law 27/26 applied by hand in `corpus/`; the correction 35/26
concerns the Croatian edition only). None of the provisions used here was changed by 27/26. Formalized in MH-505.

čl. 86 st. 1: 'Odgojno-disciplinske mjere su: … e) premještaj u drugo odjeljenje škole ili u drugu najbližu osnovnu
školu i f) isključenje iz škole.' St. 3: 'Odgojno-disciplinske mjere iz stava 1 tački d), e) i f) ovog člana izriču se
za teže povrede discipline i obaveza učenika.' St. 4: the teachers' council decides; st. 5: the director issues the
rješenje. čl. 85: the closed list of serious breaches (čl. 83 st. 2: 'Teže povrede discipline propisuju se ovim
zakonom'), among them 'h) izazivanje i učestvovanje u tuči u školi ili na praksi'. čl. 65 st. 1: 'Status učenika
osnovne i srednje škole prestaje: … c) isključenjem iz škole'.
čl. 19 st. 1: 'Sve osnovne škole čiji je osnivač Distrikt imaju svoje upisno područje.' St. 2: 'Svi učenici u dobi
obaveznog osnovnog obrazovanja upisuju se u školu upisnog područja u kojem su nastanjeni.' St. 3: 'Pohađanje škole
upisnog područja je obavezno, osim ako učenik ne pohađa privatnu školu.' St. 4: the Department may, on the parent's
request, in exceptional cases, exempt the child from the duty of st. 2. St. 5: 'Podzakonskim aktom koji donosi Vlada
Distrikta utvrđuju se slučajevi u kojima dijete može pohađati školu drugog upisnog područja.'
Compulsory age: from the enrolment in the first grade (čl. 48 st. 4, six years by 1 April) to the end of the school year
in which the pupil turns 15 (čl. 55 st. 1); čl. 8 st. 1: 'Osnovno obrazovanje je obavezno.'

Modelling choices.
* Situation: a pupil of a school of the District: whether he is a pupil of a public primary school whose enrolment
  area is where he lives, whether he is of compulsory age, whether he has committed a serious breach of čl. 85, whether
  he attends a private school, whether the Department has exempted him under čl. 19 st. 4. Conduct: whether he is
  expelled (his status in the school ends, čl. 65 st. 1 tač. c, so he is neither enrolled in nor attends it for the
  school year the measure concerns, čl. 88 st. 2).
* čl. 86 st. 1 tač. f with st. 3 is a permission: for a serious breach the teachers' council may impose expulsion. Its
  words reach pupils of both levels; tač. e names 'drugu najbližu osnovnu školu', so the list is written for primary
  pupils too.
* čl. 19 st. 2 and 3 are a duty: the compulsory-age pupil is enrolled in and attends the school of the area where he
  lives. Its exceptions are kept apart (`Exception`): a private school (st. 3), the Department's exemption (st. 4), and
  the cases of the Government's bylaw (st. 5). That bylaw is not in `corpus/`, so whether it names expulsion as a case
  for attending another area's school is not known: it is an open term, and the theorem takes as a hypothesis that the
  witness is not such a case.
* One act, so posterior does not apply; no express clause; the scopes cross (a secondary pupil with a serious breach
  falls only under čl. 86, a well-behaved primary pupil only under čl. 19): `unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih0350

/-- A pupil of a school of Brčko District in a school year. -/
structure Pupil where
  /-- A pupil of a primary school founded by the District (čl. 19 st. 1) whose enrolment area is where he lives
  ('školu upisnog područja u kojem su nastanjeni', st. 2). -/
  areaPrimaryPupil : Bool
  /-- Of compulsory primary-school age ('u dobi obaveznog osnovnog obrazovanja': čl. 48 st. 4, čl. 55 st. 1). -/
  compulsoryAge : Bool
  /-- Has committed a serious breach of discipline and duties listed in čl. 85. -/
  seriousBreach : Bool
  /-- Attends a private school (čl. 19 st. 3). -/
  privateSchool : Bool
  /-- The Department has exempted him, on the parent's request, from the duty of st. 2 (čl. 19 st. 4). -/
  departmentExemption : Bool
  deriving Repr

/-- What happens to the pupil. -/
structure Outcome where
  /-- He is expelled from the school: his status in it ends (čl. 65 st. 1 tač. c). -/
  expelled : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)", article }

/-- čl. 19 st. 5: the cases, set by the Government's bylaw, in which a child may attend the school of another area. -/
def otherAreaCase : OpenTerm Pupil :=
  { term := "slučajevi u kojima dijete može pohađati školu drugog upisnog područja"
    source := src "čl. 19 st. 5"
    decidedBy := "the Government of the District, by the bylaw of čl. 19 st. 5 (not in corpus), applied by the school and the Department"
    why := "the law leaves the cases to a bylaw that is not in corpus; whether it names expulsion is not known" }

/-- čl. 86 st. 1: "Odgojno-disciplinske mjere su: … f) isključenje iz škole."; st. 3: "Odgojno-disciplinske mjere iz
stava 1 tački d), e) i f) ovog člana izriču se za teže povrede discipline i obaveza učenika."; čl. 65 st. 1 tač. c.

Conditions encoded: a pupil (of either level) who has committed a serious breach of čl. 85. Allows: expulsion. -/
def mayExpel : Norm Pupil Outcome :=
  { source := src "čl. 86 st. 1 tač. f"
    scope := fun p => p.seriousBreach = true
    deontic := .permission fun _ o => o.expelled = true }

/-- čl. 19 st. 2: "Svi učenici u dobi obaveznog osnovnog obrazovanja upisuju se u školu upisnog područja u kojem su
nastanjeni."; st. 3: "Pohađanje škole upisnog područja je obavezno, osim ako učenik ne pohađa privatnu školu."

Conditions encoded: a pupil of compulsory age, of the public primary school of the area where he lives. Exceptions:
a private school (st. 3), the Department's exemption (st. 4), a case of the bylaw of st. 5 (open term). Compliant: he
stays enrolled in and attends that school, so he is not expelled from it. -/
def mustAttendAreaSchool : Norm Pupil Outcome :=
  { source := src "čl. 19 st. 3"
    scope := fun p => p.areaPrimaryPupil = true ∧ p.compulsoryAge = true
    exceptions :=
      [ { source := src "čl. 19 st. 3", holds := fun p => p.privateSchool = true },
        { source := src "čl. 19 st. 4", holds := fun p => p.departmentExemption = true },
        { source := src "čl. 19 st. 5", holds := fun p => otherAreaCase.Holds p } ]
    deontic := .duty fun _ o => o.expelled = false }

/-- Witness: a 13-year-old seventh-grade pupil of the public primary school of the area where he lives starts a
fight at school (čl. 85 tač. h). -/
def witness : Pupil :=
  { areaPrimaryPupil := true, compulsoryAge := true, seriousBreach := true, privateSchool := false,
    departmentExemption := false }

theorem collide (hcase : ¬ otherAreaCase.Holds witness) :
    Collide mayExpel mustAttendAreaSchool witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨true⟩, rfl, fun h => Bool.noConfusion h⟩
  intro e he
  simp only [mustAttendAreaSchool, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact fun h => Bool.noConfusion h
  · exact fun h => Bool.noConfusion h
  · exact hcase

/-- A secondary-school pupil with a serious breach: under čl. 86 only. -/
def secondaryPupil : Pupil :=
  { areaPrimaryPupil := false, compulsoryAge := false, seriousBreach := true, privateSchool := false,
    departmentExemption := false }

/-- A compulsory-age primary pupil with no breach: under čl. 19 only. -/
def wellBehavedPupil : Pupil := { witness with seriousBreach := false }

/-- The witness in words: a 13-year-old seventh-grade pupil of the only public primary school of the enrolment area
where he lives starts a fight at school in November, a serious breach (čl. 85 tač. h). The teachers' council decides to
expel him (čl. 86 st. 1 tač. f, st. 3, st. 4), the director issues the rješenje (st. 5) and the school board dismisses
the appeal (čl. 87). He attends no private school, his parents asked the Department for no exemption (čl. 19 st. 4),
and (the hypothesis) the Government's bylaw of čl. 19 st. 5 does not make his case one for attending another area's
school. čl. 86 allows the school to expel him, which ends his status in it (čl. 65 st. 1 tač. c); čl. 19 st. 2 and 3
require him, a pupil of compulsory age (čl. 55 st. 1), to be enrolled in and attend that very school. One act, so
posterior does not apply; neither provision has a clause on priority; neither scope is narrower than the other, so
specialis does not decide. -/
theorem conflict (hcase : ¬ otherAreaCase.Holds witness) :
    GenuineConflict mayExpel mustAttendAreaSchool :=
  ⟨witness, collide hcase,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := secondaryPupil) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := wellBehavedPupil) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0350
