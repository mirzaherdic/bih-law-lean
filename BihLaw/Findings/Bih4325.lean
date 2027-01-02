import BihLaw.Findings.Bih4326

/-!
# BIH-4325: the amount of the permanent allowance in Zeničko-dobojski kanton, fixed or a difference

* FZ čl. 25: 'Stalna novčana pomoć utvrđuje se u mjesečnom iznosu u visini razlike svih prihoda članova domaćinstva i iznosa najnižeg primanja domaćinstva koji
  se smatra dovoljnim za izdržavanje, u smislu člana 27. ovog zakona.' Čl. 27 st. 1: 'Propisom kantona utvrđuju se iznosi stalne novčane pomoći i novčane naknade
  za pomoć i njegu, kao i prihodi koji se uzimaju u obzir, prilikom utvrđivanja te pomoći i naknade.' (acts and gazettes: `BihLaw/Findings/Bih4326.lean`)
* KZ čl. 27 st. 1: 'Visina stalne novčane pomoći iz člana 20. ovog Zakona, utvrđuje se za jednočlano i dvočlano domaćinstvo u iznosu od 17% od prosječne plaće
  Kantona, koji se za svakog sljedećeg člana domaćinstva uvećava za 10% od ovog iznosa.' St. 2: at most 23 %. Čl. 25 st. 1: 'Smatra se da lice nema dovoljno
  prihoda za izdržavanje ako ukupan prihod po članu domaćinstva mjesečno ne prelazi 10% od prosječne plaće Kantona.'

**The reading of FZ čl. 25 with čl. 27 st. 1.** Čl. 25 says how the amount is found: the sufficient income less the household's income. Čl. 27 st. 1 has the canton set the
figures that go into it, and which income counts. Grounds:

* if 'iznosi stalne novčane pomoći' let the canton fix an amount without regard to income, čl. 25 would order nothing: no household would get the difference unless a
  canton chose so;
* čl. 27 st. 1 itself has the canton say which income counts 'prilikom utvrđivanja te pomoći', so income enters the finding of the allowance; čl. 27 st. 3 speaks of
  'utvrđivanje prihoda domaćinstva' for the same purpose;
* čl. 19 st. 2 leaves the 'iznosi' of all benefits to the canton only 'ukoliko to nije uređeno ovim zakonom', and čl. 25 regulates this one.

Against it: čl. 27 st. 1 says 'iznosi stalne novčane pomoći', not 'iznos najnižeg primanja', and čl. 25 ends 'u smislu člana 27. ovog zakona'; income could then
count for the right alone. The text has no clause that decides. On that reading nothing collides (`no_collision_if_canton_sets_amount`).

**The sufficient income is not needed as a figure.** No article says that the 10 % per member of KZ čl. 25 st. 1 is the amount FZ čl. 25 speaks of. The theorem holds for
every such amount, `enough`, that depends only on the number of members: one fixed sum cannot be the difference for a household with income and for one without.

**Units.** All amounts are in thousandths of the average net pay of the canton (KZ čl. 9), so 17 % is 170; no rounding is needed.
-/

namespace BihLaw.Findings.Bih4325

open BihLaw
open BihLaw.Findings.Bih4326 (federal cantonal)

/-- A household in Zeničko-dobojski kanton with a recognised right to the permanent allowance but for its income: a member unfit for work, resident in the canton, without
family or relatives able to maintain them, outside FZ čl. 7, KZ čl. 6 and the bars of KZ čl. 25 st. 2, 4 and 5. -/
structure Household where
  /-- Members (at least one). -/
  members : Nat
  /-- The household's monthly income that counts (FZ čl. 27, KZ čl. 24), in thousandths of the average pay. -/
  income : Nat
  /-- The person is one of those for whom FZ čl. 27 st. 2 asks for more favourable conditions and amounts (disability). -/
  disability : Bool

/-- The amount of KZ čl. 27: 170 for one or two members, 17 more for each further one, at most 230. -/
def fixedAmount (s : Household) : Nat := min 230 (170 + 17 * (s.members - 2))

/-- FZ čl. 25 (quoted above), with a sufficient income `enough` for each number of members and the compliance condition `ok` (amount due by the article, amount set).
Condition encoded: the household's income is not sufficient (čl. 22 st. 1 item 2). Exception: čl. 27 st. 2, persons with disability, whose amount the cantons set
more favourably. The conduct is the monthly amount set. -/
def differenceWith (enough : Nat → Nat) (ok : Nat → Nat → Prop) : Norm Household Nat :=
  { source := federal "čl. 25"
    scope := fun s => 1 ≤ s.members ∧ s.income < enough s.members
    exceptions := [{ source := federal "čl. 27 st. 2", holds := fun s => s.disability = true }]
    deontic := .duty fun s a => ok (enough s.members - s.income) a }

