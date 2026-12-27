import BihLaw.Defeasible

/-!
# BIH-3848: the suspect asked for the code of a searched telephone (state law)

Zakon o krivičnom postupku Bosne i Hercegovine.

* čl. 51 st. 2: 'Lica koja se koriste ovim uređajima dužna su omogućiti pristup, predati medij na kojem su pohranjeni podaci, te pružiti potrebna obavještenja za upotrebu tih uređaja.'
* čl. 6 st. 3: 'Osumnjičeni, odnosno optuženi nije dužan iznijeti svoju odbranu niti odgovarati na postavljena pitanja.'

The FBiH law has the same two rules (BIH-2143, certified); this is a separate law, read in its own text.

**The devices of the suspect are meant.** St. 2 continues st. 1, which speaks first of the movables 'osumnjičenog, odnosno optuženog'. The duty binds everyone who uses the device, with no
exception.

**The penalty is another matter.** čl. 51 st. 2 punishes only a refusal to hand the thing over, through čl. 65 st. 5. čl. 65 st. 9 keeps the 'measures' of that article from
suspects and accused; it limits measures, not the duty to give information (`no_conflict_if_st9_lifts_duty` proves the other reading).

**Waiver.** The suspect may waive the right not to answer (čl. 78 st. 3), so čl. 6 st. 3 is applied here to a person who has not.

**Readings.**
* čl. 6 st. 3 may concern questions put in an examination only (čl. 78 st. 2 a repeats it there). The witness is asked in an examination, so the conflict stands
  on that reading too (`conflict_if_examination_only`).
* čl. 6 stands among the basic principles, and a court may read it into čl. 51 as an unwritten exception. Then nothing collides
  (`no_collision_if_principle_limits`). The law does not write that exception.
* čl. 51 st. 2 is not the narrower rule: it binds every user of a device, and čl. 6 covers every question to a suspect. Only if its one class of users were
  divided and the part on suspects compared alone would it be special (`settled_if_divided`).
-/

namespace BihLaw.Findings.Bih3848

open BihLaw

inductive Question where
  /-- how to use the device: its code, password, handling -/
  | deviceUse
  | other
  deriving DecidableEq, Repr

/-- A person facing the authority in criminal proceedings. -/
structure Situation where
  /-- suspect or accused (čl. 20 a, b) -/
  suspectOrAccused : Bool
  /-- A computer system, storage device or mobile telephone is being lawfully searched (čl. 51 st. 1, 2). -/
  deviceSearched : Bool
  /-- The person is one of those who use the device. -/
  usesDevice : Bool
  /-- The question put to the person, if any. For `deviceUse`, the information is needed to use the device. -/
  asked : Option Question
  /-- The question is put in an examination of the suspect or accused. -/
  inExamination : Bool
  /-- The person has waived the right not to answer (čl. 78 st. 3). -/
  waived : Bool
  deriving Repr

/-- What the person does. -/
structure Conduct where
  givesAccess : Bool
  handsOverMedium : Bool
  /-- answers the question put -/
  answers : Bool
  deriving Repr

/-- The law of 3/03 in the unofficial consolidated text to 65/18. -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o krivičnom postupku Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18",
    article }

/-- čl. 51 st. 2, second sentence. Conditions: a device is being searched and the person uses it. Compliant: access is given, the medium handed over, and, where the
information needed to use the device is asked for, it is given. -/
def deviceDuty : Norm Situation Conduct :=
  { source := src "čl. 51 st. 2"
    scope := fun s => s.deviceSearched = true ∧ s.usesDevice = true
    deontic := .duty fun s c =>
      c.givesAccess = true ∧ c.handsOverMedium = true ∧ (s.asked = some .deviceUse → c.answers = true) }

/-- čl. 6 st. 3. Conditions: the person is the suspect or accused, a question was put, and the right was not waived. Allowed: to leave it unanswered. The norm frees
from nothing else, so the conduct it allows here meets the rest of čl. 51 st. 2. -/
def maySilent : Norm Situation Conduct :=
  { source := src "čl. 6 st. 3"
    scope := fun s => s.suspectOrAccused = true ∧ s.asked ≠ none ∧ s.waived = false
    deontic := .permission fun _ c => c.givesAccess = true ∧ c.handsOverMedium = true ∧ c.answers = false }

/-- The suspect's own telephone is being searched. In the examination the suspect, who has waived nothing, is asked for its code. -/
def witness : Situation :=
  { suspectOrAccused := true, deviceSearched := true, usesDevice := true, asked := some .deviceUse, inExamination := true, waived := false }

/-- Another member of the household who uses the device is asked for the code. -/
def otherUser : Situation := { witness with suspectOrAccused := false, inExamination := false }

/-- The suspect is asked where they were on the night of the offence; no device is searched. -/
def otherQuestion : Situation := { witness with deviceSearched := false, asked := some .other }

/-- Both articles govern the witness: the suspect uses the searched telephone and is asked for its code. One requires the answer, the other allows silence; their
conditions cross (other users; other questions), both stand in one act, and no clause orders them. -/
theorem conflict : GenuineConflict maySilent deviceDuty :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Option.noConfusion h, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨true, true, false⟩, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion (h.2.2 rfl)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherQuestion) ⟨rfl, fun h => Option.noConfusion h, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := otherUser) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 6 st. 3 read as concerning questions put in an examination only. -/
def maySilentInExamination : Norm Situation Conduct :=
  { maySilent with scope := fun s => maySilent.scope s ∧ s.inExamination = true }

/-- The conflict stands on that narrower reading of čl. 6. -/
theorem conflict_if_examination_only : GenuineConflict maySilentInExamination deviceDuty :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, fun h => Option.noConfusion h, rfl⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨true, true, false⟩, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion (h.2.2 rfl)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherQuestion) ⟨⟨rfl, fun h => Option.noConfusion h, rfl⟩, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := otherUser) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Nothing collides unless the information needed to use the device is asked for. -/
theorem no_collision_without_that_question (s : Situation) (h : s.asked ≠ some .deviceUse) : ¬ Collide maySilent deviceDuty s :=
  fun ⟨_, _, _, hc, hn⟩ => hn ⟨hc.1, hc.2.1, fun h' => absurd h' h⟩

/-- A reading not written in the law: if čl. 6 st. 3 were an exception to čl. 51 st. 2, nothing would collide. -/
theorem no_collision_if_principle_limits (s : Situation) :
    ¬ Collide maySilent { deviceDuty with exceptions := [{ source := src "čl. 6 st. 3", holds := maySilent.scope }] } s :=
  fun hc => hc.2.1.2 _ (List.Mem.head _) hc.1.1

/-- čl. 65 st. 9 read, against its word for measures, as freeing suspects and accused from the duty itself: no conflict is left. -/
theorem no_conflict_if_st9_lifts_duty :
    ¬ GenuineConflict maySilent
      { deviceDuty with exceptions := [{ source := src "čl. 65 st. 9", holds := fun s => s.suspectOrAccused = true }] } :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 _ (List.Mem.head _) hc.1.1.1

/-- The part of čl. 51 st. 2 on suspects asked for the information, compared alone, would be the special rule. -/
theorem settled_if_divided :
    Settled { deviceDuty with scope := fun s => maySilent.scope s ∧ deviceDuty.scope s } maySilent :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, otherQuestion, ⟨rfl, fun h => Option.noConfusion h, rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3848
