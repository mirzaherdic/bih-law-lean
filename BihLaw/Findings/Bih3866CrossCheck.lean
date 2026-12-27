import BihLaw.Defeasible

/-!
# BIH-3866, second formalization (MH-2593)

Written from the claim and the articles alone: the RS law on social protection (37/12 to 59/26, amendments applied by the project) and
the RS law on criminal procedure (53/12 to 15/21, amendments applied by the project).

The law on social protection says that a person against whom criminal proceedings are conducted may not do independent social work.
The procedure law says from when a restriction of rights that another rule ties to the opening of proceedings takes effect: from the
confirmation of the indictment, and for an offence with a fine or up to five years of prison only from the convicting judgment. Before
that judgment the first rule bars the person and the second says that the bar has not begun.

The two laws are of one legal order and one rank. The procedure law is later (19 June against 5 May 2012). Whether the bar is
the special rule turns on what is compared, and the text does not say:

* The bar as it is written covers any criminal proceedings, also those before the Court of BiH or a court of the Federation, which are not
  conducted under the RS law. Then the conditions cross, and the later procedure law prevails: `settled_as_written`.
* If only proceedings under the RS law are taken, the bar is one of the many restrictions čl. 18 speaks of, so it is the narrower and
  earlier rule against a later general one, and the conflict is genuine: `conflict`.
-/

namespace BihLaw.Findings.Bih3866CrossCheck

/-- What the person wants to do. -/
inductive Activity where
  /-- independent social work (social protection law čl. 123): counselling and specialised social services -/
  | socialWork
  /-- something else that a rule closes to a person because criminal proceedings have been opened -/
  | otherwiseRestricted
  /-- something no such rule closes -/
  | free
  deriving Repr, DecidableEq

/-- How far the proceedings have come. -/
inductive Stage where
  | none
  | investigation
  | indictmentConfirmed
  | convictedNotFinal
  | ended
  deriving Repr, DecidableEq

structure Situation where
  activity : Activity
  stage : Stage
  /-- the proceedings are conducted under the RS law, before a court of Republika Srpska (its čl. 1) -/
  underRsLaw : Bool
  /-- a fine is the only principal penalty prescribed -/
  fineOnly : Bool
  /-- the longest prison term prescribed, in months -/
  maxPrisonMonths : Nat
  deriving Repr, DecidableEq

/-- How the ministry that decides on the approval (social protection law čl. 125) and the inspection treat the person. -/
inductive Conduct where
  /-- as barred because of the proceedings -/
  | barred
  /-- as not barred by them -/
  | notBarred
  deriving Repr, DecidableEq

def Situation.running (s : Situation) : Prop :=
  s.stage = .investigation ∨ s.stage = .indictmentConfirmed ∨ s.stage = .convictedNotFinal

/-- "кривична дјела за која је прописана као главна казна новчана казна или затвор до пет година" -/
def Situation.light (s : Situation) : Prop := s.fineOnly = true ∨ s.maxPrisonMonths ≤ 60

/-- When the consequences of the proceedings have begun under čl. 18. -/
def Situation.begun (s : Situation) : Prop :=
  s.stage = .convictedNotFinal ∨ (s.stage = .indictmentConfirmed ∧ ¬ s.light)

def social : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o socijalnoj zaštiti"
    gazette := "Službeni glasnik Republike Srpske 37/12, 90/16, 94/19, 42/20, 36/22, 59/26", article := "čl. 124 st. 2" }

def procedure : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске"
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article := "čl. 18" }

/-- Čl. 124 st. 2: "Poslove iz člana 123. ovog zakona ne može obavljati lice protiv koga se vodi krivični postupak ili koje je pravosnažno
osuđeno za krivično djelo." Only the first case, proceedings that are running, is this norm; a final conviction is another ground
and no consequence of the opening of proceedings. The words set no limit to an offence, a stage or a court. In force since 5 May 2012 and
not amended. -/
def bar : Norm Situation Conduct :=
  { source := social
    enacted := 20120505
    scope := fun s => s.activity = .socialWork ∧ s.running
    deontic := .duty fun _ c => c = .barred }

/-- The same ban taken only for proceedings under the RS law, those čl. 18 can speak of. -/
def barUnderRsLaw : Norm Situation Conduct :=
  { bar with scope := fun s => s.activity = .socialWork ∧ s.running ∧ s.underRsLaw = true }

