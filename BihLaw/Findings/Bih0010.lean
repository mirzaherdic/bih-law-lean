import BihLaw.Defeasible

/-!
# BIH-0010: appeal where a law excludes the administrative dispute (čl. 209 st. 2) vs no appeal against first-instance acts of the Assembly, the Government and the Mayor (čl. 209 st. 3)

Zakon o upravnom postupku Brčko distrikta BiH (ZUP; 3/00 to 23/19), read with čl. 4, 6 and 9 of the Zakon o upravnim sporovima Brčko Distrikta BiH (ZUS; 4/00, 1/01).

Rejected in MH-254 and MH-268 on a closed reading of ZUS čl. 4, reopened in MH-2431, proved in MH-2525. Two questions decide it.

**1. Do the two paragraphs meet, and how?** BIH-3522 reads ZUS čl. 4 by function: whoever rules in an administrative matter in the exercise of public powers is an 'organ'. A dispute is then
open against a ruling of the Mayor or the Government, unless ZUS čl. 9 st. 1 excludes it: another court protection (item 1), an express provision of a law (item 2). So the conditions
cross: st. 3 also covers the rulings open to a dispute, st. 2 also those of the departments. *Lex specialis* orders neither (`conflict`). On the closed list every case of st. 3 is one of
st. 2, and st. 3 prevails (`settled_if_left_out`, `not_genuine_if_closed`: the reading not followed).

**2. Is st. 3 an exception to st. 2, since čl. 210 st. 1 gives the Appeals Commission only appeals against 'organi uprave i institucije s javnim ovlašćenjima'?** Not by its words. Čl. 1 st. 1 and
čl. 17 st. 1 know as bodies that rule under this law the bodies of public administration, the Assembly and the institutions with public powers; the Mayor and the Government can rule under it only as the
first, and those čl. 210 st. 1 names. Čl. 210 says who decides an appeal, not which ruling is open to one. For the Assembly, which čl. 17 names apart, the argument holds better; the result does not need it
(`conflict_without_assembly`). Whoever takes st. 3 as the exception for all three has no conflict (`not_genuine_if_exception`).
-/

namespace BihLaw.Findings.Bih0010

open BihLaw

/-- The body that ruled at first instance. -/
inductive Body where
  | assembly
  | government
  | mayor
  /-- A Department of the District ('Odjel'). -/
  | department
  /-- An enterprise, institution or other legal person with public powers. -/
  | publicPowers
  deriving Repr, DecidableEq

/-- A first-instance ruling in an administrative matter (ZUP čl. 1, 1a, 17 st. 1). Every situation is one, for both paragraphs alike. -/
structure Act where
  body : Body
  /-- ZUS čl. 9 st. 1 item 1: 'u stvarima u kojima je sudska zaštita osigurana van upravnog spora'. -/
  otherCourtProtection : Bool
  /-- Item 2: 'u stvarima o kojima se po izričitoj odredbi zakona ne može voditi upravni spor'. -/
  excludedByLaw : Bool
  /-- Item 3, for the Assembly only: 'u stvarima o kojima neposredno na osnovu statutarnih ovlaštenja odlučuje Skupština Distrikta'. -/
  statutoryPowers : Bool
  /-- ZUS čl. 9 st. 2: 'U stvarima iz tačke 2 stava 1 ovog člana, može se voditi upravni spor kad je nadležni organ pri donošenju upravnog akta prekoračio granice svoje nadležnosti.' (Added in
  the cross-check, MH-2572.) -/
  beyondCompetence : Bool
  deriving Repr, DecidableEq

/-- ZUS čl. 4 as a closed list: only the departments and the legal persons of čl. 1. -/
def closed (b : Body) : Prop := b = .department ∨ b = .publicPowers

/-- ZUS čl. 4 read by function (BIH-3522): whoever rules in an administrative matter in the exercise of public powers. **Adopted.** -/
def byFunction (_ : Body) : Prop := True

