import BihLaw.Defeasible

/-!
# BIH-1882, second formalization (MH-1713): a sound index finger that gives a poor print

Written without sight of the first module. Texts read in `corpus/`: Zakon o putnim ispravama BiH čl. 3, 4, 8a, 18, 19, 19c,
29; Uputstvo 83/13 (whole); Zakon o Agenciji čl. 8, 9, 23.

* **Law**, čl. 19c st. 2: "Od lica iz stava 1. ovog člana uzimaju se otisci lijevog i desnog kažiprsta, ako podnosilac zahtjeva
  nema kažiprst ili je vrh kažiprsta povrijeđen, uzima se otisak srednjeg ili nekog drugog prsta, …" St. 1 counts the prints:
  "otisak dva prsta".
* **Instruction**, čl. 5 st. 3: "Za svaku ruku, ukoliko je kažiprst povrijeđen ili nedostaje, ili ima ISO/IEC 1979-4 rezultat
  od 0 do 25, uzima se otisak srednjeg prsta, prstenjaka ili palca iste ruke te će se uzeti u obzir i bit će snimljen najviši ISO
  rezultat koji je moguć. Ako svi prsti jedne ruke daju otisak lošeg kvaliteta …, uzet će se otisak prsta sa najboljim rezultatom."

**A third ground.** The law replaces the index finger in two cases, a missing finger and an injured tip. A poor score of a sound
finger is neither. Čl. 19c st. 5 lets the Agency prescribe "detaljnije načine uzimanja": how the prints are taken, not which
fingers when the law has named them. It is not a clause by which the law gives way.

**What is compared** is the print recorded for the document. Trying the scanner on several fingers breaks neither rule.
-/

namespace BihLaw.Findings.Bih1882CrossCheck

inductive Hand where
  | left
  | right
  deriving DecidableEq

inductive Finger where
  | thumb
  | index
  | middle
  | ring
  | little
  deriving DecidableEq

/-- Whether medical reasons stand in the way of taking prints. -/
inductive Medical where
  | none
  /-- čl. 29 st. 4 of the law: a passport of shorter validity -/
  | temporary
  /-- čl. 19c st. 2, second sentence; čl. 5 st. 4 of the instruction -/
  | permanent
  deriving DecidableEq

/-- An applicant for a travel document. -/
structure Applicant where
  /-- the document is electronic (čl. 19c st. 1, čl. 8a st. 1) -/
  electronic : Bool
  age : Nat
  hasHand : Hand → Bool
  hasFinger : Hand → Finger → Bool
  /-- the tip of the index finger is injured -/
  tipInjured : Hand → Bool
  /-- ISO/IEC score of the finger's print -/
  score : Hand → Finger → Nat
  medical : Medical
  /-- applied for a travel document or an identity card in the last 36 months (instruction čl. 2 st. 2) -/
  recentApplication : Bool
  /-- sent to have the data taken again (instruction čl. 2 st. 3) -/
  sentForRetaking : Bool

/-- The fingers whose prints are recorded for the document. -/
abbrev Prints := Hand → Finger → Bool

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o putnim ispravama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13"
    article := article }

def instruction (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Uputstvo o načinu uzimanja biometrijskih podataka u postupku izdavanja putnih isprava"
    gazette := "Službeni glasnik BiH 83/13"
    article := article }

/-- Čl. 19c st. 2, first rule. Conditions: an electronic document (st. 1); both hands, both index fingers, neither tip injured
(otherwise the same sentence has another rule). Exceptions: permanent medical reasons, a temporary obstacle (čl. 29 st. 4), a
child under twelve (st. 4). Content: the prints of the left and the right index finger, and with st. 1 ('dva prsta') no other. -/
def indexFingers : Norm Applicant Prints :=
  { source := law "čl. 19c st. 2"
    scope := fun s => s.electronic = true ∧
      ∀ h, s.hasHand h = true ∧ s.hasFinger h .index = true ∧ s.tipInjured h = false
    exceptions :=
      [{ source := law "čl. 19c st. 2", holds := fun s => s.medical = .permanent },
       { source := law "čl. 29 st. 4", holds := fun s => s.medical = .temporary },
       { source := law "čl. 19c st. 4", holds := fun s => s.age < 12 }]
    deontic := .duty fun _ c => ∀ h f, c h f = true ↔ f = .index }

/-- The hands čl. 5 st. 3 speaks of: the index finger is injured, missing, or scores 0 to 25. -/
def PoorHand (s : Applicant) (h : Hand) : Prop :=
  s.hasHand h = true ∧ (s.tipInjured h = true ∨ s.hasFinger h .index = false ∨ s.score h .index ≤ 25)

/-- All the fingers of the hand give a poor print. -/
def AllPoor (s : Applicant) (h : Hand) : Prop :=
  ∀ f, s.hasFinger h f = true → s.score h f ≤ 25

