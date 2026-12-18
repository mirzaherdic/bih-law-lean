import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0483: a child living with one parent whose alimony is exactly 300,00 KM a month: not that parent's dependant (Pravilnik o primjeni Zakona o porezu na dohodak čl. 21 st. 8 and 9) vs that parent's dependant, the deduction split (čl. 69 st. 2 and 3)

Federation of BiH: the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dohodak (Službene novine
Federacije BiH 48/21 with seventeen amending rulebooks to 62/26 applied in `corpus/`; not an official consolidation).
Formalized in MH-597.

Dates. Čl. 21 st. 7–9 and čl. 69 are the 48/21 text: of the amending rulebooks only 20/22 čl. 3 touches čl. 21, in
st. 1, 2 and 4 (the words 'zaposlenik/porezni obveznik', 'poslodavac/isplatilac'), and none touches čl. 66 or 69
(edit list in `scripts/corpus/amendments/`). The rulebook entered into force on the eighth day after its publication in
June 2021 (čl. 86; the provisions it applies later are not these). Both paragraphs govern in 2026, the witness's year,
and being one act they are not ordered by *lex posterior*.

The texts.
* Čl. 21 st. 8: 'Prema odredbi člana 24. stav (3) Zakona, dijete rastavljenih roditelja se ne može smatrati izdržavanim
  članom uže porodice roditelja ili staratelja sa kojim živi u zajedničkom domaćinstvu, ukoliko drugi roditelj plaća
  alimentaciju.' St. 9: 'Ukoliko je mjesečni iznos alimentacije, računajući i eventualne druge vlastite prihode koji se
  ne smatraju dohotkom, manji od 300,00 KM tada se, shodno odredbama člana 24. stav (4) Zakona, lični odbitak
  ravnomjerno raspoređuje na oba roditelja koja izdržavaju dijete, ukoliko se ne dogovore drugačije.'
* Čl. 69 st. 1: the child living with one parent is not that parent's dependant where its alimony 'prelazi iznos od
  3.600,00 KM godišnje odnosno 300,00 KM mjesečno'. St. 2: 'Dijete koje živi u zajedničkom domaćinstvu sa jednim od
  roditelja smatra se izdržavanim članom domaćinstva tog roditelja u slučaju da prihod od alimentacije tog djeteta ne
  prelazi iznos od 3.600,00 KM godišnje odnosno 300,00 KM mjesečno, a dijete nema drugih prihoda koji se ne smatraju
  dohotkom u skladu sa članom 5. Zakona.' St. 3: 'U slučaju iz stava (2) ovog člana, lični odbitak se ravnomjerno
  raspoređuje ukoliko se roditelji ne dogovore drugačije.'
* Čl. 66 st. 1: the annual tax base is reduced 'za iznos ličnog odbitka utvrđenog na osnovu Porezne kartice (Obrazac
  PK–1002)'; čl. 24 st. 3 of the rulebook: deductions are allowed only for persons who are dependants under law čl. 24
  st. (3) to (5).

Readings the proof rests on.
* Boundary words as printed: 'manji od 300,00 KM' (st. 9) excludes 300,00 KM; 'ne prelazi … 300,00 KM' (čl. 69 st. 2)
  includes it. Amounts in fening (`Qty .fening`): 300,00 KM is 30 000.
* Čl. 21 st. 9 is an exception to st. 8: where the monthly alimony with the child's other receipts is below 300,00 KM the
  deduction is split between both parents, so the parent the child lives with has it too. Kept as an `Exception`, not
  folded into st. 8's conditions.
* Neither paragraph's words limit it to the monthly card or to the annual return: čl. 21 sits in the chapter on the
  monthly advance and čl. 69 in the chapter on the annual calculation, but čl. 66 st. 1 makes the annual deduction the
  one determined on the card, so both decide one status of the child for the parent's deduction in the tax period.
  The finding's doubt (each paragraph read as confined to its stage) would turn the clash into a card that the annual
  rule contradicts; it is stated in `explanation`, not modelled.
* The witness's alimony is the same every month, so '3.600,00 KM godišnje odnosno 300,00 KM mjesečno' gives the same
  answer for the year and the month; the model takes the monthly amount.
* Čl. 69 st. 2 reaches every child living with one parent (its words do not require divorced parents) and no alimony
  above 300,00 KM; čl. 21 st. 8 reaches only children of divorced parents for whom the other parent pays alimony, of any
  amount. Their conditions cross, so neither is the special rule (`unsettled_within_act_of_incomparable`).
