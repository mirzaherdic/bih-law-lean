import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0987 (rejected): a secondary pupil as participant in adult education (ZDK Zakon o srednjoj školi čl. 88 st. 1 vs Zakon o obrazovanju odraslih čl. 23 st. 2)

Formalized in MH-906. Zakon o srednjoj školi: 9/17 (7. 8. 2017), in force on the eighth day after publication (čl. 177).
Zakon o obrazovanju odraslih: 5/14 (31. 10. 2014), in force on the eighth day (čl. 54), with 13/18, which touches neither
čl. 23 nor čl. 53; so čl. 23 is a rule of 2014.

Secondary school law čl. 88 st. 1: 'Učenik srednje škole može se istovremeno upisati i polagati predmete drugog programa
srednje škole u istovrsnoj ili drugoj srednjoj školi i kao polaznik obrazovanja odraslih steći drugo obrazovanje, izuzev u
gimnaziji i srednjoj vjerskoj školi.' Adult education law čl. 23 st. 2: 'Polaznik obrazovanja odraslih u smislu ovog Zakona
može biti lice starije od 15 godina koje nije završilo osnovno obrazovanje, odnosno lice koje je starije od 18 godina, a da
pri tom nema status učenika ili studenta.' čl. 53, titled '(Prestanak primjene ranijih propisa)', st. 1: 'Početkom primjene
ovog Zakona, odredbe istog imaju prednost u primjeni u odnosu na sve druge propise koji se odnose na oblast obrazovanja
odraslih.'

**Why the finding is rejected.** The two collide for every pupil (`collide`): the closing words of čl. 23 st. 2 qualify at
least the group over 18, and a secondary pupil has finished primary school, so is in that group or in none. But čl. 88 is
the later rule and the narrower one (pupils only, and only outside the gymnasium and religious schools), made for exactly
this combination, and it prevails (`settled`).

What could stand against that is adult education law čl. 53 st. 1. It is read by its title and its st. 2 (learners who began
under regulations in force before the law applied): it displaces the regulations the law found 'početkom primjene', not laws
the same Assembly adopts later. The secondary school law knew the adult education law (it cites it in čl. 28 st. 1, 52 st. 2,
59 st. 1, 65 st. 1, 72 st. 4) and wrote čl. 88 all the same. On the other reading ('sve druge propise' takes in later laws
too) the two orders of precedence would point in opposite directions and the conflict would be genuine
(`genuine_if_clause_reaches_later_laws`); the rejection rests on not taking it.
-/

namespace BihLaw.Findings.Bih0987

/-- A person who asks to be enrolled as a participant in adult education for a secondary programme. -/
structure Applicant where
  /-- 'učenik srednje škole'. -/
  secondaryPupil : Bool
  /-- 'status učenika ili studenta' otherwise than as a secondary pupil. -/
  otherPupilOrStudent : Bool
  ageMonths : Nat
  finishedPrimary : Bool
  /-- The programme is one of a gymnasium or a secondary religious school. -/
  gymnasiumOrReligious : Bool

/-- The secondary school law, in force on 15. 8. 2017. -/
def schoolSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 9/17", article := "čl. 88 st. 1" }

/-- The adult education law, in force on 8. 11. 2014. -/
def aduSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službene novine Zeničko-dobojskog kantona 5/14, 13/18", article := "čl. 23 st. 2" }

/-- Čl. 88 st. 1 (quoted above). Conditions: a secondary pupil; not in a gymnasium or a religious school. The conduct is
whether the person is enrolled as a participant. -/
def pupilMay : Norm Applicant Bool :=
  { source := schoolSource
    enacted := 20170815
    scope := fun p => p.secondaryPupil = true ∧ p.gymnasiumOrReligious = false
    deontic := .permission fun _ enrolled => enrolled = true }

/-- Čl. 23 st. 2 (quoted above), for everyone who asks to be enrolled. `reachesLater`: čl. 53 st. 1 is read as giving this
law precedence also over laws adopted after it. -/
def participantIs (reachesLater : Bool) : Norm Applicant Bool :=
  { source := aduSource
    enacted := 20141108
    scope := fun _ => True
    overrides := fun src => reachesLater = true ∧ src.act = "Zakon o srednjoj školi"
    deontic := .duty fun p enrolled => enrolled = true →
      (180 < p.ageMonths ∧ p.finishedPrimary = false) ∨
      (216 < p.ageMonths ∧ p.secondaryPupil = false ∧ p.otherPupilOrStudent = false) }

/-- Every secondary pupil (who has finished primary school) is allowed by one law what the other forbids. -/
theorem collide (r : Bool) (p : Applicant) (h1 : p.secondaryPupil = true) (h2 : p.gymnasiumOrReligious = false)
    (h3 : p.finishedPrimary = true) : Collide pupilMay (participantIs r) p := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h1, h2⟩, Norm.applies_of_no_exceptions rfl trivial, true, rfl, ?_⟩
  intro h
  rcases h rfl with ⟨_, h⟩ | ⟨_, h, _⟩
  · rw [h3] at h; exact Bool.noConfusion h
  · rw [h1] at h; exact Bool.noConfusion h

/-- A pupil of 18 and a half in the fourth year of a technical school in Zenica, for a second occupation. -/
def witness : Applicant :=
  { secondaryPupil := true, otherPupilOrStudent := false, ageMonths := 222, finishedPrimary := true,
    gymnasiumOrReligious := false }

theorem moreSpecific (r : Bool) : MoreSpecific pupilMay (participantIs r) :=
  ⟨fun _ _ => trivial, { witness with secondaryPupil := false }, trivial, fun h => Bool.noConfusion h.1⟩

theorem posterior (r : Bool) : PrevailsBy .posterior pupilMay (participantIs r) :=
  ⟨rfl, rfl, by simp [pupilMay, participantIs, schoolSource, aduSource],
    by simp [participantIs], by simp [pupilMay, participantIs]⟩

/-- Čl. 53 st. 1 read by its title: the later and special čl. 88 prevails, and no rule points the other way. -/
theorem settled : Settled pupilMay (participantIs false) := by
  refine ⟨⟨.posterior, rfl, posterior false⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 { witness with secondaryPupil := false } trivial).1 Bool.noConfusion
  | posterior => exact absurd hp.2.2.2.2 (by simp [pupilMay, participantIs])
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, pupilMay, participantIs, schoolSource, aduSource])
    · exact absurd h (by simp [participantIs, aduSource])
    · exact h
  | express =>
    rcases hp with h | ⟨⟨h, _⟩, _⟩
    · exact h
    · exact Bool.noConfusion h

/-- The rejection of BIH-0987. -/
theorem not_genuine : ∀ p, ¬ GenuineConflictAt pupilMay (participantIs false) p :=
  fun _ => not_genuine_of_settled (Or.inl settled)

/-- The reading not taken: if čl. 53 st. 1 reached later laws, it would point to čl. 23 while *lex posterior* and *lex
specialis* point to čl. 88, and nothing would decide between them. -/
theorem genuine_if_clause_reaches_later_laws : GenuineConflict pupilMay (participantIs true) :=
  ⟨witness, collide true witness rfl rfl rfl,
    fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl⟩, rfl, rfl⟩),
    fun h => h.2 .posterior (posterior true)⟩

end BihLaw.Findings.Bih0987
