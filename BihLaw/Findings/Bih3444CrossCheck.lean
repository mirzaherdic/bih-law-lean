import BihLaw.Defeasible

/-!
# BIH-3444, cross-check (MH-2519)

Second formalization, written from the claim and the articles in `corpus/` without opening the first module.

Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde bars from an office, or orders dismissal, because of pending criminal proceedings; čl. 19 of the FBiH law on
criminal procedure fixes from when such a consequence may take effect. For an offence punishable by up to five years or by a
fine that is the convicting judgment, not the confirmed indictment.
-/

namespace BihLaw.Findings.Bih3444CrossCheck

/-- The person's position under the cantonal law. -/
inductive Role where
  /-- candidate for policijski komesar (čl. 35) -/
  | commissionerCandidate
  /-- candidate for the Nezavisni odbor (čl. 26) -/
  | boardCandidate
  /-- member of the Nezavisni odbor (čl. 30) -/
  | boardMember
  /-- candidate for the Odbor za žalbe javnosti (čl. 58 st. 2) -/
  | complaintsCandidate
  /-- member of the Odbor za žalbe javnosti (čl. 58 st. 3) -/
  | complaintsMember
  deriving Repr, DecidableEq

/-- The person already holds the office (so the consequence is dismissal, not refusal). -/
def Role.holdsOffice : Role → Bool
  | .commissionerCandidate => false
  | .boardCandidate => false
  | .boardMember => true
  | .complaintsCandidate => false
  | .complaintsMember => true

/-- How far the criminal case has come. -/
inductive Stage where
  /-- no case -/
  | none
  /-- investigation ordered (čl. 231), no confirmed indictment -/
  | investigation
  /-- indictment confirmed (čl. 243), no judgment yet -/
  | confirmed
  /-- convicting judgment passed, not yet final -/
  | convicted
  /-- the case is over -/
  | ended
  deriving Repr, DecidableEq

structure Situation where
  role : Role
  /-- For a member: appointed under this law. Čl. 83 keeps members appointed under the earlier law in office
  until their term ends. -/
  appointedUnderThisLaw : Bool
  /-- The case runs before the courts and prosecutors of the Federation (criminal procedure law čl. 1). -/
  fbihProceedings : Bool
  stage : Stage
  /-- Highest prison term prescribed for the offence, in years (0: none). -/
  maxPrisonYears : Nat
  /-- A fine is prescribed as the main penalty, without prison. -/
  fineAsMainPenalty : Bool
  /-- The court itself banned the person from official duties (criminal procedure law čl. 140a). -/
  courtBan : Bool
  deriving Repr

/-- 'krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom' (čl. 19). -/
def LightOffence (s : Situation) : Prop := s.maxPrisonYears ≤ 5 ∨ s.fineAsMainPenalty = true

/-- The moment from which čl. 19 lets the consequences of proceedings take effect: the confirmed indictment, for a light
offence the convicting judgment ('bez obzira na to je li postala pravomoćna'). -/
def Onset (s : Situation) : Prop :=
  s.stage = .convicted ∨ (s.stage = .confirmed ∧ ¬ LightOffence s)

/-- The stage at which the cantonal condition is no longer met. -/
def Barred (inv : Bool) (s : Situation) : Prop :=
  s.stage = .confirmed ∨ s.stage = .convicted ∨ (inv = true ∧ s.stage = .investigation)

/-- Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde, čl. 26 tač. g; čl. 35 tač. f; čl. 30 st. 1 tač. a; čl. 58 st. 2; čl. 58 st. 3:

* čl. 26: 'Član Nezavisnog odbora može biti svako lice koje: … g) da se protiv njega ne vodi krivični postupak';
* čl. 35: 'Kandidat za policijskog komesara može biti lice koje ispunjava sljedeće uvjete: … f) da protiv njega nije
  pokrenut krivični postupak';
* čl. 30 st. 1: 'Skupština smjenjuje člana Nezavisnog odbora ako: a) prestane ispunjavati bilo koji od uvjeta iz člana 26.';
* čl. 58 st. 2: 'Član Odbora mora ispunjavati uvjete propisane članom 26. stav (1) tačke a), c) ,d), e), f), g), h) …';
* čl. 58 st. 3: 'Skupština, na prijedlog Komisije za izbor i imenovanje, razrješava člana Odbora ako utvrdi da taj član više
  ne ispunjava bilo koji od uvjeta …'. The situation is one in which that is established and proposed.

Whether an investigation (čl. 231 of the criminal procedure law) already is a 'krivični postupak' that is started and run is
not said; the parameter `inv` keeps both readings, and the conflict is proved on each. Once the indictment is confirmed the
person is 'optuženi' (čl. 21 tač. b) and proceedings run on any reading. The words 'nije pokrenut' are not read as reaching
proceedings that have ended.

Conduct (`Bool`): whether the competent body treats the pending proceedings as a bar, that is refuses the candidate as not
eligible or dismisses the member on that ground. Other grounds are left open and are no part of the conduct. -/
def canton (inv : Bool) : Norm Situation Bool where
  source :=
    { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
      act := "Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde"
      gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/15"
      article := "čl. 26 tač. g; čl. 35 tač. f; čl. 30 st. 1 tač. a; čl. 58 st. 2; čl. 58 st. 3" }
  scope s := Barred inv s ∧ (s.role.holdsOffice = true → s.appointedUnderThisLaw = true)
  deontic := .duty fun _ c => c = true

