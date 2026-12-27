import BihLaw.Defeasible

/-!
# BIH-3440, cross-check (MH-2519)

Second formalization, written from the claim and the articles in `corpus/` without opening the first module.

Zakon o unutarnjim poslovima Županije Posavske bars from an office, or orders dismissal, because of pending criminal proceedings; čl. 19 of the FBiH law on
criminal procedure fixes from when such a consequence may take effect. For an offence punishable by up to five years or by a
fine that is the convicting judgment, not the confirmed indictment.
-/

namespace BihLaw.Findings.Bih3440CrossCheck

/-- The person's position under the cantonal law. -/
inductive Role where
  /-- candidate for the Neovisni odbor (čl. 28) -/
  | boardCandidate
  /-- member of the Neovisni odbor (čl. 32) -/
  | boardMember
  /-- candidate for the Ured za pritužbe javnosti (čl. 57) -/
  | officeCandidate
  /-- chair or member of the Ured (čl. 61) -/
  | officeMember
  deriving Repr, DecidableEq

/-- The person already holds the office (so the consequence is dismissal, not refusal). -/
def Role.holdsOffice : Role → Bool
  | .boardCandidate => false
  | .boardMember => true
  | .officeCandidate => false
  | .officeMember => true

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
  /-- For a member: appointed under this law. Čl. 85 st. 2 keeps members appointed under the earlier law in office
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
def Barred (s : Situation) : Prop :=
  s.stage = .confirmed ∨ s.stage = .convicted

/-- Zakon o unutarnjim poslovima Županije Posavske, čl. 28 tač. h; čl. 57 tač. g; čl. 32 st. 1 tač. a; čl. 61 st. 1:

* čl. 28: 'Član Neovisnog odbora može biti svaka osoba: … h) protiv koje nije pokrenut kazneni postupak i potvrđena
  optužnica sukladno zakonima o kaznenom postupku u Bosni i Hercegovini';
* čl. 57: 'Član Ureda mora ispunjavati sljedeće uvjete: … g) da protiv njega nije pokrenut kazneni postupak i potvrđena
  optužnica sukladno zakonima o kaznenom postupku u Bosni i Hercegovini';
* čl. 32 st. 1: 'Skupština će razriješiti člana Neovisnog odbora prije isteka mandata u slučajevima ako: a) prestane
  ispunjavati bilo koji od uvjeta na temelju kojih je imenovan …' (the source writes 'Skupštinaće');
* čl. 61 st. 1: 'Ministar razrješuje predsjedavajućeg ili člana Ureda ako više ne ispunjavaju bilo koji od uvjeta
  predviđenih za imenovanje.'

The condition fails only when proceedings were started **and** the indictment is confirmed.

Conduct (`Bool`): whether the competent body treats the pending proceedings as a bar, that is refuses the candidate as not
eligible or dismisses the member on that ground. Other grounds are left open and are no part of the conduct. -/
def canton : Norm Situation Bool where
  source :=
    { jurisdiction := .canton "Posavski", rank := .law
      act := "Zakon o unutarnjim poslovima Županije Posavske"
      gazette := "Narodne novine Županije Posavske 14/21"
      article := "čl. 28 tač. h; čl. 57 tač. g; čl. 32 st. 1 tač. a; čl. 61 st. 1" }
  scope s := Barred s ∧ (s.role.holdsOffice = true → s.appointedUnderThisLaw = true)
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

theorem canton_witness (r : Role) : (canton).applies (witness r) := by
  simp [Norm.applies, canton, witness, Barred]

theorem zkpFor_witness (f : Role → Bool) (r : Role) (h : f r = true) : (zkpFor f).applies (witness r) := by
  simp [Norm.applies, zkpFor, witness, Onset, LightOffence, h]

theorem zkp_witness (r : Role) : zkp.applies (witness r) := zkpFor_witness _ r rfl

theorem unsettled (f : Role → Bool) :
    ¬ Settled (canton) (zkpFor f) ∧ ¬ Settled (zkpFor f) (canton) :=
  unsettled_of_order_ne (by simp [canton, zkpFor]) (fun h => h) (fun h => h)

/-- The conflict in every position: `witness r` falls under the cantonal norm (the indictment is confirmed) and under čl. 19
(light offence, no convicting judgment). The body must treat the proceedings as a bar and must not. The two laws belong to
different legal orders and neither gives way to the other in its text. -/
theorem conflict_role (r : Role) : GenuineConflictAt (canton) zkp (witness r) :=
  ⟨⟨canton_witness r, zkp_witness r,
    fun c h => by have h1 : c = true := h.1; have h2 : c = false := h.2; rw [h1] at h2; cases h2⟩, unsettled _⟩

/-- The certified statement. Witness: `witness .boardMember`. -/
theorem conflict : GenuineConflict (canton) zkp := ⟨_, conflict_role .boardMember⟩

/-- If only a person who already holds the office had a right to lose, the conflict stays for members. -/
theorem conflict_members_only : GenuineConflict (canton) (zkpFor Role.holdsOffice) :=
  ⟨witness .boardMember, ⟨canton_witness _, zkpFor_witness _ _ rfl,
    fun c h => by have h1 : c = true := h.1; have h2 : c = false := h.2; rw [h1] at h2; cases h2⟩, unsettled _⟩

/-- Control: if the condition were a mere requirement of the office and no restriction of a right, čl. 19 would not speak
of it and nothing would collide. -/
theorem no_collision_if_no_right (s : Situation) : ¬ Collide (canton) (zkpFor fun _ => false) s :=
  fun h => by have := h.2.1.1.1; cases this

/-- Control: for an offence punishable by more than five years, once the indictment is confirmed, nothing collides. -/
theorem no_collision_heavy (s : Situation) (h5 : 5 < s.maxPrisonYears) (hf : s.fineAsMainPenalty = false)
    (hs : s.stage = .confirmed) : ¬ Collide (canton) zkp s := by
  intro h
  refine h.2.1.1.2.2 (Or.inr ⟨hs, ?_⟩)
  intro hl
  cases hl with
  | inl hl => omega
  | inr hl => rw [hf] at hl; cases hl

/-- The cantonal norm if 'sukladno zakonima o kaznenom postupku …' brought in čl. 19's own moment. Those words say by
which laws proceedings are started and the indictment confirmed, not when the bar begins: the article names that moment
itself, the confirmed indictment. This is the reading not taken. -/
def canton19 : Norm Situation Bool :=
  { canton with scope := fun s => canton.scope s ∧ Onset s }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_reference (s : Situation) : ¬ Collide canton19 zkp s :=
  fun h => h.2.1.1.2.2 h.1.1.2

end BihLaw.Findings.Bih3440CrossCheck