/-- Čl. 18: "Када је прописано да покретање кривичног поступка има за посљедицу ограничење одређених права, ове посљедице, ако овим
законом није другачије одређено, наступају потврђивањем оптужнице, а за кривична дјела за која је прописана као главна казна новчана
казна или затвор до пет година - од дана када је донесена осуђујућа пресуда, без обзира на то да ли је постала правоснажна." It covers
every restriction a rule ties to the proceedings. 'Овим законом' is the procedure law itself, which has no other rule for social work, so
the proviso leaves no exception here. In force since 19 June 2012 (53/12 of 11 June, čl. 430). -/
def start : Norm Situation Conduct :=
  { source := procedure
    enacted := 20120619
    scope := fun s => s.activity ≠ .free ∧ s.running ∧ s.underRsLaw = true
    deontic := .duty fun s c => c = .barred ↔ s.begun }

/-- A social worker with every condition of čl. 124 st. 1 asks for the approval. An indictment against them for an offence with up to three
years of prison has been confirmed by a court of Republika Srpska; there is no judgment yet. The proceedings are running (čl. 124
st. 2), and their consequences have not begun (čl. 18). With a confirmed indictment it does not matter when proceedings are opened. -/
def witness : Situation :=
  { activity := .socialWork, stage := .indictmentConfirmed, underRsLaw := true, fineOnly := false, maxPrisonMonths := 36 }

theorem witness_running : witness.running := Or.inr (Or.inl rfl)

theorem witness_not_begun : ¬ witness.begun := by
  intro h
  rcases h with h | ⟨_, h⟩
  · cases h
  · exact h (Or.inr (by decide))

/-- No treatment of the witness honours both. -/
theorem no_conduct (c : Conduct) : ¬ (c = .barred ∧ (c = .barred ↔ witness.begun)) :=
  fun ⟨h, hi⟩ => witness_not_begun (hi.1 h)

/-- The literal collision, whatever the priority rules say. -/
theorem collide : Collide bar start witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, witness_running⟩,
    Norm.applies_of_no_exceptions rfl ⟨(by intro h; cases h), witness_running, rfl⟩, no_conduct⟩

/-- **BIH-3866, on the reading that compares proceedings under the RS law only.** The bar is then strictly narrower and earlier, čl. 18
general and later: the two rules point in opposite directions and nothing decides. -/
theorem conflict : GenuineConflict barUnderRsLaw start :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, witness_running, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨(by intro h; cases h), witness_running, rfl⟩, no_conduct⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun t h => ⟨(by rw [h.1]; intro h'; cases h'), h.2.1, h.2.2⟩,
        { witness with activity := .otherwiseRestricted }, ⟨(by intro h; cases h), witness_running, rfl⟩,
        by intro h; cases h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- **The bar as it is written.** It also covers proceedings that are not under the RS law, and čl. 18 also covers other restrictions, so
neither is narrower; the later procedure law prevails. -/
theorem settled_as_written : Settled start bar := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 { witness with underRsLaw := false } ⟨rfl, witness_running⟩
    cases h.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (Nat.lt_irrefl _)
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- So on the words of the bar there is no genuine conflict. -/
theorem not_genuine_as_written : ¬ GenuineConflict bar start :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inr settled_as_written) hg

/-- Control: once a convicting judgment is given, also one that is not final, both laws bar the person. -/
theorem no_conflict_after_judgment (s : Situation) (h : s.stage = .convictedNotFinal) :
    ¬ GenuineConflictAt barUnderRsLaw start s :=
  fun hg => hg.1.2.2 .barred ⟨rfl, fun _ => Or.inl h, fun _ => rfl⟩

/-- Control: čl. 18 read as an exception of the bar (it is written for just such rules and says when they begin to work): the bar gives
way until the consequences have begun, and nothing collides. -/
theorem no_conflict_if_read_together (s : Situation) :
    ¬ GenuineConflictAt
      { barUnderRsLaw with exceptions := [⟨procedure, fun s => ¬ s.begun⟩] } start s := by
  intro hg
  by_cases hb : s.begun
  · exact hg.1.2.2 .barred ⟨rfl, fun _ => hb, fun _ => rfl⟩
  · exact hg.1.1.2 _ (List.Mem.head _) hb

end BihLaw.Findings.Bih3866CrossCheck
