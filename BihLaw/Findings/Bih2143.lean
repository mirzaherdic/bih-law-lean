import BihLaw.Defeasible

/-!
# BIH-2143: the suspect asked for the code of a searched telephone

FBiH Zakon o krivičnom postupku.

* čl. 65 st. 2 (wording of 9/09 čl. 18): 'Pretresanje pokretnih stvari, u smislu odredbe stava (1) ovog člana, obuhvaća i pretresanje kompjuterskih sistema, uređaja
  za pohranjivanje kompjuterskih i elektronskih podataka, kao i mobilnih telefonskih aparata. Osobe koje se koriste ovim uređajima dužne su omogućiti pristup,
  predati medij na kojem su pohranjeni podaci, te pružiti potrebna obavještenja za upotrebu tih uređaja.'
* čl. 6 st. 3: 'Osumnjičeni, odnosno optuženi nije dužan iznijeti svoju odbranu niti odgovarati na postavljena pitanja.'

**The devices of the suspect are meant.** St. 2 continues st. 1, which speaks first of the things 'osumnjičenog, odnosno optuženog'. The duty binds 'osobe koje se
koriste ovim uređajima', with no exception.

**Why BIH-2142 does not decide this pair.** The penalty of čl. 65 st. 2 is borrowed from čl. 79 st. 5 and comes with the limit of st. 9. St. 9 limits measures, not
duties, and čl. 65 st. 2 punishes only a refusal to hand the device over. The duty to give information stands in čl. 65 itself, refers to no other article, and
neither it nor čl. 6 says which gives way. These articles give no
penalty for silence, but one tells the suspect to speak and the other that they need not.

**Readings.**
* čl. 6 st. 3 may concern questions put in an examination only (čl. 92 st. 2 a) repeats it there). The witness is asked during the examination, so the
  conflict stands on that reading too (`conflict_if_examination_only`); outside an examination it would then not (`no_collision_outside_examination`).
* čl. 6 stands among the basic principles, and a court may read it into čl. 65 as an unwritten exception. Then nothing collides
  (`no_collision_if_principle_limits`). The law does not write that exception.
* čl. 65 st. 2 is not the narrower rule: it binds every user of a device, and čl. 6 covers every question to a suspect. Only if its one class 'osobe koje se
  koriste' were divided and the part on suspects compared alone would it be special (`settled_if_divided`).
-/

namespace BihLaw.Findings.Bih2143

open BihLaw

inductive Question where
  /-- how to use the device: its code, password, handling -/
  | deviceUse
  | other
  deriving DecidableEq, Repr

/-- An officer, prosecutor or court facing a person in criminal proceedings. -/
structure Situation where
  /-- 'Osumnjičeni, odnosno optuženi' (čl. 21 a, b) -/
  suspectOrAccused : Bool
  /-- A computer system, storage device or mobile telephone is being searched (čl. 65 st. 2). -/
  deviceSearched : Bool
  /-- The person is one of those 'koje se koriste ovim uređajima'. -/
  usesDevice : Bool
  /-- The question put to the person, if any. -/
  asked : Option Question
  /-- The question is put in an examination of the suspect or accused (čl. 92, 93). -/
  inExamination : Bool
  deriving Repr

inductive Response where
  | answer
  | staySilent
  deriving DecidableEq, Repr

/-- The law of 35/03 as amended to 74/20 (amendments applied in `corpus/`, no official consolidated text). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

/-- čl. 65 st. 2, second sentence, last duty. Conditions: a device is being searched, the person uses it, and the information needed for its use ('potrebna
obavještenja za upotrebu tih uređaja') is asked for. Compliant: the information is given. -/
def mustInform : Norm Situation Response :=
  { source := src "čl. 65 st. 2", enacted := 20030801
    scope := fun s => s.deviceSearched = true ∧ s.usesDevice = true ∧ s.asked = some .deviceUse
    deontic := .duty fun _ r => r = .answer }

/-- čl. 6 st. 3. Conditions: the person is the suspect or accused and a question was put. Allowed: any response, silence included. -/
def maySilent : Norm Situation Response :=
  { source := src "čl. 6 st. 3", enacted := 20030801
    scope := fun s => s.suspectOrAccused = true ∧ s.asked ≠ none
    deontic := .permission fun _ _ => True }

/-- The suspect's telephone was found in the search of the flat and is being searched. In the examination the officer asks the suspect for its code. -/
def witness : Situation :=
  { suspectOrAccused := true, deviceSearched := true, usesDevice := true, asked := some .deviceUse, inExamination := true }

/-- Another member of the household who uses the device is asked for the code. -/
def otherUser : Situation := { witness with suspectOrAccused := false, inExamination := false }

/-- The suspect is asked where they were on the night of the offence. -/
def otherQuestion : Situation := { witness with asked := some .other }

/-- Both articles govern the witness: the suspect uses the searched telephone and was asked for its code. One requires the answer, the other allows silence, and
their conditions cross. -/
theorem conflict : GenuineConflict maySilent mustInform :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Option.noConfusion h⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      .staySilent, trivial, fun h => Response.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherQuestion) ⟨rfl, fun h => Option.noConfusion h⟩ (by simp [mustInform, otherQuestion]))
      (not_moreSpecific_of (t := otherUser) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 6 st. 3 read as concerning questions put in an examination only. -/
def maySilentInExamination : Norm Situation Response :=
  { maySilent with scope := fun s => s.suspectOrAccused = true ∧ s.asked ≠ none ∧ s.inExamination = true }

/-- The conflict stands on that narrower reading of čl. 6. -/
theorem conflict_if_examination_only : GenuineConflict maySilentInExamination mustInform :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Option.noConfusion h, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      .staySilent, trivial, fun h => Response.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherQuestion) ⟨rfl, fun h => Option.noConfusion h, rfl⟩ (by simp [mustInform, otherQuestion]))
      (not_moreSpecific_of (t := otherUser) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: on that reading nothing collides when the question is put outside an examination. -/
theorem no_collision_outside_examination (s : Situation) (h : s.inExamination = false) : ¬ Collide maySilentInExamination mustInform s :=
  fun hc => by have := hc.1.1.2.2; rw [h] at this; exact Bool.noConfusion this

/-- Control, a reading not written in the law: if čl. 6 st. 3 were an exception to čl. 65 st. 2, nothing would collide. -/
theorem no_collision_if_principle_limits (s : Situation) :
    ¬ Collide maySilent { mustInform with exceptions := [{ source := src "čl. 6 st. 3", holds := fun s => s.suspectOrAccused = true }] } s :=
  fun hc => hc.2.1.2 _ (List.Mem.head _) hc.1.1.1

/-- Control: the part of čl. 65 st. 2 on suspects, compared alone, would be the special rule. -/
theorem settled_if_divided :
    Settled { mustInform with scope := fun s => s.suspectOrAccused = true ∧ mustInform.scope s } maySilent :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, fun hn => by have := h.2.2.2; rw [hn] at this; exact Option.noConfusion this⟩, otherQuestion,
      ⟨rfl, fun h => Option.noConfusion h⟩, by simp [mustInform, otherQuestion]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2143