/-- A law excludes the administrative dispute: ZUS čl. 6 with čl. 4 (`covers`) does not reach the body, or čl. 9 st. 1 takes the matter out
(item 2 only within the limits of the body's competence, st. 2). -/
def disputeExcluded (covers : Body → Prop) (s : Act) : Prop :=
  ¬ covers s.body ∨ s.otherCourtProtection = true ∨ (s.excludedByLaw = true ∧ s.beyondCompetence = false) ∨ (s.body = .assembly ∧ s.statutoryPowers = true)

/-- The three bodies of st. 3. -/
def topBody (b : Body) : Prop := b = .assembly ∨ b = .government ∨ b = .mayor

def source (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19",
    article }

/-- čl. 209 st. 2: 'Žalba je dozvoljena protiv svake prvostepene odluke kada je zakonom isključena mogućnost upravnog spora.'

Conditions encoded: a first-instance decision (every `Act`) for which a law excludes the dispute. Allowed: an appeal (`true`). -/
def appealWhereNoDispute (covers : Body → Prop) : Norm Act Bool :=
  { source := source "čl. 209 st. 2"
    scope := disputeExcluded covers
    deontic := .permission fun _ appeal => appeal = true }

/-- čl. 209 st. 3: 'Protiv akata Skupštine Distrikta “, Vlade Distrikta“ i gradonačelnika donesenih u prvom stepenu ne može se izjaviti žalba.'

Conditions encoded: a first-instance act of one of the three bodies. Compliant: no appeal (`false`). -/
def noAppealTopBodies : Norm Act Bool :=
  { source := source "čl. 209 st. 3"
    scope := fun s => topBody s.body
    deontic := .duty fun _ appeal => appeal = false }

/-- St. 2 with an exception read out of čl. 210 st. 1 ('O žalbi protiv rješenja … koje u prvom stepenu donose organi uprave i institucije s javnim ovlašćenjima, rješava Apelaciona komisija') for the
bodies `noForum` said to be neither. -/
def appealWithForum (covers noForum : Body → Prop) : Norm Act Bool :=
  { appealWhereNoDispute covers with
    exceptions := [{ source := source "čl. 210 st. 1", holds := fun s => noForum s.body }] }

/-- The conditions cross, whatever exceptions st. 2 has: a ruling of the Mayor open to a dispute falls only under st. 3, a department's ruling without a dispute only under st. 2. -/
theorem unsettled (p : Norm Act Bool) (hs : p.scope = disputeExcluded byFunction) (ha : p.source.act = noAppealTopBodies.source.act)
    (hy : ∀ src, ¬ p.yields src) (ho : ∀ src, ¬ p.overrides src) :
    ¬ Settled p noAppealTopBodies ∧ ¬ Settled noAppealTopBodies p := by
  refine unsettled_within_act_of_incomparable ha ?_ ?_ hy (fun _ h => h) ho (fun _ h => h)
  · intro ⟨h, _⟩
    have := h ⟨.department, true, false, false, false⟩ (by rw [hs]; exact .inr (.inl rfl))
    rcases this with e | e | e <;> cases e
  · intro ⟨h, _⟩
    have := h ⟨.mayor, false, false, false, false⟩ (.inr (.inr rfl))
    rw [hs] at this
    rcases this with e | e | e | e
    · exact e trivial
    · cases e
    · cases e.1
    · cases e.1

/-- Every first-instance ruling of the three bodies for which a law excludes the dispute is a genuine conflict, whichever item of ZUS čl. 9 st. 1 excludes it. -/
theorem genuine_at (s : Act) (h₂ : disputeExcluded byFunction s) (h₃ : topBody s.body) :
    GenuineConflictAt (appealWhereNoDispute byFunction) noAppealTopBodies s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl h₂, Norm.applies_of_no_exceptions rfl h₃, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled _ rfl rfl (fun _ h => h) (fun _ h => h)⟩

/-- **BIH-0010.** Witness: the Mayor rules at first instance in an administrative matter for which another court protection is secured, so ZUS čl. 9 st. 1 item 1 excludes the
dispute. St. 2 allows the party an appeal ('protiv svake prvostepene odluke'); st. 3 forbids it because the Mayor ruled. -/
theorem conflict : GenuineConflict (appealWhereNoDispute byFunction) noAppealTopBodies :=
  ⟨⟨.mayor, true, false, false, false⟩, genuine_at _ (.inr (.inl rfl)) (.inr (.inr rfl))⟩

/-- The same where a law excludes the dispute and gives no other protection (item 2), here for the Government. -/
theorem conflict_without_other_protection :
    GenuineConflictAt (appealWhereNoDispute byFunction) noAppealTopBodies ⟨.government, false, true, false, false⟩ :=
  genuine_at _ (.inr (.inr (.inl ⟨rfl, rfl⟩))) (.inr (.inl rfl))

/-- The witness of the cross-check (MH-2572): the Assembly rules directly on its powers in the Statute, the one case in which ZUS čl. 9 st. 1 (item 3) itself names a body of st. 3. -/
theorem conflict_assembly_statutory :
    GenuineConflictAt (appealWhereNoDispute byFunction) noAppealTopBodies ⟨.assembly, false, false, true, false⟩ :=
  genuine_at _ (.inr (.inr (.inr ⟨rfl, rfl⟩))) (.inl rfl)

/-- The conflict stays for the Mayor if čl. 210 st. 1 takes the Assembly, which čl. 17 st. 1 names apart from the bodies of public administration, out of st. 2. -/
theorem conflict_without_assembly : GenuineConflict (appealWithForum byFunction (· = .assembly)) noAppealTopBodies := by
  refine ⟨⟨.mayor, true, false, false, false⟩, ⟨⟨.inr (.inl rfl), ?_⟩, Norm.applies_of_no_exceptions rfl (.inr (.inr rfl)), true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled _ rfl rfl (fun _ h => h) (fun _ h => h)⟩
  intro e he
  cases he with
  | head => intro h; cases h
  | tail _ h => cases h

/-- Reading not followed: čl. 210 st. 1 leaves all three bodies without a forum, and so makes st. 3 the exception to st. 2. Then nothing collides. -/
theorem not_genuine_if_exception (covers : Body → Prop) : ¬ GenuineConflict (appealWithForum covers topBody) noAppealTopBodies := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact ha.2 _ (List.Mem.head _) hb.1

/-- Reading not followed: ZUS čl. 4 leaves out all three bodies. St. 3 is then strictly narrower and prevails. -/
theorem settled_if_left_out (covers : Body → Prop) (h : ∀ b, topBody b → ¬ covers b) :
    Settled noAppealTopBodies (appealWhereNoDispute covers) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ ht => .inl (h _ ht), ⟨.department, true, false, false, false⟩, .inr (.inl rfl), fun ht => by rcases ht with e | e | e <;> cases e⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The closed list, on which BIH-0010 was rejected until MH-2431. -/
theorem not_genuine_if_closed : ¬ GenuineConflict (appealWhereNoDispute closed) noAppealTopBodies := by
  intro ⟨s, hs⟩
  refine not_genuine_of_settled (.inr (settled_if_left_out closed ?_)) hs
  intro b hb hc
  rcases hb with e | e | e <;> rcases hc with c | c <;> rw [e] at c <;> cases c

end BihLaw.Findings.Bih0010
