import BihLaw.Findings.Bih2125

/-!
# BIH-2130: care benefits of war invalids and civilian victims of war as income in Kanton Sarajevo

* FZ (the federal law, `Bih2125.federal`) čl. 27 st. 3: 'Kod utvrđivanja prihoda domaćinstva, u smislu stava 1. ovog člana, ne uzimaju se u obzir
  prihodi ostvareni na ime novčane naknade, odnosno invalidnine za oštećenje organizma, novčane naknade za pomoć i njegu od strane drugog lica,
  dodatka na djecu i stipendije učenika i studenata.' St. 1 speaks of the income for 'stalne novčane pomoći i novčane naknade za pomoć i njegu'.
* KZ (the law of Kanton Sarajevo, `Bih2125.cantonal`) čl. 9 st. 1: 'Ukupan prihod domaćinstva kao uvjet za ostvarivanje prava po ovom zakonu, čine prihodi
  koje članovi domaćinstva ostvaruju po osnovu: … 4. primanja po propisima iz invalidsko-boračke zaštite i zaštite civilnih žrtava rata; 5. primanja
  po osnovu socijalne zaštite, izuzev primanja po osnovu novčane naknade za pomoć i njegu od druge osobe i dodatka za njegu i pomoć od druge osobe;
  6. primanja po osnovu prava na ličnu invalidninu po svim osnovama, izuzev u postupku ostvarivanja prava na stalnu novčanu pomoć, novčanu naknadu
  za pomoć i njegu od druge osobe i dodatka za njegu i pomoć od druge osobe; …'
* The benefit: 'dodatak za njegu i pomoć od drugog lica' (FBiH Zakon o pravima branilaca i članova njihovih porodica čl. 8, 13) and 'dodatak za njegu i
  pomoć od druge osobe' (FBiH Zakon o zaštiti civilnih žrtava rata, 60/23, čl. 11, 24).

**Two readings are taken, both inferences.**

1. 'Novčana naknada za pomoć i njegu od strane drugog lica' in FZ čl. 27 st. 3 is every benefit paid in money for care by another person. For it: the
   other items of the list come from any law (benefits for damage to the body, child benefit, scholarships), and the federal law on persons with
   disabilities (13/25) čl. 19 st. 3 says that the 'dodatak za njegu i pomoć od drugog lica je novčana naknada'. Against it: FZ čl. 21 item 2 and čl. 26
   st. 1 give that name to one allowance, and čl. 26 st. 2 calls the other 'dodatak'. On that reading nothing collides (`no_collision_if_name`).
2. The exception in KZ čl. 9 item 5 belongs to the receipts of that item, social protection. For it: it stands inside item 5 ('izuzev'), and where the
   list means every ground it says so ('po svim osnovama', item 6). If it covered every care benefit, nothing would collide (`no_collision_if_every_ground`).

No words decide the first question.

**Priority.** Two legal orders. FZ čl. 27 st. 1 leaves the canton the income that counts, and st. 3 limits that ('u smislu stava 1. ovog člana'), so it is no
clause by which the federal law gives way.
-/

namespace BihLaw.Findings.Bih2130

open BihLaw
open BihLaw.Findings.Bih2125 (federal cantonal)

/-- For which right of the cantonal law the household's income is established. -/
inductive Purpose where
  | permanentAllowance
  | careAllowance
  /-- Another right of the cantonal law that depends on income. -/
  | other
  deriving DecidableEq, Repr

/-- The regulations under which a member of the household receives an amount. -/
inductive Ground where
  /-- Protection of war invalids or of civilian victims of war (KZ čl. 9 st. 1 item 4). -/
  | war
  /-- Social protection (item 5). -/
  | socialProtection
  deriving DecidableEq, Repr

/-- What the amount is paid for. -/
inductive Benefit where
  /-- FZ čl. 26 st. 1: the 'novčana naknada za pomoć i njegu' of infirm persons over 65. -/
  | careAllowanceOfArt26
  /-- 'Dodatak za njegu i pomoć' of another person. -/
  | careSupplement
  /-- 'Lična invalidnina', for damage to the body. -/
  | personalDisability
  | otherBenefit
  deriving DecidableEq, Repr

/-- An amount a member of the household receives. -/
structure Receipt where
  purpose : Purpose
  ground : Ground
  benefit : Benefit

inductive Act where
  /-- The Centre counts the amount in the household's income. -/
  | count
  | leaveOut
  deriving DecidableEq, Repr

/-- What FZ čl. 27 st. 3 means by 'novčana naknada za pomoć i njegu od strane drugog lica'. -/
inductive Words where
  /-- Every benefit in money for care by another person. -/
  | everyCareBenefit
  /-- Only the allowance with that name (FZ čl. 21 item 2, 26 st. 1). -/
  | nameOfOne

