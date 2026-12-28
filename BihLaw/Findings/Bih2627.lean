import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2627: Status of a survivor of wartime sexual violence: the rulebook lets the Commission give its opinion after the day by which the municipal body must have decided (Pravilnik o radu Komisije čl. 13 st. 1, 2, 5 vs FBiH Zakon o upravnom postupku čl. 216 st. 2 with čl. 202 st. 4)

Formalized in MH-2672. "ZUP": 2/98, 48/99, 61/22. "Law": Zakon o zaštiti civilnih žrtava rata, 60/23. "Rulebook": 5/24, issued under čl. 41
st. 7 of the Law.

ZUP čl. 216 st. 2: 'U ostalim slučajevima kad se postupak pokreće povodom zahtjeva stranke, … nadležni organ je dužan donijeti rješenje i
dostaviti ga stranci najkasnije u roku od 60 dana, ako posebnim propisom nije određen kraći rok.'
ZUP čl. 202 st. 4: 'Kad je zakonom ili drugim propisom određeno da je nadležni organ dužan da prije donošenja rješenja pribavi mišljenje drugog
organa, rješenje se može donijeti samo poslije pribavljenog mišljenja.' St. 5: the opinion is given within 15 days, 'ako posebnim propisima
nije određen drugi rok'; if it is not given in that time, the body may decide without it.
Law čl. 41 st. 1: the status 'utvrđuje se i na osnovu stručnog mišljenja Komisije'.
Rulebook čl. 13 st. 1: 30 days from receipt of the request. St. 2: 'može se produžiti najviše za još 30 dana'. St. 5: 'Ukoliko Komisija nakon
prikupljenih svih dodatnih informacija u roku iz stava (1) ovog člana nije u mogućnosti donijeti stručno mišljenje, produžava se rok za
prikupljanje novih činjenica na period od dodatnih 60 dana.'

**Permission.** As in BIH-1150, two ceilings do not clash as duties. But the extension also tells the Commission that it is in time until its
last day. The conduct is the day of the opinion. What the procedure law asks of that day: that a decision can still be made in time and after it.

**Priority.** A bylaw against a law: never settled. ZUP čl. 216 st. 2 yields only to a **shorter** period; čl. 2 and 3 let only a federal
**law** regulate a question of procedure otherwise, and the Law sets no time (čl. 5 applies the rules of administrative procedure where the Law
itself has none; čl. 41 st. 7 leaves the Commission's work to the rulebook). ZUP čl. 202 st. 5 allows 'drugi rok' for the opinion; it does not
say that the time for the decision then grows.
-/

namespace BihLaw.Findings.Bih2627

/-- A procedure on the status of the special category of civilian victims of war. Days are counted from the filing of the request (day 0). -/
structure Case where
  /-- Opened by a proper request of the party (ZUP čl. 216 st. 1 'urednog zahtjeva', st. 2 'povodom zahtjeva stranke'). -/
  onProperRequest : Bool
  /-- The decision cannot be made at once: facts have to be examined (ZUP čl. 216 st. 1 a contrario; otherwise 30 days). -/
  needsExamination : Bool
  /-- The status is one of those for which the Commission gives its opinion (Law čl. 41 st. 1). -/
  opinionRequired : Bool
  /-- The procedure is stayed for a preliminary question (ZUP čl. 142, 143). -/
  stayed : Bool
  /-- One of the cases of ZUP čl. 139 (st. 4 of čl. 216: 15 days). -/
  shortened : Bool
  /-- The day the Commission received the request with the file. -/
  received : Nat
  /-- Further evidence has to be obtained for the opinion (Rulebook čl. 13 st. 2). -/
  furtherEvidence : Bool
  /-- All further information was collected within the 30 days and the opinion still cannot be given (Rulebook čl. 13 st. 5). -/
  stillUnclear : Bool
  deriving Repr

/-- The last day for the opinion under čl. 13 of the Rulebook, the 'drugi rok' of ZUP čl. 202 st. 5. -/
def lastDay (s : Case) : Nat :=
  s.received + 30 + (if s.stillUnclear then 60 else if s.furtherEvidence then 30 else 0)

/-- With the opinion given on day `o`, a decision made and served on day `d` keeps the procedure law: it comes within 60 days (čl. 216 st. 2),
and after the opinion (čl. 202 st. 4) unless the time for the opinion has run out (čl. 202 st. 5). -/
def Lawful (s : Case) (o d : Nat) : Prop :=
  d ≤ 60 ∧ (s.opinionRequired = true → o ≤ d ∨ lastDay s < d)

def zupSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o radu Komisije za davanje stručnog mišljenja radi utvrđivanja statusa posebne kategorije civilnih žrtava rata",
    gazette := "Službene novine Federacije BiH 5/24", article }

