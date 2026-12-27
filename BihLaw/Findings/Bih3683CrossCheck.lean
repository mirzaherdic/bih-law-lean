import BihLaw.Defeasible

/-!
# BIH-3683, cross-check (MH-2544)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

Brčko District. A disputed boundary surface worth no more than a small claim, no agreement. Zakon o vanparničnom postupku
(ZVP) čl. 168 st. 1: by the stronger right, and by the last peaceful possession only if that is not possible. Zakon o
vlasništvu i drugim stvarnim pravima (ZV) čl. 189 st. 3: by the last peaceful possession.

The ZVP (5/01) is the earlier law and its rule the narrower one; the ZV (11/01) is later. The two rules on priority point
opposite ways. ZV čl. 210 lists the laws that stop applying, and the ZVP is not among them. The result depends on whether
čl. 189 reaches every proposal the ZVP admits (`settled_if_by_right_only`).
-/

namespace BihLaw.Findings.Bih3683CrossCheck

/-- Who proposed that the boundary be set. -/
inductive Proposer where
  /-- the owner of one of the parcels -/
  | owner
  /-- a possessor whose right derives from the owner (ZV čl. 186 st. 3) -/
  | possessorByRight
  /-- a possessor without such a right ('odnosno posjednika', ZVP čl. 165 st. 1) -/
  | barePossessor
  /-- 'kada je to zakonom određeno i ovlašteni organ' (ZVP čl. 165 st. 1) -/
  | authorisedBody
  deriving DecidableEq

/-- A proposal to set the boundary between two parcels. A line is given by its distance in centimetres from a fixed point;
`none`: it cannot be established. -/
structure Boundary where
  proposer : Proposer
  /-- 'međašnji znaci uništeni, oštećeni ili pomjereni' (ZVP čl. 164) -/
  marksGoneDamagedOrMoved : Bool
  /-- 'se međe više ne raspoznaju', or the marks so damaged that this may happen (ZV čl. 189 st. 1) -/
  unrecognisable : Bool
  /-- 'spor o međašnjoj površini' (ZVP čl. 168, 169); 'ili su sporne' (ZV čl. 189 st. 1) -/
  disputed : Bool
  /-- the value of the disputed surface, in fening -/
  value : Nat
  /-- the line of the stronger right -/
  strongerRight : Option Nat
  /-- the line of the last peaceful possession -/
  lastPossession : Option Nat
  /-- the line of the cadastral plan -/
  cadastral : Option Nat
  /-- the parties agree that the cadastral plan be used (ZVP čl. 168 st. 2, ZV čl. 189 st. 2) -/
  agreeOnCadastre : Bool
  /-- the parties agree that the stronger right be used whatever the value (ZVP čl. 168 st. 3) -/
  agreeOnStrongerRight : Bool
  /-- the line the parties agree on (ZVP čl. 166, ZV čl. 189 st. 3) -/
  agreedLine : Option Nat
  /-- building land on which no ownership exists and which is parcelled (ZVP čl. 172) -/
  unownedBuildingLand : Bool
  /-- the proceedings began before the ZV entered into force (ZV čl. 210a) -/
  begunBeforeZv : Bool

/-- Zakon o parničnom postupku Brčko čl. 422 st. 1: 5.000,00 KM. -/
def smallClaims : Nat := 500000

/-- The line the court fixes. -/
abbrev Conduct := Nat

def zvpSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o vanparničnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 5/01, 36/17", article := article }

def zvSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o vlasništvu i drugim stvarnim pravima",
    gazette := "Službeni glasnik Brčko distrikta BiH 8/24 (prečišćeni tekst; 11/01, 8/03, 40/04, 19/07, 26/21, 44/22)",
    article := article }

/-- ZVP čl. 168 st. 1: 'na temelju jačeg prava, a ako to nije moguće onda na temelju poslednjeg mirnog posjeda. Ukoliko se
spor ne može riješiti ni na ovaj način, … podijeliti po pravičnosti' (a line of the court's choice). -/
def zvpLine (s : Boundary) (line : Nat) : Prop :=
  match s.strongerRight, s.lastPossession with
  | some l, _ => line = l
  | none, some l => line = l
  | none, none => True

/-- ZV čl. 189 st. 2: by the cadastral plan 'ako je to moguće i ako na to stranke pristaju'. St. 3: otherwise 'prema
sporazumu susjeda …, a ukoliko se sporazum ne postigne, prema posljednjem mirnom posjedu, a ako ne uspije utvrditi posljednji
mirni posjed - prema pravičnoj ocjeni' (a line of the court's choice). -/
def zvLine (s : Boundary) (line : Nat) : Prop :=
  match s.agreeOnCadastre, s.cadastral with
  | true, some l => line = l
  | _, _ =>
    match s.agreedLine, s.lastPossession with
    | some l, _ => line = l
    | none, some l => line = l
    | none, none => True

/-- ZVP čl. 168 st. 1: 'spor o međašnjoj površini čija vrijednost ne prelazi vrijednost spora male vrijednosti'; čl. 164:
the marks are destroyed, damaged or moved; čl. 166 st. 2: 'Ako sudionici ne postignu sporazum'. Exceptions: st. 2 (agreement
on the cadastral plan) and čl. 172 (building land without ownership). `enacted` is the day of adoption: 5/01 entered into
force on the eighth day after a publication whose day is not known; `conflict_any_date` shows it does not matter. -/
def nonContentious : Norm Boundary Conduct :=
  { source := zvpSource "čl. 168 st. 1"
    enacted := 20010430
    scope := fun s => s.marksGoneDamagedOrMoved = true ∧ s.disputed = true ∧ s.agreedLine = none ∧ s.value ≤ smallClaims
    exceptions :=
      [{ source := zvpSource "čl. 168 st. 2", holds := fun s => s.agreeOnCadastre = true },
       { source := zvpSource "čl. 172", holds := fun s => s.unownedBuildingLand = true }]
    deontic := .duty zvpLine }

