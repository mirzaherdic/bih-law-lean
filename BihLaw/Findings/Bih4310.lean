import BihLaw.Findings.Bih4306

/-!
# BIH-4310: compensation for bodily damage in the income for maintenance help, Posavina Canton

FZ and KZ are the two laws of `BihLaw/Findings/Bih4306.lean`, which also says why the maintenance help is the federal permanent allowance.

* FZ čl. 27 st. 1: 'Propisom kantona utvrđuju se iznosi stalne novčane pomoći i novčane naknade za pomoć i njegu, kao i prihodi koji se uzimaju u obzir, prilikom
  utvrđivanja te pomoći i naknade.' St. 3: 'Kod utvrđivanja prihoda domaćinstva, u smislu stava 1. ovog člana, ne uzimaju se u obzir prihodi ostvareni na ime novčane
  naknade, odnosno invalidnine za oštećenje organizma, novčane naknade za pomoć i njegu od strane drugog lica, dodatka na djecu i stipendije učenika i studenata.'
* KZ čl. 19 st. 1: 'Prihodima u smislu članka 18. ovog Zakona smatraju se sva financijska i materijalna sredstva koja samac ili obitelj ostvari po osnovi: 1. plaće i
  drugih prihoda od rada, 2. prihoda od mirovine, 3. prihoda ostvarenih od prava vojnih i civilnih stradalnika rata, 4. prihoda od poljoprivredne djelatnosti, 5. prihod
  ostvaren po osnovi imovine i drugi prihodi koji podliježu obračunavanju i plaćanju poreza.' St. 3: 'U prihode iz stavka 1. ovog članka ne uračunava se doplatak za pomoć i
  njegu, ortopedski dodatak, novčana naknada za tjelesno oštećenje, pod uvjetom da je tjelesno oštećenje pod kojem su stekli navedenu naknadu nastalo prije njihove
  osamnaeste godine života, nagrade,alimentacije, doplatak za djecu i stipendije.'

**The condition of age is deliberate**: 7/09 čl. 3 added it to the paragraph, and 13/19 čl. 2 wrote it again when it replaced the paragraph. It names the damage and the
compensation, so it limits no other item of the list.

**A war invalid's personal disability allowance is the main case.** KZ st. 1 item 3 counts it. By the FBiH Zakon o pravima branilaca i članova njihovih porodica (čl. 8
item 1, 9, 12) it follows the percentage of 'oštećenje organizma', so FZ st. 3 has it left out, as in BIH-4369. Whether it is also a 'novčana naknada za tjelesno oštećenje'
of KZ st. 3 does not matter where the damage arose after 18.

**Other compensation for bodily damage** (`conflict_other_compensation`) need not be one of the receipts of KZ st. 1. St. 3 presupposes that it is, since it would have nothing to take
out otherwise (`Listed.presupposed`, an inference). If st. 1 is closed and does not reach it, it is not counted and nothing collides for it (`no_collision_if_not_listed`).

**FZ st. 1** lets the canton say which income counts, and st. 3 limits exactly that ('u smislu stava 1. ovog člana'). If the canton were free all the same, nothing would collide
(`no_collision_if_canton_free`).

**Priority.** Two legal orders and no clause by which either gives way.
-/

namespace BihLaw.Findings.Bih4310

open BihLaw
open BihLaw.Findings.Bih2125 (federal)
open BihLaw.Findings.Bih4306 (cantonal)

inductive Kind where
  /-- compensation or disability allowance for damage to the body ('oštećenje organizma', 'tjelesno oštećenje') -/
  | forBodilyDamage
  | careAllowance
  | orthopaedicSupplement
  | childAllowance
  | scholarship
  /-- awards and alimony (KZ čl. 19 st. 3) -/
  | awardOrAlimony
  /-- anything else -/
  | other
  deriving DecidableEq, Repr

/-- A receipt of a person or household, when the income for maintenance help is worked out. -/
structure Receipt where
  kind : Kind
  /-- It comes from the rights of military or civilian victims of war (KZ čl. 19 st. 1 item 3). -/
  warVictimRight : Bool
  /-- It comes from work, a pension, farming, property or is otherwise taxable (KZ čl. 19 st. 1 items 1, 2, 4, 5). -/
  otherListedSource : Bool
  /-- For bodily damage: the age at which the damage arose. -/
  ageAtDamage : Nat
  deriving Repr

inductive Treatment where
  | counted
  | leftOut
  deriving DecidableEq, Repr

/-- Whether KZ čl. 19 st. 1 reaches every compensation for bodily damage, as st. 3 presupposes, or only what its items name. -/
inductive Listed where
  | presupposed
  | itemsOnly
  deriving DecidableEq, Repr

/-- FZ čl. 27 st. 3 (quoted above). Condition encoded: one of the four kinds of receipts; `free`: where the canton would be free to count it, never on the reading
adopted. Compliant: it is left out. -/
def notCountedUnless (free : Receipt → Prop) : Norm Receipt Treatment :=
  { source := federal "čl. 27 st. 3"
    scope := fun r => (r.kind = .forBodilyDamage ∨ r.kind = .careAllowance ∨ r.kind = .childAllowance ∨ r.kind = .scholarship) ∧ ¬ free r
    deontic := .duty fun _ t => t = .leftOut }