/-- Zakon o krivičnom postupku FBiH čl. 19: 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje
određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o
krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju
od dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna.'

`restricts` says for which positions the bar is a 'ograničenje određenih prava'. Before the onset no body may give the
proceedings that effect. 'Ako ovim zakonom nije drugačije određeno': the one rule of the same law found that touches an
office during the case is the court's own ban (čl. 140a), kept as an exception. -/
def zkpFor (restricts : Role → Bool) : Norm Situation Bool where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
      article := "čl. 19" }
  enacted := 20030801
  scope s := restricts s.role = true ∧
    (s.fbihProceedings = true ∧ (s.stage = .investigation ∨ s.stage = .confirmed ∨ s.stage = .convicted)) ∧ ¬ Onset s
  exceptions :=
    [{ source :=
        { jurisdiction := .fbih, rank := .law
          act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
          gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
          article := "čl. 140a st. 1" }
       holds := fun s => s.courtBan = true }]
  deontic := .duty fun _ c => c = false

/-- The reading taken: being barred from a public office, or removed from it, because proceedings run restricts a right in
every position the cantonal law names (čl. 2 st. 2 of the same law also lets rights be restricted before a final judgment
only under its own conditions). -/
def zkp : Norm Situation Bool := zkpFor fun _ => true

/-- A person in the given position, appointed under this law if a member, with a confirmed indictment before a court of the
Federation for an offence punishable by up to three years, no judgment yet and no ban by the court. -/
def witness (r : Role) : Situation :=
  { role := r, appointedUnderThisLaw := true, fbihProceedings := true, stage := .confirmed
    maxPrisonYears := 3, fineAsMainPenalty := false, courtBan := false }

theorem canton_witness (inv : Bool) (r : Role) : (canton inv).applies (witness r) := by
  simp [Norm.applies, canton, witness, Barred]

theorem zkpFor_witness (f : Role → Bool) (r : Role) (h : f r = true) : (zkpFor f).applies (witness r) := by
  simp [Norm.applies, zkpFor, witness, Onset, LightOffence, h]

theorem zkp_witness (r : Role) : zkp.applies (witness r) := zkpFor_witness _ r rfl

theorem unsettled (inv : Bool) (f : Role → Bool) :
    ¬ Settled (canton inv) (zkpFor f) ∧ ¬ Settled (zkpFor f) (canton inv) :=
  unsettled_of_order_ne (by simp [canton, zkpFor]) (fun h => h) (fun h => h)

/-- The conflict in every position: `witness r` falls under the cantonal norm (the indictment is confirmed) and under čl. 19
(light offence, no convicting judgment). The body must treat the proceedings as a bar and must not. The two laws belong to
different legal orders and neither gives way to the other in its text. -/
theorem conflict_role (inv : Bool) (r : Role) : GenuineConflictAt (canton inv) zkp (witness r) :=
  ⟨⟨canton_witness inv r, zkp_witness r,
    fun c h => by have h1 : c = true := h.1; have h2 : c = false := h.2; rw [h1] at h2; cases h2⟩, unsettled inv _⟩

/-- The main theorem, on either reading of when proceedings start. Witness: `witness .boardMember`. -/
theorem conflict (inv : Bool) : GenuineConflict (canton inv) zkp := ⟨_, conflict_role inv .boardMember⟩

/-- If only a person who already holds the office had a right to lose, the conflict stays for members. -/
theorem conflict_members_only (inv : Bool) : GenuineConflict (canton inv) (zkpFor Role.holdsOffice) :=
  ⟨witness .boardMember, ⟨canton_witness inv _, zkpFor_witness _ _ rfl,
    fun c h => by have h1 : c = true := h.1; have h2 : c = false := h.2; rw [h1] at h2; cases h2⟩, unsettled inv _⟩

/-- Control: if the condition were a mere requirement of the office and no restriction of a right, čl. 19 would not speak
of it and nothing would collide. -/
theorem no_collision_if_no_right (inv : Bool) (s : Situation) : ¬ Collide (canton inv) (zkpFor fun _ => false) s :=
  fun h => by have := h.2.1.1.1; cases this

/-- Control: for an offence punishable by more than five years, once the indictment is confirmed, nothing collides. -/
theorem no_collision_heavy (inv : Bool) (s : Situation) (h5 : 5 < s.maxPrisonYears) (hf : s.fineAsMainPenalty = false)
    (hs : s.stage = .confirmed) : ¬ Collide (canton inv) zkp s := by
  intro h
  refine h.2.1.1.2.2 (Or.inr ⟨hs, ?_⟩)
  intro hl
  cases hl with
  | inl hl => omega
  | inr hl => rw [hf] at hl; cases hl

/-- Added in the comparison with the first module: the reading that the canton only orders the consequence and čl. 19 gives its
first day, because the condition names no day and no stage. -/
def cantonDay19 (inv : Bool) : Norm Situation Bool :=
  { canton inv with scope := fun s => (canton inv).scope s ∧ Onset s }

/-- On that reading nothing collides, whatever čl. 19 is taken to restrict. The words do not decide against it, so the
finding stays a candidate. -/
theorem no_collision_if_zkp_sets_the_day (inv : Bool) (f : Role → Bool) (s : Situation) :
    ¬ Collide (cantonDay19 inv) (zkpFor f) s :=
  fun h => h.2.1.1.2.2 h.1.1.2

end BihLaw.Findings.Bih3444CrossCheck
