import BihLaw.Defeasible

/-!
# BIH-3162 (rejected): member of the High Judicial and Prosecutorial Council facing removal: may answer the report orally at the session (Poslovnik VSTV čl. 32m st. 3) vs may not attend (čl. 32n)

Formalized in MH-2179. Both articles stand in the wording of 27/24.

* Čl. 32m st. 3: 'Članu Vijeća protiv kojeg je pokrenut postupak razrješenja mora se pružiti mogućnost da se, pismeno ili usmeno na sjednici Vijeća, izjasni o navodima iz Izvještaja, …'
* Čl. 32n: 'Član Vijeća protiv kojeg je podnesen zahtjev za pokretanje postupka razrješenja ili je pokrenut postupak razrješenja ne može prisustvovati, te učestvovati u diskusiji i odlučivanju o bilo kojem pitanju koje se odnosi na taj postupak.'

**Why it is rejected.** Čl. 32m st. 3 is about one moment of the procedure: it has been opened and the Council considers the report. Čl. 32n covers that moment and all the others: the request not yet decided on, the forming of the commission
(čl. 32k), an extension of its time limit (čl. 32l st. 8), a suspension (čl. 32o). The narrower rule of one act prevails (`settled`). If čl. 32n held at that moment too, the words 'usmeno na sjednici Vijeća' would never apply
(`oral_answer_never_usable_otherwise`); with the hearing as its exception, čl. 32n keeps all its other cases (`ban_keeps_a_use`) and at that moment still bars the member from the debate and the vote (the permission covers the answer only). This is an
inference; no clause says so.

**Other readings.** Čl. 32n cut down to the session on the report, side by side with čl. 32m: a genuine conflict (`conflict_if_ban_cut_to_report`), but the article says 'bilo kojem pitanju'. Čl. 32n as a ban on presence as a member who debates and
votes: no collision (`apart_if_only_as_member`). The Council choosing the form and asking for a written answer: no collision (`apart_if_council_chooses_writing`).
-/

namespace BihLaw.Findings.Bih3162

open BihLaw

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

/-- A question before the Council that concerns the removal of one of its members. -/
structure Question where
  /-- 'podnesen zahtjev za pokretanje postupka razrješenja' -/
  requested : Bool
  /-- 'pokrenut postupak razrješenja' -/
  opened : Bool
  /-- the Council considers the commission's report (čl. 32m st. 1) -/
  onReport : Bool
  deriving DecidableEq, Repr

/-- What the member does at the session. -/
inductive Part where
  | absent
  /-- comes, answers the report and leaves -/
  | answersOrally
  /-- sits as a member in the debate and the vote -/
  | debatesAndVotes
  deriving DecidableEq, Repr

/-- Čl. 32m st. 3 (quoted above), read as the member's choice of form. Conditions: the procedure is opened; the Council considers the report. Allowed: to answer orally at the session, or to stay away and answer in writing. -/
def hearing : Norm Question Part :=
  { source := rules "čl. 32m st. 3"
    scope := fun q => q.opened = true ∧ q.onReport = true
    deontic := .permission fun _ c => c = .answersOrally ∨ c = .absent }

/-- Čl. 32n (quoted above). Condition: a request is submitted or the procedure is opened. Compliant: the member is absent. -/
def exclusion : Norm Question Part :=
  { source := rules "čl. 32n"
    scope := fun q => q.requested = true ∨ q.opened = true
    deontic := .duty fun _ c => c = .absent }

/-- The Council examines a new request (čl. 32k st. 1). -/
def newRequest : Question := { requested := true, opened := false, onReport := false }

/-- The Council considers the report. -/
def reportSession : Question := { requested := true, opened := true, onReport := true }

theorem hearing_specific : MoreSpecific hearing exclusion :=
  ⟨fun _ h => Or.inr h.1, newRequest, Or.inl rfl, fun h => Bool.noConfusion h.1⟩

/-- **Čl. 32m st. 3 prevails over čl. 32n**: one act, the narrower rule, no clause the other way. -/
theorem settled : Settled hearing exclusion :=
  settled_specialis_within_act rfl rfl rfl hearing_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict hearing exclusion :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The ground of the reading: wherever čl. 32m st. 3 applies, čl. 32n without an exception forbids the oral answer. -/
theorem oral_answer_never_usable_otherwise (q : Question) (h : hearing.applies q) : Collide hearing exclusion q :=
  ⟨h, Norm.applies_of_no_exceptions rfl (Or.inr h.1.1), .answersOrally, Or.inl rfl, fun h => Part.noConfusion h⟩

theorem ban_keeps_a_use : exclusion.applies newRequest ∧ ¬ hearing.applies newRequest :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), fun h => Bool.noConfusion h.1.1⟩

/-! ## The readings not taken -/

/-- Čl. 32n compared only for the session on the report. -/
def exclusionFromReport : Norm Question Part := { exclusion with scope := hearing.scope }

theorem conflict_if_ban_cut_to_report : GenuineConflict hearing exclusionFromReport :=
  ⟨reportSession,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .answersOrally, Or.inl rfl, fun h => Part.noConfusion h⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 32n as a ban on sitting as a member. -/
def exclusionAsMember : Norm Question Part := { exclusion with deontic := .duty fun _ c => c ≠ .debatesAndVotes }

theorem apart_if_only_as_member (q : Question) : ¬ Collide hearing exclusionAsMember q := by
  intro ⟨_, _, c, h, hn⟩
  apply hn
  intro e
  rw [e] at h
  rcases h with h | h <;> cases h

/-- The Council asks for a written answer. -/
def writtenAnswer : Norm Question Part := { hearing with deontic := .permission fun _ c => c = .absent }

theorem apart_if_council_chooses_writing (q : Question) : ¬ Collide writtenAnswer exclusion q :=
  fun ⟨_, _, _, h, hn⟩ => hn h

end BihLaw.Findings.Bih3162