/-- The reading adopted: exactly the difference ('u visini razlike'). -/
def difference (enough : Nat → Nat) : Norm Household Nat := differenceWith enough fun due a => a = due

/-- KZ čl. 27 (quoted above). Condition encoded: the income per member does not exceed 10 % of the average pay (KZ čl. 25 st. 1). -/
def fixed : Norm Household Nat :=
  { source := cantonal "čl. 27 st. 1"
    scope := fun s => 1 ≤ s.members ∧ s.income ≤ 100 * s.members
    deontic := .duty fun s a => a = fixedAmount s }

theorem unsettled (enough : Nat → Nat) (ok : Nat → Nat → Prop) :
    ¬ Settled (differenceWith enough ok) fixed ∧ ¬ Settled fixed (differenceWith enough ok) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

theorem difference_applies {enough : Nat → Nat} {ok : Nat → Nat → Prop} {s : Household} (hm : 1 ≤ s.members) (hi : s.income < enough s.members)
    (hd : s.disability = false) : (differenceWith enough ok).applies s :=
  ⟨⟨hm, hi⟩, by intro e h; cases List.mem_singleton.1 h; simp [hd]⟩

/-- A person living alone, without income. -/
def without : Household := { members := 1, income := 0, disability := false }

/-- A person living alone with an income of 8 % of the average pay, under the limit of KZ čl. 25 st. 1. -/
def withSome : Household := { members := 1, income := 80, disability := false }

/-- Whatever (positive) income is regarded as sufficient for a person living alone, the two laws order different amounts for one of two persons: if it is 17 % of the average
pay, for the one with an income of 8 %, who is due 9 % and gets 17 %; otherwise for the one without income. -/
theorem conflict (enough : Nat → Nat) (hpos : 0 < enough 1) : GenuineConflict (difference enough) fixed := by
  by_cases h : enough 1 = 170
  · refine ⟨withSome, ⟨difference_applies (by decide) (by show 80 < enough 1; omega) rfl,
      Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩, ?_⟩, unsettled _ _⟩
    intro a ⟨h1, h2⟩
    have h1 : a = enough 1 - 80 := h1
    have h2 : a = 170 := h2
    omega
  · refine ⟨without, ⟨difference_applies (by decide) hpos rfl, Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩, ?_⟩, unsettled _ _⟩
    intro a ⟨h1, h2⟩
    have h1 : a = enough 1 - 0 := h1
    have h2 : a = 170 := h2
    omega

/-- With the canton's own line (10 % per member, KZ čl. 25 st. 1) as the sufficient income. -/
def cantonalLine (members : Nat) : Nat := 100 * members

/-- On that line the clash stays even if the difference were only a minimum the canton may exceed: a household of three without income is due 30 % and gets 18.7 %. -/
theorem conflict_if_floor : GenuineConflict (differenceWith cantonalLine fun due a => due ≤ a) fixed := by
  refine ⟨{ members := 3, income := 0, disability := false }, ⟨difference_applies (by decide) (by decide) rfl,
    Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩, ?_⟩, unsettled _ _⟩
  intro a ⟨h1, h2⟩
  have h1 : 300 ≤ a := h1
  have h2 : a = 187 := h2
  omega

/-- Control: on the other reading of čl. 27 st. 1 (the canton sets the amount itself, whatever the income) the federal law asks for the canton's amount, and nothing
collides. -/
theorem no_collision_if_canton_sets_amount (enough : Nat → Nat) (s : Household) :
    ¬ Collide (differenceWith enough fun _ a => a = fixedAmount s) fixed s :=
  fun ⟨_, _, h⟩ => h (fixedAmount s) ⟨rfl, rfl⟩

/-- Control: if the difference were only a minimum and the sufficient income at most 17 % of the average pay for every household, nothing would collide. -/
theorem no_collision_if_low_floor (enough : Nat → Nat) (h : ∀ m, enough m ≤ 170) (s : Household) :
    ¬ Collide (differenceWith enough fun due a => due ≤ a) fixed s := by
  intro ⟨_, _, hc⟩
  refine hc (fixedAmount s) ⟨?_, rfl⟩
  have := h s.members
  show enough s.members - s.income ≤ min 230 (170 + 17 * (s.members - 2))
  omega

end BihLaw.Findings.Bih4325
