import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0300, cross-check (MH-511)

Second formalization, written without reading `BihLaw.Findings.Bih0300` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim (the finding's `defect`) and the
text in `corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20, 55/23, 59/26
applied by hand, as the corpus records).

**The law.** Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20,
92/20, 55/23, 59/26):

* čl. 84 st. 1: "Učenik, odnosno roditelj može u toku školovanja podnijeti zahtjev za prelazak u drugu
  školu radi završavanja početog školovanja."
* čl. 84 st. 2: "Učenik iz stava 1. koji prelazi u drugu školu ima obavezu da polaže dopunske ispite iz
  predmeta koji nisu bili utvrđeni nastavnim planom i programom koji je učenik počeo da savladava, u
  rokovima i na način utvrđen odlukom nastavničkog vijeća."
* čl. 84 st. 7: "Škola će omogućiti prelazak učenika iz škole i nastavak školovanja u drugoj školi ako je
  mjesto u kojem se nalazi škola postalo mjesto prebivališta roditelja učenika, što se dokazuje
  uvjerenjem o prebivalištu učenika i roditelja."
* čl. 84 st. 9: "Učeniku iz stava 7. ovog člana dozvoliće se nastavak školovanja u drugoj školi, ako u
  mjestu u koje učenik prelazi ne postoji škola koju je prethodno pohađao, uz obavezu da položi ispite iz
  predmeta koji nisu bili zastupljeni u školi iz koje dolazi."
* čl. 84 st. 11: "Učenici iz st. 3, 4, 6. i 7. ovog člana obavezni su da polože razliku predmeta
  najkasnije do 30. aprila tekuće školske godine, a ako razliku predmeta ne polože do tog roka, gube
  status redovnih učenika."
* čl. 48 st. 1: "Školska godina traje od 1. septembra do 31. avgusta naredne kalendarske godine."
* čl. 80 st. 11 (the only provision found that moves exam deadlines): "U slučaju proglašenja vanredne
  situacije ili u slučaju proglašenja vanrednog stanja i u drugim opravdanim slučajevima, ministar, uz
  saglasnost Vlade, donosi naredbu kojom određuje rokove za polaganje ispita iz stava 1. ovog člana."
  Encoded as an exception (a minister's order fixing other deadlines); the witness has none.

The rulebook (Pravilnik o ocjenjivanju učenika u nastavi i polaganju ispita u srednjoj školi, 24/19)
čl. 41 confirms that the receiving school sets these exams: "Допунски испит се може полагати у
трајању, на начин и по програму који утврди наставничко вијеће школе."

**Days.** A day is counted within the current school year: day 0 is 1 September (čl. 48 st. 1). 30 April
is day 241, or 242 when the February of the school year has 29 days; 31 August is day 364 (365).

**What complying means.** The pupil passes the difference on some day `examDay`. St. 11 asks
`examDay ≤ 30 April`. What makes it possible: the difference is the set of subjects of the *receiving*
school that the old school did not teach (st. 9), examined "u rokovima i na način utvrđen odlukom
nastavničkog vijeća" (st. 2) of that school; the council can fix them only for a pupil who has asked to
transfer to it (st. 1). So no difference can be passed before the request: `requestDay ≤ examDay`. And a
pupil is "iz st. 7" only once the place of the new school has become the parents' residence, proved by the
residence certificate (st. 7): `residenceDay ≤ requestDay`. Both floors are the weakest the text supports
(the transfer itself, čl. 85 st. 1, and the council's decision come later still).

**The defect.** A pupil whose parents register their residence in the new place after 30 April, and who
asks to transfer then (in the same school year, "u toku školovanja", st. 1; the school must allow it,
st. 7), cannot pass the difference by 30 April of that school year: `defect`. Every pupil of st. 7 who
asks after 30 April is such a case (`impossible_after_deadline`); one who asks by 30 April can comply
(`possible_by_deadline`), so the defect is exactly the class of requests after the deadline.

**Reading.** "Tekuće školske godine" is read as the school year in progress when the pupil transfers (the
year in which he becomes a pupil of the receiving school and the difference arises). Nothing in čl. 84
moves the deadline to the next school year for a late transfer.
-/

namespace BihLaw.Findings.Bih0300CrossCheck

open BihLaw

/-- A pupil's transfer under čl. 84 st. 7, in days of the current school year (0 = 1 September). -/
structure Situation where
  /-- the place of the receiving school has become the parents' residence ("postalo mjesto
  prebivališta roditelja učenika", st. 7) -/
  parentsResidenceInNewPlace : Bool
  /-- the day from which the parents' residence there is registered (the residence certificate,
  st. 7) -/
  residenceDay : Nat
  /-- the day the pupil or parent asks for the transfer (st. 1) -/
  requestDay : Nat
  /-- the place has the kind of school the pupil attended before (st. 9: "ne postoji škola koju je
  prethodno pohađao" when false) -/
  sameSchoolInNewPlace : Bool
  /-- the receiving school teaches subjects the old school did not (the "razlika predmeta",
  st. 9, 11) -/
  subjectDifference : Bool
  /-- the February of the current school year has 29 days -/
  leapFebruary : Bool
  /-- the minister has issued an order fixing exam deadlines (čl. 80 st. 11) -/
  ministerDeadlineOrder : Bool
  deriving Repr, DecidableEq

/-- The pupil's conduct: the day on which he passes the difference. -/
structure Conduct where
  examDay : Nat
  deriving Repr, DecidableEq

/-- 30 April of the current school year (čl. 48 st. 1, čl. 84 st. 11), in days from 1 September. -/
def april30 (s : Situation) : Nat := if s.leapFebruary then 242 else 241

/-- 31 August of the current school year, the last day of the school year (čl. 48 st. 1). -/
def august31 (s : Situation) : Nat := if s.leapFebruary then 365 else 364

def zsov (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

/-- The situations čl. 84 st. 11 governs for a pupil "iz st. 7" with a subject difference:
* st. 7: the place of the receiving school became the parents' residence (proved by the certificate,
  so the request follows the residence: `residenceDay ≤ requestDay`);
* st. 1: the request is made "u toku školovanja", within the current school year (`requestDay ≤ 31
  August`);
* st. 9: the place has no school of the kind he attended, and the receiving school teaches subjects his
  old school did not (`subjectDifference`), the "razlika predmeta" of st. 11. -/
def St7Scope (s : Situation) : Prop :=
  s.parentsResidenceInNewPlace = true ∧ s.residenceDay ≤ s.requestDay ∧
    s.requestDay ≤ august31 s ∧ s.sameSchoolInNewPlace = false ∧ s.subjectDifference = true

/-- Complying with st. 11 in `s`: the difference is passed "najkasnije do 30. aprila tekuće školske
godine" (`examDay ≤ april30`), on a day the legal order makes it possible, which is not before the
request to transfer (st. 1, 2: the receiving school's teachers' council fixes the exams; Pravilnik čl. 41). -/
def Compliant (s : Situation) (c : Conduct) : Prop :=
  s.requestDay ≤ c.examDay ∧ c.examDay ≤ april30 s

/-- čl. 80 st. 11: a minister's order fixing the deadlines for exams takes the case out of the
st. 11 deadline. -/
def ministerOrder : Exception Situation :=
  { source := zsov "čl. 80 st. 11", holds := fun s => s.ministerDeadlineOrder = true }

/-- čl. 84 st. 11, for pupils of st. 7: "obavezni su da polože razliku predmeta najkasnije do 30.
aprila tekuće školske godine". -/
def st11 : Norm Situation Conduct :=
  { source := zsov "čl. 84 st. 11",
    scope := St7Scope,
    exceptions := [ministerOrder],
    deontic := .duty Compliant }

/-- The witness of the claim: school year 2026/27 (February 2027 has 28 days). The parents register their
residence in town B on 10 May 2027 (day 251) and ask for the transfer on 12 May 2027 (day 253); B has no
agricultural school, and the technical school teaches subjects the agricultural school did not. No
minister's order. -/
def witness : Situation :=
  { parentsResidenceInNewPlace := true, residenceDay := 251, requestDay := 253,
    sameSchoolInNewPlace := false, subjectDifference := true, leapFebruary := false,
    ministerDeadlineOrder := false }

theorem witness_applies : st11.applies witness := by
  refine ⟨⟨rfl, by decide, by decide, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [st11, List.mem_singleton] at he
  subst he
  simp [ministerOrder, witness]

/-- The pupil asks to transfer on 12 May 2027; the difference cannot be passed before the request,
and must be passed by 30 April 2027. No day is both. -/
theorem defect : ImpossibleDuty st11 :=
  (impossibleDuty_iff (n := st11) rfl).2
    ⟨witness, witness_applies, fun c ⟨h1, h2⟩ => by
      simp [witness, april30] at h1 h2
      omega⟩

/-- Every pupil of st. 7 with a difference who asks to transfer after 30 April (no minister's order) is
a case of the defect. -/
theorem impossible_after_deadline (s : Situation) (hs : St7Scope s)
    (hno : s.ministerDeadlineOrder = false) (hlate : april30 s < s.requestDay) :
    ImpossibleDutyAt st11 s := by
  refine ⟨⟨hs, ?_⟩, ?_⟩
  · intro e he
    simp only [st11, List.mem_singleton] at he
    subst he
    simp [ministerOrder, hno]
  · intro c hc
    exact absurd (Nat.le_trans hc.1 hc.2) (Nat.not_le.mpr hlate)

/-- A pupil who asks by 30 April can comply (passing the difference on the day of the request, at the
earliest), so the defect is exactly the late requests. -/
theorem possible_by_deadline (s : Situation) (h : s.requestDay ≤ april30 s) :
    Compliant s { examDay := s.requestDay } :=
  ⟨Nat.le_refl _, h⟩

end BihLaw.Findings.Bih0300CrossCheck