/-- ZV čl. 189 st. 1: the marks are damaged so that the boundary may become unrecognisable, or it no longer is recognisable,
'ili su sporne'. The rule is read for the proceedings on boundaries as such, whoever opened them: st. 3 speaks to the
court, and 'susjed' is not limited to the owner. The control `settled_if_by_right_only` takes the other reading. St. 2 and 3
are one ladder of measures for all these cases, so their steps stand in the conduct, not in `scope`. Čl. 210a leaves
earlier proceedings to the earlier rules. In force 14. 10. 2001 (čl. 211). -/
def ownership : Norm Boundary Conduct :=
  { source := zvSource "čl. 189 st. 3"
    enacted := 20011014
    scope := fun s => s.unrecognisable = true ∨ s.disputed = true
    exceptions := [{ source := zvSource "čl. 210a", holds := fun s => s.begunBeforeZv = true }]
    deontic := .duty zvLine }

/-- An owner proposes that the boundary be set. The marks were moved, a surface worth 3.000 KM is disputed, nothing is
agreed. The stronger right gives one line, the last peaceful possession another two metres away. -/
def witness : Boundary :=
  { proposer := .owner, marksGoneDamagedOrMoved := true, unrecognisable := false, disputed := true, value := 300000,
    strongerRight := some 1000, lastPossession := some 1200, cadastral := none, agreeOnCadastre := false,
    agreeOnStrongerRight := false, agreedLine := none, unownedBuildingLand := false, begunBeforeZv := false }

theorem nonContentious_applies : nonContentious.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, by decide⟩, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with rfl | he
  · intro h; cases h
  · rcases List.mem_cons.1 he with rfl | he
    · intro h; cases h
    · cases he

theorem ownership_applies : ownership.applies witness := by
  refine ⟨.inr rfl, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with rfl | he
  · intro h; cases h
  · cases he

theorem collide : Collide nonContentious ownership witness := by
  refine ⟨nonContentious_applies, ownership_applies, ?_⟩
  intro c ⟨h1, h2⟩
  have h1 : c = 1000 := h1
  have h2 : c = 1200 := h2
  exact absurd (h1.symm.trans h2) (by decide)

/-- Every case of the ZVP rule is a disputed boundary; a boundary that only cannot be recognised is a case of the ZV alone. -/
theorem narrower : MoreSpecific nonContentious ownership :=
  ⟨fun _ h => .inr h.2.1, { witness with unrecognisable := true, disputed := false }, .inl rfl,
    fun h => absurd h.2.1 (by decide)⟩

/-- The court must fix the line of the stronger right under ZVP čl. 168 st. 1 and that of the last peaceful possession
under ZV čl. 189 st. 3. The earlier law is the special one, the later the general one. -/
theorem conflict : GenuineConflict nonContentious ownership :=
  ⟨witness, collide,
    unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- The same for any day before the ZV entered into force (5/01 came out before 11/01). -/
theorem conflict_any_date (d : Nat) (h0 : 0 < d) (h : d < 20011014) :
    GenuineConflict { nonContentious with enacted := d } ownership :=
  ⟨witness, collide,
    unsettled_specialis_posterior (a := { nonContentious with enacted := d }) (b := ownership)
      ⟨rfl, rfl, narrower⟩
      ⟨rfl, rfl, show (zvSource "").act ≠ (zvpSource "").act by decide, h0, h⟩⟩

/-- The other reading of 'svaki od susjeda': only an owner, or a possessor by a right derived from the owner (čl. 186 st. 1,
3), can bring a case under čl. 189. -/
def ownershipByRight : Norm Boundary Conduct :=
  { ownership with
    scope := fun s => ownership.scope s ∧ (s.proposer = .owner ∨ s.proposer = .possessorByRight) }

/-- Control: on that reading the conditions cross (a bare possessor may propose under ZVP čl. 165), so the ZVP is no longer
the special rule and the later ZV prevails. -/
theorem settled_if_by_right_only : Settled ownershipByRight nonContentious := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := (hp.2.2.1 { witness with proposer := .barePossessor } ⟨rfl, rfl, rfl, by decide⟩).2
    rcases h with h | h <;> cases h
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (show ¬ Rank.law.Above Rank.law by decide)
    · exact absurd h (show Rank.law ≠ Rank.constitution by decide)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Control: where both laws lead to the same line nothing collides. -/
theorem no_collision_if_lines_agree (s : Boundary) (l : Nat) (h1 : s.strongerRight = some l)
    (h2 : s.lastPossession = some l) (h3 : s.agreedLine = none) (h4 : s.agreeOnCadastre = false) :
    ¬ Collide nonContentious ownership s := by
  intro ⟨_, _, h⟩
  refine h l ⟨?_, ?_⟩
  · show zvpLine s l
    simp [zvpLine, h1]
  · show zvLine s l
    simp [zvLine, h2, h3, h4]

end BihLaw.Findings.Bih3683CrossCheck