/-- 'srednjeg prsta, prstenjaka ili palca' -/
def Finger.substitute : Finger → Bool
  | .middle | .ring | .thumb => true
  | _ => false

/-- Čl. 5 st. 3. Content, for each such hand: a print of the middle finger, ring finger or thumb, the one with the highest score;
where every finger is poor, the finger with the best score, which may be the index finger. Exceptions: čl. 5 st. 4, the law's
čl. 29 st. 4, čl. 7 st. 1, and čl. 2 st. 2 (nothing is taken again) unless st. 3 applies. -/
def betterFinger : Norm Applicant Prints :=
  { source := instruction "čl. 5 st. 3"
    enacted := 20131105
    scope := fun s => ∃ h, PoorHand s h
    exceptions :=
      [{ source := instruction "čl. 5 st. 4", holds := fun s => s.medical = .permanent },
       { source := law "čl. 29 st. 4", holds := fun s => s.medical = .temporary },
       { source := instruction "čl. 7 st. 1", holds := fun s => s.age < 12 },
       { source := instruction "čl. 2 st. 2", holds := fun s => s.recentApplication = true ∧ s.sentForRetaking = false }]
    deontic := .duty fun s c => ∀ h, PoorHand s h →
      (¬ AllPoor s h → ∃ f, c h f = true ∧ f.substitute = true ∧
        ∀ g, g.substitute = true → s.hasFinger h g = true → s.score h g ≤ s.score h f) ∧
      (AllPoor s h → ∃ f, c h f = true ∧
        ∀ g, s.hasFinger h g = true → s.score h g ≤ s.score h f) }

/-- A bylaw against its law, and neither text gives way. -/
theorem unsettled : ¬ Settled indexFingers betterFinger ∧ ¬ Settled betterFinger indexFingers :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The two collide wherever both apply and some hand has a poor index finger beside a finger that gives a good print. -/
theorem conflict_where_another_is_good (s : Applicant) (ha : indexFingers.applies s) (hb : betterFinger.applies s)
    (h : Hand) (hp : PoorHand s h) (hg : ¬ AllPoor s h) : GenuineConflictAt indexFingers betterFinger s := by
  refine ⟨⟨ha, hb, ?_⟩, unsettled⟩
  intro c ⟨hlaw, hins⟩
  obtain ⟨f, hf, hsub, _⟩ := (hins h hp).1 hg
  rw [(hlaw h f).1 hf] at hsub
  cases hsub

/-- An adult with sound hands; the left index finger, worn smooth by work, scores 20, every other finger 60. -/
def witness : Applicant :=
  { electronic := true, age := 40, hasHand := fun _ => true, hasFinger := fun _ _ => true, tipInjured := fun _ => false
    score := fun h f => if h = .left ∧ f = .index then 20 else 60
    medical := .none, recentApplication := false, sentForRetaking := false }

theorem witness_law : indexFingers.applies witness := by
  refine ⟨⟨rfl, fun _ => ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  simp [indexFingers, witness]

theorem witness_instruction : betterFinger.applies witness := by
  refine ⟨⟨.left, rfl, Or.inr (Or.inr (by decide))⟩, ?_⟩
  simp [betterFinger, witness]

/-- **Čl. 5 st. 3 of the instruction against čl. 19c st. 2 of the law.** The witness has both index fingers, uninjured, so the law
takes their prints and no other. The left one scores 20, so the instruction takes the left middle finger, ring finger or thumb. -/
theorem conflict : GenuineConflict indexFingers betterFinger :=
  ⟨witness, conflict_where_another_is_good witness witness_law witness_instruction .left
    ⟨rfl, Or.inr (Or.inr (by decide))⟩ (fun h => absurd (h .middle rfl) (by decide))⟩

/-! ## Controls -/

/-- Where the index finger is the best of a hand of poor fingers, the instruction takes it too: no collision. -/
theorem no_collision_if_index_is_best (s : Applicant)
    (hs : ∀ h, PoorHand s h → AllPoor s h ∧ ∀ g, s.hasFinger h g = true → s.score h g ≤ s.score h .index) :
    ¬ Collide indexFingers betterFinger s := by
  intro hc
  refine hc.2.2 (fun _ f => decide (f = .index)) ⟨fun _ f => by simp, ?_⟩
  intro h hp
  exact ⟨fun hn => absurd (hs h hp).1 hn, fun _ => ⟨.index, by simp, (hs h hp).2⟩⟩

/-- An injured index finger is outside the finding: the law itself then takes another finger. -/
theorem injured_outside (s : Applicant) (h : Hand) (hi : s.tipInjured h = true) : ¬ Collide indexFingers betterFinger s := by
  intro hc
  have := (hc.1.1.2 h).2.2
  rw [hi] at this
  cases this

end BihLaw.Findings.Bih1882CrossCheck
