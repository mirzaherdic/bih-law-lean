import BihLaw.Findings.Bih4367

/-!
# BIH-4369: a war invalid's disability benefit in the income for the permanent allowance, Srednjobosanski kanton

FZ and SBK are the two laws of `BihLaw/Findings/Bih4367.lean`.

* FZ čl. 27 st. 1: 'Propisom kantona utvrđuju se iznosi stalne novčane pomoći i novčane naknade za pomoć i njegu, kao i prihodi koji se uzimaju u obzir,
  prilikom utvrđivanja te pomoći i naknade.' St. 3: 'Kod utvrđivanja prihoda domaćinstva, u smislu stava 1. ovog člana, ne uzimaju se u obzir prihodi
  ostvareni na ime novčane naknade, odnosno invalidnine za oštećenje organizma, novčane naknade za pomoć i njegu od strane drugog lica, dodatka na djecu i
  stipendije učenika i studenata.'
* SBK čl. 31 st. 1: 'Ukupne prihode domaćinstva čine prihodi koje članovi domaćinstva ostvaruju: … 7. na osnovu prihoda ostvarenih za zaštitu vojnih
  invalida i porodica poginulih boraca te civilnih žrtava rata'. St. 3: 'Prihodima u smislu stava 1. ovoga člana ne smatraju se prihodi ostvareni kao
  novčane naknade, odnosno invalidnine za tjelesno oštećenje na osnovu rada, novčane naknade za pomoć i njegu drugog lica, dječiji doplatak te učeničke i
  studentske stipendije.' St. 4: the receipts of st. 1 items 1 to 11 of the last year are added up.

**The benefit is one for damage to the body.** The personal disability benefit ('lična invalidnina') of a war invalid follows the group of disability, and that
the percentage of 'oštećenje organizma' (FBiH Zakon o pravima branilaca i članova njihovih porodica čl. 9, 12); a civilian victim of war has it 'po osnovu
oštećenja organizma' (FBiH Zakon o zaštiti civilnih žrtava rata 60/23 čl. 18). FZ st. 3 names the ground of the benefit, not a law or a cause. Unlike the care
benefits of BIH-2130, no narrower name stands in its way. Benefits of the families of the killed are not for damage to the body and are outside the pair
(`no_collision_for_family_benefit`).

**FZ st. 1** lets the canton say which income counts, and st. 3 limits exactly that ('u smislu stava 1. ovog člana').

**'Na osnovu rada'** is read as it stands, as limiting the cantonal exception to damage that comes from work; item 7 counts what war invalids receive. If the words
limited nothing, the canton would leave the benefit out too (`no_collision_if_work_words_idle`).

**Priority.** Two legal orders and no clause by which either gives way. The amending law 2/06 was not found.
-/

namespace BihLaw.Findings.Bih4369

open BihLaw
open BihLaw.Findings.Bih4367 (federal cantonal)

/-- One receipt of a household whose income the centre works out for a claim to the permanent allowance in the canton. -/
structure Receipt where
  /-- It belongs to a member of the household. -/
  ofMember : Bool
  /-- It was received in the last year (SBK čl. 31 st. 4). -/
  lastYear : Bool
  /-- It is paid for the protection of war invalids, families of killed soldiers or civilian victims of war (SBK čl. 31 st. 1 item 7). -/
  warProtection : Bool
  /-- It is a compensation or disability benefit for damage to the body ('oštećenje organizma', 'tjelesno oštećenje'). -/
  forBodilyDamage : Bool
  /-- That damage comes from work. -/
  damageFromWork : Bool
  /-- It is a compensation for care by another person. -/
  forCare : Bool
  /-- It is child allowance or a scholarship. -/
  childOrScholarship : Bool

inductive Treatment where
  | counted
  | leftOut
  deriving DecidableEq

/-- FZ čl. 27 st. 3 (quoted above). Conditions encoded: a receipt of the household of one of the kinds listed. -/
def notCounted : Norm Receipt Treatment :=
  { source := federal "čl. 27 st. 3"
    scope := fun s => s.ofMember = true ∧ (s.forBodilyDamage = true ∨ s.forCare = true ∨ s.childOrScholarship = true)
    deontic := .duty fun _ t => t = .leftOut }

/-- SBK čl. 31 st. 1 item 7 with st. 4 (quoted above). Exceptions: st. 3; `workOnly`: whether 'na osnovu rada' limits the first of them. -/
def countedWith (workOnly : Prop) : Norm Receipt Treatment :=
  { source := cantonal "čl. 31 st. 1 tač. 7"
    scope := fun s => s.ofMember = true ∧ s.lastYear = true ∧ s.warProtection = true
    exceptions :=
      [ { source := cantonal "čl. 31 st. 3", holds := fun s => s.forBodilyDamage = true ∧ (workOnly → s.damageFromWork = true) },
        { source := cantonal "čl. 31 st. 3", holds := fun s => s.forCare = true },
        { source := cantonal "čl. 31 st. 3", holds := fun s => s.childOrScholarship = true } ]
    deontic := .duty fun _ t => t = .counted }

/-- The reading adopted: the words on work limit the exception. -/
def counted : Norm Receipt Treatment := countedWith True

/-- The personal disability benefit that a member of the household, wounded in the war, drew every month of the last year. -/
def witness : Receipt :=
  { ofMember := true, lastYear := true, warProtection := true, forBodilyDamage := true, damageFromWork := false, forCare := false
    childOrScholarship := false }

theorem counted_applies : counted.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e h
  simp only [counted, countedWith, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp [witness]

/-- The centre must leave the benefit out under the federal law and add it under the cantonal one. Counting it can lift the household over the limit of SBK čl. 30
(15 % of the average net pay for each member). -/
theorem conflict : GenuineConflict notCounted counted :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, .inl rfl⟩, counted_applies, fun t h => by
      have h1 : t = .leftOut := h.1
      have h2 : t = .counted := h.2
      exact Treatment.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Other readings and controls -/

/-- If 'na osnovu rada' limited nothing, the canton would leave out all the federal law leaves out, and nothing would collide. -/
theorem no_collision_if_work_words_idle (s : Receipt) : ¬ Collide notCounted (countedWith False) s := by
  intro ⟨ha, hb, _⟩
  rcases ha.1.2 with h | h | h
  · exact hb.2 _ (List.Mem.head _) ⟨h, False.elim⟩
  · exact hb.2 _ (List.Mem.tail _ (List.Mem.head _)) h
  · exact hb.2 _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _))) h

/-- The benefits of families of the killed, which are for none of the federal grounds, collide with nothing. -/
theorem no_collision_for_family_benefit (s : Receipt) (h1 : s.forBodilyDamage = false) (h2 : s.forCare = false)
    (h3 : s.childOrScholarship = false) : ¬ Collide notCounted counted s := by
  intro ⟨ha, _, _⟩
  have := ha.1.2
  simp [h1, h2, h3] at this

end BihLaw.Findings.Bih4369
