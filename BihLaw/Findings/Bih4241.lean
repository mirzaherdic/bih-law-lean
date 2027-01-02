import BihLaw.Defeasible

/-!
# BIH-4241: a prisoner who returned late and is suspected of an offence, indictment rejected within a year: benefits not considered for 12 months vs considered upon the rejection (house rules of the prison in Sarajevo čl. 95 st. 1 b, items 1 and 2)

Formalized in MH-3684.

House rules of 4. 10. 2024, čl. 95 st. 1 tač. b:
* item 1: 'Osuđena osoba koja se ne vrati na vrijeme u zavod, a ista bude osumnjičena da je počinila novo krivično djelo od strane nadležnih organa prilikom
  korištenja vanzavodskih pogodnosti, ne može biti razmatrana za ponovo korištenje vanzavodskih pogodnosti u narednih 12 mjeseci od dana povratka u zavod'
* item 2: the same words up to 'ne može biti razmatrana', then 'za ponovno korištenje istih najmanje do okončanja istrage, odnosno do potvrđivanja ili odbijanja
  optužnice. U slučaju da protiv takve osuđene osobe optužnica bude potvrđena, ista ne može biti razmatrana … do pravomoćnog okončanja kaznenog postupka … U slučaju da
  optužnica bude odbijena, takvoj osuđenoj osobi vanzavodske pogodnosti će se razmatrati po odbijanju optužnice'

Čl. 96: after the periods of items 1 to 7, 'koje predstavljaju samo formalan uvjet za razmatranje', the services decide on the merits.

**What is compared.** The two items open with the same conditions, word for word, and each says what follows for that one person. So they are compared whole: equal
conditions, different consequences (`conflict`). The months since the return and the state of the case decide what each item asks at a given moment, so they
stand in the duty. The other choices are proved as controls, since *specialis* turns on them:
* only the last sentence of item 2, with the rejection as its condition: narrower than item 1, so it prevails (`settled_if_last_sentence_is_special`);
* the 12 months as the condition of item 1: then item 1 is the narrower one and prevails (`settled_if_months_are_a_condition`);
* both at once: the conditions cross and the conflict is genuine (`conflict_if_both_are_conditions`).
No words of the act choose between them. The equal opening words speak for the first.

**'Će se razmatrati po odbijanju optužnice'.** Taken: the benefits are considered from the rejection on. If the sentence only ends the ban of item 2, the two items are two
minimum waiting times, and waiting for the longer one meets both (`no_collision_if_ban_only_ends`). For that speak 'najmanje' in item 2 and čl. 96, which
has the periods of all items run out first; against it, that the sentence says 'će se razmatrati', while every ban of the article says 'ne može biti razmatrana'.

The slip: item 2 was most likely meant for a prisoner who returns on time (so the house rules of Zenica, čl. 167 st. 1 b). The text says 'ne vrati'.

To consider is not to grant (čl. 96): the conflict is about the consideration only. The witness came back by themselves
within 24 hours, so the three months of item 4 are over in the fifth month and no other ban of the article runs.
-/

namespace BihLaw.Findings.Bih4241

open BihLaw

/-- Where the criminal case stands. -/
inductive Case where
  | investigation
  | indicted
  | confirmed
  | rejected
  | finished
  deriving DecidableEq, Repr

/-- A prisoner back from a benefit outside the prison, at the moment the services could consider them again. -/
structure Moment where
  returnedLate : Bool
  /-- suspected by the competent bodies of a new offence during the benefit -/
  suspected : Bool
  /-- whole months since the return -/
  months : Nat
  case : Case
  deriving DecidableEq, Repr

inductive Conduct where
  | considered
  | notConsidered
  deriving DecidableEq, Repr

inductive Reading where
  /-- from the rejection on the benefits are considered -/
  | order
  /-- the rejection only ends the ban of item 2 -/
  | endOfBan
  deriving DecidableEq, Repr