* Zakon o Poreznoj upravi Federacije BiH čl. 2 st. 1 gives that law priority in listed procedural matters over other
  laws; it says nothing on who is a dependant, and this is a clash within one rulebook, so it decides nothing here.

Modelling choices.
* Situation: a child living with one parent in a tax period; whether the parents are divorced and the other pays
  alimony; the monthly alimony and the child's other monthly receipts not deemed income (fening). The witness child
  has no income (dohodak), which neither paragraph mentions. Conduct: whether the child counts as a dependant of the
  parent it lives with (a share of the child's deduction on that parent's card and in that parent's annual deduction).
* Čl. 21 st. 8: a duty that the child does not count (`false`); čl. 69 st. 2–3: a duty that it counts (`true`, with
  half of the child's deduction unless the parents agree otherwise, which the Bool leaves aside).
-/

namespace BihLaw.Findings.Bih0483

open BihLaw BihLaw.Patterns

/-- A child living with one parent, in one tax period. -/
structure Child where
  /-- The child lives in a common household with one of its parents (čl. 21 st. 8; čl. 69 st. 2). -/
  livesWithOneParent : Bool
  /-- The parents are divorced ('dijete rastavljenih roditelja', čl. 21 st. 8). -/
  parentsDivorced : Bool
  /-- The monthly alimony the other parent pays for the child (zero: none), in fening. -/
  alimony : Qty .fening
  /-- The child's other monthly receipts not deemed income (law čl. 5), in fening. -/
  otherReceipts : Qty .fening
  deriving Repr

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
    article }

/-- Čl. 21 st. 8: "dijete rastavljenih roditelja se ne može smatrati izdržavanim članom uže porodice roditelja ili
staratelja sa kojim živi u zajedničkom domaćinstvu, ukoliko drugi roditelj plaća alimentaciju."

Conditions encoded: parents divorced, the child lives with one of them, the other pays alimony (a positive amount).
Compliant: the child does not count as the dependant of the parent it lives with. Exception, st. 9: "Ukoliko je
mjesečni iznos alimentacije, računajući i eventualne druge vlastite prihode koji se ne smatraju dohotkom, manji od
300,00 KM tada se … lični odbitak ravnomjerno raspoređuje na oba roditelja …". -/
def notDependant : Norm Child Bool :=
  { source := rulebookSrc "čl. 21 st. 8"
    scope := fun c => c.parentsDivorced = true ∧ c.livesWithOneParent = true ∧ 0 < c.alimony.val
    exceptions := [{ source := rulebookSrc "čl. 21 st. 9"
                     holds := fun c => c.alimony.val + c.otherReceipts.val < (km 300).val }]
    deontic := .duty fun _ counts => counts = false }

/-- Čl. 69 st. 2 and 3: "Dijete koje živi u zajedničkom domaćinstvu sa jednim od roditelja smatra se izdržavanim članom
domaćinstva tog roditelja u slučaju da prihod od alimentacije tog djeteta ne prelazi iznos od 3.600,00 KM godišnje
odnosno 300,00 KM mjesečno, a dijete nema drugih prihoda koji se ne smatraju dohotkom u skladu sa članom 5. Zakona." /
"U slučaju iz stava (2) ovog člana, lični odbitak se ravnomjerno raspoređuje ukoliko se roditelji ne dogovore
drugačije."

Conditions encoded: the child lives with one parent, its alimony does not exceed 300,00 KM a month, and it has no other
receipts not deemed income. Compliant: the child counts as that parent's dependant. -/
def dependant : Norm Child Bool :=
  { source := rulebookSrc "čl. 69 st. 2 and 3"
    scope := fun c => c.livesWithOneParent = true ∧ c.alimony ≤ km 300 ∧ c.otherReceipts.val = 0
    deontic := .duty fun _ counts => counts = true }

/-- Witness: a child of divorced parents lives with its mother; the father pays court-ordered alimony of 300,00 KM a
month; the child has no other receipts. -/
def witness : Child :=
  { livesWithOneParent := true, parentsDivorced := true, alimony := km 300, otherReceipts := km 0 }

theorem clash (c : Child) : Deontic.Clash notDependant.deontic dependant.deontic c := by
  intro b ⟨h₁, h₂⟩
  rw [h₁] at h₂
  exact Bool.noConfusion h₂

theorem notDependant_applies {c : Child} (hd : c.parentsDivorced = true) (hl : c.livesWithOneParent = true)
    (hp : 0 < c.alimony.val) (hn : ¬ c.alimony.val + c.otherReceipts.val < (km 300).val) :
    notDependant.applies c := by
  refine ⟨⟨hd, hl, hp⟩, ?_⟩
  intro e he
  simp only [notDependant, List.mem_singleton] at he
  subst he
  exact hn

theorem collide : Collide notDependant dependant witness :=
  ⟨notDependant_applies rfl rfl (by decide) (by decide),
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩, clash witness⟩

/-- Under čl. 21 st. 8 only: alimony above 300,00 KM (čl. 69 st. 2 does not reach it). -/
def onlyNotDependant : Child :=
  { livesWithOneParent := true, parentsDivorced := true, alimony := km 500, otherReceipts := km 0 }

/-- Under čl. 69 st. 2 only: the parents are not divorced (čl. 21 st. 8 does not reach the child). -/
def onlyDependant : Child :=
  { livesWithOneParent := true, parentsDivorced := false, alimony := km 200, otherReceipts := km 0 }

/-- The witness in words: a divorced father pays 300,00 KM a month (3.600 KM a year) in alimony for a child with no
other receipts who lives with the mother; the Porezna uprava enters the mother's dependants on her Porezna kartica,
which čl. 66 st. 1 carries into her annual deduction. 300,00 KM is not 'manji od 300,00 KM', so st. 9 of čl. 21 does not
apply and st. 8 forbids counting the child as her dependant; 300,00 KM 'ne prelazi' 300,00 KM, so čl. 69 st. 2 makes
the child her dependant and st. 3 splits the deduction. No entry honours both. The two paragraphs are of one rulebook,
neither has a clause on priority and their conditions cross, so no reconciling rule decides. -/
theorem conflict : GenuineConflict notDependant dependant :=
  genuine_of_one_act collide rfl (t₁ := onlyNotDependant) (t₂ := onlyDependant)
    ⟨rfl, rfl, by decide⟩ (fun ⟨_, h, _⟩ => absurd h (by decide))
    ⟨rfl, by decide, rfl⟩ (fun ⟨h, _, _⟩ => Bool.noConfusion h)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- For a child of divorced parents living with one of them and with no other receipts, the paragraphs collide exactly
when the alimony is 300,00 KM a month: the boundary the two texts word differently. -/
theorem collide_iff (c : Child) (hd : c.parentsDivorced = true) (hl : c.livesWithOneParent = true)
    (ho : c.otherReceipts.val = 0) : Collide notDependant dependant c ↔ c.alimony = km 300 := by
  constructor
  · intro ⟨⟨_, hex⟩, ⟨⟨_, hle, _⟩, _⟩, _⟩
    have hn := hex _ (List.mem_singleton.mpr rfl)
    simp only [km] at hn hle ⊢
    rw [Qty.ext_iff']
    have : c.alimony.val ≤ 30000 := hle
    show c.alimony.val = 300 * 100 + 0
    omega
  · intro h
    have hv : c.alimony.val = 30000 := by rw [h]; rfl
    refine ⟨notDependant_applies hd hl (by omega) (by simp only [km]; omega),
      Norm.applies_of_no_exceptions rfl ⟨hl, ?_, ho⟩, clash c⟩
    show c.alimony.val ≤ 300 * 100 + 0
    omega

/-- Control: below 300,00 KM (alimony and other receipts together) čl. 21 st. 9 takes the case out of st. 8, and both
paragraphs give the parent a share of the deduction: nothing collides. -/
theorem no_collision_below (c : Child) (h : c.alimony.val + c.otherReceipts.val < (km 300).val) :
    ¬ Collide notDependant dependant c :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.mpr rfl, h⟩

/-- Control: above 300,00 KM čl. 69 st. 2 does not apply (and its st. 1 agrees with čl. 21 st. 8): nothing collides. -/
theorem no_collision_above (c : Child) (h : km 300 < c.alimony) : ¬ Collide notDependant dependant c := by
  intro ⟨_, ⟨⟨_, hle, _⟩, _⟩, _⟩
  have a : c.alimony.val ≤ (km 300).val := hle
  have b : (km 300).val < c.alimony.val := h
  omega

end BihLaw.Findings.Bih0483
