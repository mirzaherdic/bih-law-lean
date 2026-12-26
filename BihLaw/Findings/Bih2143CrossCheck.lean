import BihLaw.Defeasible

/-!
# BIH-2143, cross-check (MH-1924)

Second formalization, written without reading `BihLaw.Findings.Bih2143` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1924 and the text in `corpus/`.

**The duty.** Zakon o krivičnom postupku FBiH čl. 65 st. 2 (wording of 9/09): "Pretresanje pokretnih stvari, u smislu
odredbe stava (1) ovog člana, obuhvaća i pretresanje kompjuterskih sistema, uređaja za pohranjivanje kompjuterskih i
elektronskih podataka, kao i mobilnih telefonskih aparata. Osobe koje se koriste ovim uređajima dužne su omogućiti
pristup, predati medij na kojem su pohranjeni podaci, te pružiti potrebna obavještenja za upotrebu tih uređaja." The
devices are those of st. 1: movables "osumnjičenog, odnosno optuženog i drugih osoba". So the persons who use them
include the suspect, and the paragraph makes no exception for one.

**The right.** Čl. 6 st. 3: "Osumnjičeni, odnosno optuženi nije dužan iznijeti svoju odbranu niti odgovarati na
postavljena pitanja." It limits neither the subject of the questions nor who asks. Čl. 92 st. 2 a) has the suspect told so
when an examination begins.

**Facts and determinations.** St. 1 allows the search only with 'dovoljno osnova za sumnju'. Here the search rests on
the court's order (čl. 67, 71 st. 1: the judge 'ustanovi da je zahtjev … opravdan') or on čl. 78: that decision is a fact
of the situation, and the duty of st. 2 attaches to the search being made. In the same way 'osumnjičeni' (čl. 21 a) is
the person the authority examines as a suspect, having told them the grounds (čl. 92 st. 2), and 'optuženi' (čl. 21 b)
one against whom a count is confirmed.

**Other provisions looked at.** Čl. 79 st. 9: "Mjere iz st. 5. i 6. ovog člana ne mogu se primijeniti prema
osumnjičenom, odnosno optuženom …". The measures are the fine and the detention for refusing to hand things over. This
takes away the sanction čl. 65 st. 2 borrows from čl. 79 st. 5, not the duty: čl. 65 st. 2 still says 'dužne su', and
its sanction is for refusing 'njihovu predaju' only. `no_conflict_if_st9_lifts_duty` shows the other reading.
Čl. 92 st. 3 lets the suspect waive the right; the witness has not. No clause orders čl. 6 and čl. 65.
-/

namespace BihLaw.Findings.Bih2143CrossCheck

open BihLaw

/-- The person's place in the criminal procedure (čl. 21 a, b). -/
inductive Role where
  | osumnjiceni
  | optuzeni
  | drugaOsoba
  deriving DecidableEq, Repr

/-- The thing searched (čl. 65 st. 2, first sentence). -/
inductive Thing where
  | kompjuterskiSistem
  | uredjajZaPohranjivanje
  | mobilniTelefon
  | drugaPokretnaStvar
  deriving DecidableEq, Repr

/-- On what the search rests. -/
inductive Basis where
  /-- a court's order (čl. 67, 71) -/
  | naredba
  /-- without an order, in the cases of čl. 78 -/
  | bezNaredbe
  /-- nothing is searched -/
  | nemaPretresanja
  deriving DecidableEq, Repr

structure Situation where
  role : Role
  thing : Thing
  search : Basis
  /-- the person uses the thing ('osobe koje se koriste ovim uređajima') -/
  uses : Bool
  /-- information from the person is needed to use the device ('potrebna obavještenja za upotrebu') -/
  infoNeeded : Bool
  /-- the person has been asked a question ('postavljena pitanja'); where the device needs information for its use, the question is for it -/
  asked : Bool
  /-- the question is put in an examination of the suspect or accused (čl. 91 to 93) -/
  examination : Bool
  /-- the person has waived the right not to answer (čl. 92 st. 3) -/
  waived : Bool
  deriving DecidableEq, Repr

/-- What the person does. -/
structure Conduct where
  givesAccess : Bool
  handsOverMedium : Bool
  /-- answers the question, giving the information for the use of the device -/
  answers : Bool
  deriving DecidableEq, Repr

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article }