/-- A stay (ZUP čl. 142, 143) and the cases of čl. 139 with their own 15 days (čl. 216 st. 4). -/
def zupExceptions : List (Exception Case) :=
  [{ source := zupSource "čl. 142, 143", holds := fun s => s.stayed = true },
   { source := zupSource "čl. 216 st. 4", holds := fun s => s.shortened = true }]

/-- ZUP čl. 216 st. 2 with čl. 202 st. 4 and 5 (quoted above). Conditions: a procedure on a proper request that needs an examination. The day of
the opinion must leave a day on which the decision keeps both articles. -/
def sixtyDays : Norm Case Nat :=
  { source := zupSource "čl. 216 st. 2"
    scope := fun s => s.onProperRequest = true ∧ s.needsExamination = true
    exceptions := zupExceptions
    deontic := .duty fun s o => ∃ d, Lawful s o d }

/-- Rulebook čl. 13 st. 5 with st. 1 (quoted above): 30 days and 60 more from receipt. -/
def sixtyMore : Norm Case Nat :=
  { source := rulebookSource "čl. 13 st. 5"
    scope := fun s => s.opinionRequired = true ∧ s.stillUnclear = true
    deontic := .permission fun s o => o ≤ s.received + 90 }

/-- Rulebook čl. 13 st. 2 with st. 1: 30 days and at most 30 more from receipt. -/
def thirtyMore : Norm Case Nat :=
  { source := rulebookSource "čl. 13 st. 2"
    scope := fun s => s.opinionRequired = true ∧ s.furtherEvidence = true ∧ s.stillUnclear = false
    deontic := .permission fun s o => o ≤ s.received + 60 }

/-- While the Commission's own time still runs on day 60, an opinion after day 60 leaves the municipal body no lawful day. -/
theorem no_lawful_day (s : Case) (o : Nat) (hreq : s.opinionRequired = true) (hlast : 60 ≤ lastDay s) (ho : 60 < o) :
    ¬ ∃ d, Lawful s o d := by
  intro ⟨d, hd, h⟩
  have := h hreq
  omega

/-- A request filed on 1 March, received by the Commission on 5 March (day 4). All further information is there by 4 April and the opinion still
cannot be given. -/
def witness : Case :=
  { onProperRequest := true, needsExamination := true, opinionRequired := true, stayed := false, shortened := false, received := 4,
    furtherEvidence := true, stillUnclear := true }