/-- The care money that FZ čl. 27 st. 3 leaves out. -/
def CareMoney : Words → Receipt → Prop
  | .everyCareBenefit, s => s.benefit = .careAllowanceOfArt26 ∨ s.benefit = .careSupplement
  | .nameOfOne, s => s.benefit = .careAllowanceOfArt26

/-- FZ čl. 27 st. 3 (quoted above). Conditions encoded: the income is established for one of the two allowances of st. 1, and the amount is care money, as `w` reads
the words, or a benefit for damage to the body. Child benefit and scholarships are outside the situations modelled. Compliant: the amount is not counted. -/
def doNotCount (w : Words) : Norm Receipt Act :=
  { source := federal "čl. 27 st. 3"
    scope := fun s => (s.purpose = .permanentAllowance ∨ s.purpose = .careAllowance) ∧ (CareMoney w s ∨ s.benefit = .personalDisability)
    deontic := .duty fun _ a => a = .leaveOut }

/-- Whether the exception for care benefits in KZ čl. 9 st. 1 item 5 reaches beyond that item. -/
inductive Reach where
  | itemFiveOnly
  | everyGround

/-- KZ čl. 9 st. 1 item 4 (quoted above). Conditions encoded: the income is a condition of a right of the cantonal law (all of `Purpose`) and the amount is received
under the rules on war invalids or civilian victims of war. Exceptions: item 6, the personal disability allowance in the proceedings it names, and item 5 as far as
`r` has it reach. Compliant: the amount is counted. -/
def countWarReceipts (r : Reach) : Norm Receipt Act :=
  { source := cantonal "čl. 9 st. 1 tač. 4"
    scope := fun s => s.ground = .war
    exceptions :=
      [ { source := cantonal "čl. 9 st. 1 tač. 6"
          holds := fun s => s.benefit = .personalDisability ∧ (s.purpose = .permanentAllowance ∨ s.purpose = .careAllowance) },
        { source := cantonal "čl. 9 st. 1 tač. 5"
          holds := fun s => match r with
            | .itemFiveOnly => s.ground = .socialProtection ∧ (s.benefit = .careAllowanceOfArt26 ∨ s.benefit = .careSupplement)
            | .everyGround => s.benefit = .careAllowanceOfArt26 ∨ s.benefit = .careSupplement } ]
    deontic := .duty fun _ a => a = .count }

/-- Witness: a woman of 67 in Sarajevo applies for the permanent allowance; her husband, a war invalid of group I in the same household, receives the supplement for
care and help by another person under the veterans' law. -/
def witness : Receipt := { purpose := .permanentAllowance, ground := .war, benefit := .careSupplement }

/-- The Centre must count the supplement, as a receipt under the rules on war invalids, and may not, as money for care by another person. -/
theorem conflict : GenuineConflict (countWarReceipts .itemFiveOnly) (doNotCount .everyCareBenefit) := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨.inl rfl, .inl (.inr rfl)⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e h
    simp only [countWarReceipts, List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with h | h <;> subst h <;> simp [witness]
  · intro a ⟨h1, h2⟩
    cases h1.symm.trans h2

/-- Control: if the federal words are only the name of the allowance of FZ čl. 26 st. 1, which is paid under social protection and not under the rules on war
invalids, nothing collides. -/
theorem no_collision_if_name (r : Reach) (s : Receipt) (h : s.benefit = .careAllowanceOfArt26 → s.ground = .socialProtection) :
    ¬ Collide (countWarReceipts r) (doNotCount .nameOfOne) s := by
  intro ⟨ha, hb, _⟩
  rcases hb.1.2 with h1 | h1
  · cases (h h1).symm.trans ha.1
  · exact ha.2 _ (.head _) ⟨h1, hb.1.1⟩

/-- Control: if the exception of item 5 covers care benefits on every ground, nothing collides. -/
theorem no_collision_if_every_ground (w : Words) (s : Receipt) : ¬ Collide (countWarReceipts .everyGround) (doNotCount w) s := by
  intro ⟨ha, hb, _⟩
  rcases hb.1.2 with h1 | h1
  · refine ha.2 _ (.tail _ (.head _)) ?_
    cases w
    · exact h1
    · exact .inl h1
  · exact ha.2 _ (.head _) ⟨h1, hb.1.1⟩

/-- Control: the personal disability allowance never collides; item 6 leaves it out for the two allowances. -/
theorem no_collision_on_personal_disability (r : Reach) (w : Words) (s : Receipt) (h : s.benefit = .personalDisability) :
    ¬ Collide (countWarReceipts r) (doNotCount w) s :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (.head _) ⟨h, hb.1.1⟩

end BihLaw.Findings.Bih2130