def houseRules (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo"
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024", article }

/-- The opening words of both items. -/
def LateAndSuspected (m : Moment) : Prop := m.returnedLate = true ∧ m.suspected = true

/-- Item 1 (quoted above): no consideration in the 12 months after the return. -/
def item1 : Norm Moment Conduct :=
  { source := houseRules "čl. 95 st. 1 tač. b podtač. 1", enacted := 20241004, scope := LateAndSuspected
    deontic := .duty fun m c => m.months < 12 → c = .notConsidered }

/-- Item 2 (quoted above): no consideration until the indictment is confirmed or rejected; if confirmed, none until the case ends; if rejected, consideration. -/
def item2 (r : Reading) : Norm Moment Conduct :=
  { source := houseRules "čl. 95 st. 1 tač. b podtač. 2", enacted := 20241004, scope := LateAndSuspected
    deontic := .duty fun m c =>
      ((m.case = .investigation ∨ m.case = .indicted ∨ m.case = .confirmed) → c = .notConsidered) ∧
      (m.case = .rejected → r = .order → c = .considered) }

/-- Five months after the late return the court has rejected the indictment. -/
def fifthMonth : Moment := { returnedLate := true, suspected := true, months := 5, case := .rejected }

theorem collide_fifthMonth : Collide item1 (item2 .order) fifthMonth :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h₁, h₂⟩ => Conduct.noConfusion ((h₁ (by decide)).symm.trans (h₂.2 rfl rfl))⟩

/-- A prisoner came back late and is suspected of an offence committed outside; five months later the court rejects the indictment. Item 1 forbids considering them for
benefits for seven more months; item 2, for the same person, has the benefits considered upon the rejection. One article, equal conditions, no clause on
priority: nothing decides. -/
theorem conflict : GenuineConflict item1 (item2 .order) :=
  ⟨fifthMonth, collide_fifthMonth,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- If the rejection only ends the ban of item 2, leaving the prisoner out until both periods are over meets both items. -/
theorem no_collision_if_ban_only_ends (m : Moment) : ¬ Collide item1 (item2 .endOfBan) m :=
  fun ⟨_, _, h⟩ => h .notConsidered ⟨fun _ => rfl, fun _ => rfl, fun _ h => Reading.noConfusion h⟩

/-- After twelve months nothing collides. -/
theorem no_collision_after_a_year (r : Reading) (m : Moment) (hm : 12 ≤ m.months) : ¬ Collide item1 (item2 r) m := by
  intro ⟨_, _, h⟩
  have h12 : ¬ m.months < 12 := Nat.not_lt.2 hm
  by_cases hc : m.case = .rejected
  · exact h .considered ⟨fun h' => absurd h' h12, fun h' => by rw [hc] at h'; simp at h', fun _ _ => rfl⟩
  · exact h .notConsidered ⟨fun _ => rfl, fun _ => rfl, fun h' => absurd h' hc⟩

/-- The last sentence of item 2 as a rule of its own, for a rejected indictment. -/
def lastSentence : Norm Moment Conduct :=
  { source := houseRules "čl. 95 st. 1 tač. b podtač. 2", enacted := 20241004
    scope := fun m => LateAndSuspected m ∧ m.case = .rejected
    deontic := .duty fun _ c => c = .considered }

/-- Item 1 with the twelve months as its condition. -/
def item1WithinYear : Norm Moment Conduct :=
  { source := houseRules "čl. 95 st. 1 tač. b podtač. 1", enacted := 20241004
    scope := fun m => LateAndSuspected m ∧ m.months < 12
    deontic := .duty fun _ c => c = .notConsidered }

/-- Only the last sentence of item 2 compared with item 1: it is the special rule and prevails. -/
theorem settled_if_last_sentence_is_special : Settled lastSentence item1 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { fifthMonth with case := .investigation }, ⟨rfl, rfl⟩, fun h => Case.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The twelve months as a condition, against the whole of item 2: item 1 is the special rule and prevails. -/
theorem settled_if_months_are_a_condition (r : Reading) : Settled item1WithinYear (item2 r) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { fifthMonth with months := 13 }, ⟨rfl, rfl⟩, fun h => absurd h.2 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Both as conditions: they cross, and the conflict is genuine. -/
theorem conflict_if_both_are_conditions : GenuineConflict item1WithinYear lastSentence :=
  ⟨fifthMonth, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl⟩,
    fun _ ⟨h₁, h₂⟩ => Conduct.noConfusion (h₁.symm.trans h₂)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { fifthMonth with case := .investigation }) ⟨⟨rfl, rfl⟩, by decide⟩ fun h => Case.noConfusion h.2)
      (not_moreSpecific_of (t := { fifthMonth with months := 13 }) ⟨⟨rfl, rfl⟩, rfl⟩ fun h => absurd h.2 (by decide))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih4241