theorem governed (s : Case) (h1 : s.onProperRequest = true) (h2 : s.needsExamination = true) (h3 : s.stayed = false)
    (h4 : s.shortened = false) : sixtyDays.applies s := by
  refine ⟨⟨h1, h2⟩, ?_⟩
  intro e he
  simp only [sixtyDays, zupExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [h3]
  · simp [h4]

/-- The witness: the Commission gives its opinion on 28 May (day 88), in time under čl. 13 st. 5 (until day 94). By 30 April (day 60) the
municipal body had to decide and serve; until 28 May it may not decide, and čl. 202 st. 5 does not free it, since the Commission is not late. -/
theorem conflict : GenuineConflict sixtyMore sixtyDays :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, governed _ rfl rfl rfl rfl, 88,
    (by decide : 88 ≤ 4 + 90), no_lawful_day witness 88 rfl (by decide) (by decide)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same with the shorter extension of st. 2, whatever st. 5 means: received on day 4, the opinion may come on day 64. -/
theorem conflict_short_extension : GenuineConflict thirtyMore sixtyDays :=
  ⟨{ witness with stillUnclear := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, governed _ rfl rfl rfl rfl, 64,
      (by decide : 64 ≤ 4 + 60), no_lawful_day _ 64 rfl (by decide) (by decide)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: an opinion given by day 60 leaves a lawful day. -/
theorem in_time (s : Case) (o : Nat) (h : o ≤ 60) : ∃ d, Lawful s o d :=
  ⟨60, Nat.le_refl _, fun _ => Or.inl h⟩

/-- Control: the 30 days of st. 1 alone never collide when the file reached the Commission by day 30. -/
theorem basic_period_fits (s : Case) (o : Nat) (hr : s.received ≤ 30) (h : o ≤ s.received + 30) : ∃ d, Lawful s o d :=
  in_time s o (by omega)

/-- Control: once the Commission's own time has run out before day 60, the body may decide without the opinion (ZUP čl. 202 st. 5). -/
theorem free_when_late (s : Case) (o : Nat) (h : lastDay s < 60) : ∃ d, Lawful s o d :=
  ⟨60, Nat.le_refl _, fun _ => Or.inr h⟩

/-- Control, the reading not taken: if the 60 days ran only from the day the file is complete (instruction 6/24 point 9, 'po pribavljanju
potrebne dokumentacije'), here the day of the opinion, every day of the opinion would leave a lawful day. -/
theorem apart_if_time_runs_from_opinion (o : Nat) : ∃ d, d ≤ o + 60 ∧ o ≤ d :=
  ⟨o, Nat.le_add_right _ _, Nat.le_refl _⟩

/-! ## The same case seen from the municipal body alone

The day of the opinion is now a fact, the conduct is the day of the decision. -/

/-- ZUP čl. 216 st. 2 for the municipal body. -/
def decideInTime : Norm (Case × Nat) Nat :=
  { source := zupSource "čl. 216 st. 2", enacted := 19980128
    scope := fun s => s.1.onProperRequest = true ∧ s.1.needsExamination = true ∧ s.1.stayed = false ∧ s.1.shortened = false
    deontic := .duty fun _ d => d ≤ 60 }

/-- The duty to wait for the opinion, freed by čl. 202 st. 5, with the source and date of the provision it is drawn from. -/
def waitForOpinion (src : Source) (enacted : Nat) : Norm (Case × Nat) Nat :=
  { source := src, enacted
    scope := fun s => s.1.opinionRequired = true
    deontic := .duty fun s d => s.2 ≤ d ∨ lastDay s.1 < d }

/-- Drawn from ZUP čl. 202 st. 4, the duty to wait and the duty to decide in time cannot both be met, and no rule orders them: the conditions
of the two articles of one act cross. -/
theorem body_caught : GenuineConflict decideInTime (waitForOpinion (zupSource "čl. 202 st. 4") 19980128) := by
  refine ⟨(witness, 88), ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, ?_⟩
  · intro d ⟨h1, h2⟩
    have h1' : d ≤ 60 := h1
    have h2' : 88 ≤ d ∨ 94 < d := h2
    omega
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro h
      have : false = true := h.1 ({ witness with opinionRequired := false }, 0) ⟨rfl, rfl, rfl, rfl⟩
      cases this
    · intro h
      have : false = true ∧ _ := h.1 ({ witness with onProperRequest := false }, 0) rfl
      cases this.1

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article := "čl. 41 st. 1" }

/-- Control, the main objection: drawn from čl. 41 st. 1 of the later Law alone (in force 17 August 2023), the duty to wait prevails over the
60 days, so the municipal body would do no wrong by waiting. This does not touch `conflict`: čl. 41 st. 1 sets no time, and what makes the body
wait past day 60 is the time of the Rulebook, which cannot lengthen the period of a law. -/
theorem wait_prevails_if_from_later_law : Settled (waitForOpinion lawSource 20230817) decideInTime := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have : false = true := hp.2.2.1 ({ witness with opinionRequired := false }, 0) ⟨rfl, rfl, rfl, rfl⟩
    cases this
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩ <;> exact h

end BihLaw.Findings.Bih2627