def notCounted : Norm Receipt Treatment := notCountedUnless fun _ => False

/-- KZ čl. 19 st. 1 (quoted above). Condition: a receipt from a listed source. Exceptions: st. 3, the compensation for bodily damage only where the damage arose before the age
of eighteen. Compliant: it is counted. -/
def counted (l : Listed) : Norm Receipt Treatment :=
  { source := cantonal "čl. 19 st. 1, 3"
    scope := fun r => r.warVictimRight = true ∨ r.otherListedSource = true ∨ (l = .presupposed ∧ r.kind = .forBodilyDamage)
    exceptions :=
      [ { source := cantonal "čl. 19 st. 3", holds := fun r => r.kind = .forBodilyDamage ∧ r.ageAtDamage < 18 },
        { source := cantonal "čl. 19 st. 3"
          holds := fun r => r.kind = .careAllowance ∨ r.kind = .orthopaedicSupplement ∨ r.kind = .childAllowance ∨ r.kind = .scholarship ∨
            r.kind = .awardOrAlimony } ]
    deontic := .duty fun _ t => t = .counted }

/-- Any compensation for damage that arose at 18 or later, from a source KZ čl. 19 st. 1 reaches, collides. -/
theorem collide {l : Listed} {r : Receipt} (hk : r.kind = .forBodilyDamage) (ha : 18 ≤ r.ageAtDamage)
    (hs : r.warVictimRight = true ∨ r.otherListedSource = true ∨ l = .presupposed) : Collide notCounted (counted l) r := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨.inl hk, id⟩, ⟨?_, ?_⟩, fun t h => ?_⟩
  · rcases hs with h | h | h
    · exact .inl h
    · exact .inr (.inl h)
    · exact .inr (.inr ⟨h, hk⟩)
  · intro e h
    simp only [counted, List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with h | h <;> subst h
    · intro ⟨_, hlt⟩; omega
    · intro h; simp [hk] at h
  · have h1 : t = .leftOut := h.1
    have h2 : t = .counted := h.2
    exact Treatment.noConfusion (h1.symm.trans h2)

theorem unsettled (l : Listed) : ¬ Settled notCounted (counted l) ∧ ¬ Settled (counted l) notCounted :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The personal disability allowance of a war invalid of the sixth group, wounded at 30. At 18 % of the base of 910 KM printed in the veterans' law it is 163.80 KM a month, above
the 70 KM regarded as enough for a person living alone (KZ čl. 16), so counting it takes the help away. -/
def witness : Receipt := { kind := .forBodilyDamage, warVictimRight := true, otherListedSource := false, ageAtDamage := 30 }

/-- The centre must count the allowance under the cantonal law and leave it out under the federal one, however far KZ čl. 19 st. 1 reaches beyond its items. -/
theorem conflict (l : Listed) : GenuineConflict notCounted (counted l) :=
  ⟨witness, collide rfl (by decide) (.inl rfl), unsettled l⟩

/-- Compensation for bodily damage that arose at 30, from a source KZ čl. 19 st. 1 does not name. -/
def otherCompensation : Receipt := { kind := .forBodilyDamage, warVictimRight := false, otherListedSource := false, ageAtDamage := 30 }

/-- The same clash for other compensation, if KZ čl. 19 st. 1 reaches it as st. 3 presupposes. -/
theorem conflict_other_compensation : Collide notCounted (counted .presupposed) otherCompensation :=
  collide rfl (by decide) (.inr (.inr rfl))

/-- If KZ čl. 19 st. 1 reaches only what its items name, a receipt from no such source is not counted and nothing collides for it. -/
theorem no_collision_if_not_listed (r : Receipt) (h1 : r.warVictimRight = false) (h2 : r.otherListedSource = false) :
    ¬ Collide notCounted (counted .itemsOnly) r := by
  intro ⟨_, hb, _⟩
  rcases hb.1 with h | h | h
  · exact Bool.noConfusion (h1.symm.trans h)
  · exact Bool.noConfusion (h2.symm.trans h)
  · exact Listed.noConfusion h.1

/-- Control: damage that arose before the age of eighteen is left out by both laws. -/
theorem no_collision_before_eighteen (l : Listed) (r : Receipt) (hk : r.kind = .forBodilyDamage) (h : r.ageAtDamage < 18) :
    ¬ Collide notCounted (counted l) r :=
  fun ⟨_, hb, _⟩ => hb.2 _ (.head _) ⟨hk, h⟩

/-- Control: if FZ čl. 27 st. 1 left the canton free to count what st. 3 names, nothing would collide. -/
theorem no_collision_if_canton_free (l : Listed) (r : Receipt) : ¬ Collide (notCountedUnless (counted l).applies) (counted l) r :=
  fun ⟨ha, hb, _⟩ => ha.1.2 hb

end BihLaw.Findings.Bih4310