/-- Čl. 65 st. 2: a computer system, a data storage device or a mobile telephone is being searched, and the person uses
it. The person must give access, hand over the medium 'te' (and) give the information needed. -/
def deviceDuty : Norm Situation Conduct where
  source := zkp "čl. 65 st. 2"
  scope s := s.thing ≠ .drugaPokretnaStvar ∧ s.search ≠ .nemaPretresanja ∧ s.uses = true
  deontic := .duty fun s c =>
    c.givesAccess = true ∧ c.handsOverMedium = true ∧ (s.infoNeeded = true → c.answers = true)

/-- Čl. 6 st. 3: a suspect or accused who is asked a question, and has not waived the right (čl. 92 st. 3), may leave it
unanswered. The norm allows only the silence, so what it allows here is conduct that meets the rest of čl. 65 st. 2. -/
def silence : Norm Situation Conduct where
  source := zkp "čl. 6 st. 3"
  scope s := s.role ≠ .drugaOsoba ∧ s.asked = true ∧ s.waived = false
  deontic := .permission fun _ c => c.givesAccess = true ∧ c.handsOverMedium = true ∧ c.answers = false

/-- The narrower reading of čl. 6 st. 3: only questions put in an examination (čl. 91 to 93). -/
def silenceInExamination : Norm Situation Conduct :=
  { silence with scope := fun s => silence.scope s ∧ s.examination = true }

/-- A suspect's own locked telephone is searched on a court's order. In the examination, told of the right not to answer
and not having waived it, the suspect is asked for the code without which the telephone cannot be used. -/
def witness : Situation := ⟨.osumnjiceni, .mobilniTelefon, .naredba, true, true, true, true, false⟩

/-- Another person who uses the suspect's computer: under čl. 65 st. 2, not under čl. 6 st. 3. -/
def otherUser : Situation := ⟨.drugaOsoba, .kompjuterskiSistem, .naredba, true, true, true, false, false⟩

/-- A suspect asked about something else, nothing being searched: under čl. 6 st. 3, not under čl. 65 st. 2. -/
def otherQuestion : Situation := ⟨.osumnjiceni, .drugaPokretnaStvar, .nemaPretresanja, false, false, true, true, false⟩

/-- The suspect of `witness` uses a telephone being searched, so čl. 65 st. 2 requires the code; they are a suspect asked a
question, so čl. 6 st. 3 lets them keep silent. The conditions cross (other users; other questions), both stand in one act
and no clause orders them. -/
theorem conflict : GenuineConflict deviceDuty silence :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl⟩,
      ⟨true, true, false⟩, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion (h.2.2 rfl)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherUser) ⟨by decide, by decide, rfl⟩ (fun h => h.1 rfl))
      (not_moreSpecific_of (t := otherQuestion) ⟨by decide, rfl, rfl⟩ (fun h => h.1 rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The conflict does not depend on how far čl. 6 st. 3 reaches outside an examination. -/
theorem conflict_in_examination : GenuineConflict deviceDuty silenceInExamination :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨by decide, rfl, rfl⟩, rfl⟩,
      ⟨true, true, false⟩, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion (h.2.2 rfl)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherUser) ⟨by decide, by decide, rfl⟩ (fun h => h.1.1 rfl))
      (not_moreSpecific_of (t := otherQuestion) ⟨⟨by decide, rfl, rfl⟩, rfl⟩ (fun h => h.1 rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The clash is only about the information: where none is needed, nothing collides. -/
theorem no_collision_without_information {s : Situation} (h : s.infoNeeded = false) :
    ¬ Collide deviceDuty silence s := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn ⟨hc.1, hc.2.1, fun h' => by rw [h] at h'; cases h'⟩

/-- Čl. 79 st. 9 read, against its words ('mjere'), as freeing suspects and accused from the duty itself. -/
def st9AsException : Exception Situation where
  source := zkp "čl. 79 st. 9"
  holds s := s.role ≠ .drugaOsoba

/-- On that reading nothing would collide: the finding rests on st. 9 lifting the sanction only. -/
theorem no_conflict_if_st9_lifts_duty :
    ¬ GenuineConflict { deviceDuty with exceptions := [st9AsException] } silence := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact ha.2 st9AsException (List.Mem.head _) hb.1.1

end BihLaw.Findings.Bih2143CrossCheck
